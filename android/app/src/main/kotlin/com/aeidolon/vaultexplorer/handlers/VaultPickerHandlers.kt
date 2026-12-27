package com.aeidolon.vaultexplorer.handlers

import com.aeidolon.vaultexplorer.ChannelRouter
import android.app.Activity
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.Environment
import android.os.Process
import android.os.storage.StorageManager
import android.provider.DocumentsContract
import androidx.activity.result.ActivityResult
import androidx.activity.result.contract.ActivityResultContracts
import androidx.documentfile.provider.DocumentFile
import com.aeidolon.vaultexplorer.container.ContainerDocumentsProvider
import com.aeidolon.vaultexplorer.saf.SafFolderGrants
import com.aeidolon.vaultexplorer.saf.UriToPath
import com.aeidolon.vaultexplorer.util.quietly
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.util.concurrent.ExecutorService
import com.aeidolon.vaultexplorer.MainActivity
import com.aeidolon.vaultexplorer.NativeOpSupport
import com.aeidolon.vaultexplorer.PendingActivityResult
import com.aeidolon.vaultexplorer.SafSplitResolver
import com.aeidolon.vaultexplorer.UriNameResolver
import com.aeidolon.vaultexplorer.VeLog

/**
 * SAF pickers for every vault type: the classic single-file
 * ACTION_OPEN_DOCUMENT picker for VeraCrypt/LUKS/BitLocker containers, the
 * ACTION_OPEN_DOCUMENT_TREE folder picker for the three directory-backed
 * vault formats (Cryptomator, gocryptfs, CryFS), and the multi-select
 * keyfile picker. Each pick launcher must be registered on the Activity
 * before it leaves the CREATED state, so this class has to be constructed
 * as an eager (non-lazy) MainActivity property — see the launcher
 * properties below, and [NativeOpSupport]'s doc comment for the related
 * "don't touch Context in a constructor" trap this class avoids by only
 * ever reading activity.contentResolver inside a launcher callback (never
 * at construction time).
 */
class VaultPickerHandlers(
    private val activity: MainActivity,
    private val pendingResult: PendingActivityResult,
    private val ioExecutor: ExecutorService,
) {
    /** The channel methods this group serves; see [ChannelRouter]. */
    fun registerRoutes(router: ChannelRouter) {
        router.route("pickContainer", ::handlePickContainer)
        router.route("pickCryptomatorVault", ::handlePickCryptomatorVault)
        router.route("pickGocryptfsVault", ::handlePickGocryptfsVault)
        router.route("pickCryfsVault", ::handlePickCryfsVault)
        router.route("pickKeyfiles", ::handlePickKeyfiles)
        router.route("pickCryptoFiles", ::handlePickCryptoFiles)
        router.route("pickArchiveFile", ::handlePickArchiveFile)
        router.route("pickExtractFolder", ::handlePickExtractFolder)
        router.route("pickFolderVaultForRepair", ::handlePickFolderVaultForRepair)
    }

    // Decides which system picker write-needing picks go to; see its doc
    // comment for why HyperOS 3 needs the AOSP picker.
    private val router = SystemPickerRouter(activity)

    /**
     * Registers [SystemPickerRouter.ROUTED_SLOT_COUNT] launchers bound to the
     * same [onResult] handler so any fallback retry inside [SystemPickerRouter]
     * can switch to an unused request code instead of sharing one that may
     * receive a delayed OS `RESULT_CANCELED` after a failed launch.
     */
    private fun registerRoutedPickerLauncher(
        onResult: (ActivityResult) -> Unit,
    ): RoutedPickerLauncher = RoutedPickerLauncher(
        List(SystemPickerRouter.ROUTED_SLOT_COUNT) {
            activity.registerForActivityResult(
                ActivityResultContracts.StartActivityForResult(),
                onResult,
            )
        },
    )

    private fun detectVaultFormatInFolder(uri: Uri): String? {
        if (com.aeidolon.vaultexplorer.cryfs.CryfsVault.looksLikeVault(activity, uri)) return "cryfs"
        if (com.aeidolon.vaultexplorer.cryptomator.CryptomatorVault.looksLikeVault(activity, uri)) return "cryptomator"
        if (com.aeidolon.vaultexplorer.gocryptfs.GocryptfsVault.looksLikeVault(activity, uri)) return "gocryptfs"
        return null
    }

    // Holds an in-flight pick's Flutter result -- plus the exact payload to
    // reply with -- while a follow-up ACTION_OPEN_DOCUMENT_TREE prompt is on
    // screen (see requestSplitParentFolder below). Deliberately bypasses
    // [pendingResult] for this second hop (rather than stash/take again)
    // since this is an internal implementation detail of finishing one
    // pick, not a new Flutter-visible picker operation.
    //
    // [payload] is whatever the *original* pick would have replied with had
    // no follow-up been needed: a single {uri, displayName} map for
    // pickContainer, or a one-element list of them for pickCryptoFiles. The
    // follow-up itself never alters it, it only decides *when* it's sent.
    private data class SplitFolderFollowUp(
        val res: MethodChannel.Result,
        val fileUri: Uri,
        val payload: Any?,
    )
    @Volatile private var pendingSplitFolderFollowUp: SplitFolderFollowUp? = null

    // True only while a pickCryptoFiles call that opted in via
    // `requestSplitFolderAccess` is on screen. pickCryptoFiles is shared by
    // the composite-carrier picker, the encrypt/decrypt tool and the hash
    // verifier, none of which have any use for sibling-part access -- only
    // the unlock flow does, so it's opt-in rather than always-on.
    @Volatile private var cryptoPickWantsSplitFolderAccess = false

    /**
     * True when a just-picked single document is a split part whose sibling
     * parts we currently have no way to enumerate, i.e. we need the user to
     * grant the parent folder before the mount can ever find ".002",
     * ".003", ... Must not run on the main thread's critical path for long;
     * callers use [ioExecutor].
     *
     * A single ACTION_OPEN_DOCUMENT pick only grants access to this one
     * document -- never its siblings. That's fine for a plain container, but
     * a split part (".001"/".part1"/...) needs SafSplitResolver to enumerate
     * its siblings later, which requires tree-level access to the parent
     * folder. Raw local files get that for free via UriToPath.getRawFile (no
     * SAF ACL involved -- only true with All Files Access), so everything
     * else prompts once; SafFolderGrants persists the answer so it never
     * happens twice for the same folder.
     */
    private fun needsSplitParentFolder(uri: Uri, name: String): Boolean {
        if (!SafSplitResolver.isSplitFileName(name)) return false
        if (UriToPath.getRawFile(activity, uri) != null) return false
        return !SafFolderGrants.hasCoveringTreeGrant(activity, uri)
    }

    /**
     * Parks [res] and launches the follow-up folder picker for [fileUri];
     * [payload] is delivered to [res] once that picker finishes (whether or
     * not the user granted anything -- see pickParentFolderForSplitLauncher).
     * Safe to call from any thread.
     */
    private fun requestSplitParentFolder(res: MethodChannel.Result, fileUri: Uri, payload: Any?) {
        pendingSplitFolderFollowUp = SplitFolderFollowUp(res, fileUri, payload)
        activity.runOnUiThread {
            val treeIntent = Intent(Intent.ACTION_OPEN_DOCUMENT_TREE).apply {
                // Best-effort hint to open at the file's own location;
                // providers are free to ignore this.
                quietly { putExtra(DocumentsContract.EXTRA_INITIAL_URI, fileUri) }
            }
            try {
                pickParentFolderForSplitLauncher.launch(treeIntent)
            } catch (e: Exception) {
                // No app can handle ACTION_OPEN_DOCUMENT_TREE (or the
                // launch failed some other way). Never strand the Flutter
                // result on that -- fall through with the single file, same
                // as if the user had declined the prompt.
                VeLog.w("VaultPickerHandlers", e) { "split parent-folder prompt failed to launch" }
                pendingSplitFolderFollowUp = null
                res.success(payload)
            }
        }
    }

    /**
     * Persists the grant the picker handed back for a container file.
     *
     * takePersistableUriPermission is all-or-nothing: asking for READ|WRITE
     * when the picker only offered READ throws and persists nothing at all,
     * which the previous blanket call silently swallowed. Take what was
     * actually offered, fall back to READ, and log the outcome so a
     * "container opens read-only on device X" report can be diagnosed from the
     * exported log (same fields as pickExtractFolder).
     *
     * Returns whether the app can actually write through [uri] after this:
     * a persisted write grant, or a temporary one the picker handed out that
     * could not be persisted. It feeds [tryRetryThroughAospOnUi]. Raw-path
     * access via All Files Access is checked by the callers, not here.
     */
    private fun persistPickedContainerGrant(
        uri: Uri,
        resultFlags: Int,
        source: String = "pickContainer",
        resultShape: String = "data",
    ): Boolean {
        val readFlag = Intent.FLAG_GRANT_READ_URI_PERMISSION
        val offeredFlags = resultFlags and (readFlag or Intent.FLAG_GRANT_WRITE_URI_PERMISSION)
        // What the picker offered; if its result intent carries no grant flags
        // at all, keep the previous behaviour of asking for read+write first.
        val firstChoice = if (offeredFlags != 0) offeredFlags else readFlag or Intent.FLAG_GRANT_WRITE_URI_PERMISSION
        val candidates = if (firstChoice == readFlag) listOf(readFlag) else listOf(firstChoice, readFlag)
        var takeError: String? = null
        for (flags in candidates) {
            try {
                activity.contentResolver.takePersistableUriPermission(uri, flags)
                takeError = null
                break
            } catch (e: Exception) {
                takeError = e.javaClass.simpleName
            }
        }
        val persisted = activity.contentResolver.persistedUriPermissions
            .firstOrNull { it.uri == uri || it.uri.toString() == uri.toString() }
        val writeGranted = persisted?.isWritePermission == true || hasTemporaryWriteGrant(uri)
        VeLog.w("VaultPickerHandlers") {
            "$source grant: authority=${uri.authority}, resultShape=$resultShape, " +
                "pickerRoute=${router.currentRoute()}, writeUsable=$writeGranted, " +
                "persistableFlagOffered=${(resultFlags and Intent.FLAG_GRANT_PERSISTABLE_URI_PERMISSION) != 0}, " +
                "offeredRead=${(offeredFlags and Intent.FLAG_GRANT_READ_URI_PERMISSION) != 0}, " +
                "offeredWrite=${(offeredFlags and Intent.FLAG_GRANT_WRITE_URI_PERMISSION) != 0}, " +
                "persistedRead=${persisted?.isReadPermission == true}, " +
                "persistedWrite=${persisted?.isWritePermission == true}, " +
                "takeError=${takeError ?: "none"}"
        }
        return writeGranted
    }

    /**
     * True when the system currently lets this process write through [uri],
     * whether or not the grant could be made persistable.
     */
    private fun hasTemporaryWriteGrant(uri: Uri): Boolean = try {
        activity.checkUriPermission(
            uri, Process.myPid(), Process.myUid(), Intent.FLAG_GRANT_WRITE_URI_PERMISSION,
        ) == PackageManager.PERMISSION_GRANTED
    } catch (_: Exception) {
        false
    }

    /**
     * UI thread only. When the pick that just finished gave no usable write
     * access (and the router wants a retry), parks [res] again and relaunches
     * the pick through the AOSP picker; returns true if that happened, in
     * which case the caller must stop and not reply. Returns false when the
     * pick should be delivered as is.
     *
     * [writeUsable] must already include the All Files Access raw-path case,
     * since a raw-writable file needs no SAF write grant at all.
     */
    private fun tryRetryThroughAospOnUi(res: MethodChannel.Result, uri: Uri, writeUsable: Boolean): Boolean {
        if (!router.shouldRetryThroughAosp(uri, writeUsable)) return false
        pendingResult.stash(res)
        if (router.relaunchThroughAosp()) return true
        // The AOSP picker could not be started: un-park and deliver the pick we have.
        pendingResult.take()
        return false
    }

    private val pickContainerLauncher = registerRoutedPickerLauncher { activityResult ->
        val res = pendingResult.take() ?: return@registerRoutedPickerLauncher
        val data = activityResult.data
        if (activityResult.resultCode == Activity.RESULT_OK && data?.data != null) {
            val uri = data.data!!
            ioExecutor.execute {
                val writeGranted = persistPickedContainerGrant(uri, data.flags)
                // A container on a raw-writable path needs no SAF write grant.
                val writeUsable = writeGranted || UriToPath.getRawFile(activity, uri) != null
                activity.runOnUiThread {
                    // The OEM picker (HyperOS 3) hands out read-only grants: if
                    // this one did, ask the AOSP picker instead. This callback
                    // then runs again for that second pick.
                    if (tryRetryThroughAospOnUi(res, uri, writeUsable)) return@runOnUiThread
                    ioExecutor.execute {
                        val name = UriNameResolver.resolve(activity.contentResolver, uri)
                        val payload = mapOf(
                            "uri" to uri.toString(),
                            "displayName" to name
                        )

                        if (needsSplitParentFolder(uri, name)) {
                            requestSplitParentFolder(res, uri, payload)
                        } else {
                            activity.runOnUiThread { res.success(payload) }
                        }
                    }
                }
            }
        } else {
            res.success(null)
        }
    }

    // Follow-up folder picker triggered by requestSplitParentFolder when the
    // picked file looks like a split part we can't enumerate siblings for.
    // Grants (and persists) tree-level access to its parent folder so
    // SafSplitResolver can actually enumerate ".002", ".003", etc. later,
    // then completes the *original* pick's Flutter result -- this picker is
    // invisible to the Dart side, which only ever sees one pick call
    // complete.
    private val pickParentFolderForSplitLauncher = activity.registerForActivityResult(
        ActivityResultContracts.StartActivityForResult()
    ) { activityResult ->
        val followUp = pendingSplitFolderFollowUp
        pendingSplitFolderFollowUp = null
        if (followUp == null) return@registerForActivityResult
        val data = activityResult.data
        if (activityResult.resultCode == Activity.RESULT_OK && data?.data != null) {
            val treeUri = data.data!!
            ioExecutor.execute {
                // Some providers only hand out a read-only tree grant, in
                // which case persisting with WRITE throws. That must not
                // stop us from persisting (and recording) the read grant --
                // listing sibling parts only needs read access -- so try
                // read+write first and degrade to read-only.
                var persisted = false
                try {
                    activity.contentResolver.takePersistableUriPermission(
                        treeUri,
                        Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_GRANT_WRITE_URI_PERMISSION
                    )
                    persisted = true
                } catch (_: SecurityException) {
                    try {
                        activity.contentResolver.takePersistableUriPermission(
                            treeUri,
                            Intent.FLAG_GRANT_READ_URI_PERMISSION
                        )
                        persisted = true
                    } catch (_: SecurityException) {}
                }
                // SafFolderGrants.findRecordedTreeUri re-verifies the grant
                // is actually still held before trusting a record, so only
                // record when persisting succeeded.
                if (persisted) {
                    SafFolderGrants.recordTreeForFile(activity, followUp.fileUri, treeUri)
                }
                activity.runOnUiThread { followUp.res.success(followUp.payload) }
            }
        } else {
            // User declined folder access. Don't block the pick over it --
            // fall through with just the single file. SafSplitResolver will
            // simply fail to find siblings and the container mounts (or
            // fails) as a single file, rather than the picker itself
            // failing.
            followUp.res.success(followUp.payload)
        }
    }

    /**
     * Registers a launcher for a folder-vault picker: takes the persistable
     * grant, sniffs the vault format in the picked folder and replies with
     * `uri`, `displayName`, `looksLikeVault` and `format` (or null when the
     * picker was dismissed). Each caller gets its own launcher so the entry
     * points stay independent of one another.
     */
    private fun registerFolderVaultPickerLauncher() = registerRoutedPickerLauncher { activityResult ->
        val res = pendingResult.take() ?: return@registerRoutedPickerLauncher
        val data = activityResult.data
        if (activityResult.resultCode == Activity.RESULT_OK && data?.data != null) {
            val uri = data.data!!
            ioExecutor.execute {
                // Take what the picker actually offered. The old blanket
                // READ|WRITE request threw when only READ was offered and
                // persisted nothing at all, so a folder vault picked through
                // a read-only picker lost even its read access after a restart.
                val writeGranted = persistPickedContainerGrant(
                    uri, data.flags, source = "pickFolderVault", resultShape = "tree",
                )
                val writeUsable = writeGranted || UriToPath.getRawFile(activity, uri) != null
                activity.runOnUiThread {
                    if (tryRetryThroughAospOnUi(res, uri, writeUsable)) return@runOnUiThread
                    ioExecutor.execute {
                        val format = detectVaultFormatInFolder(uri)
                        val name = UriNameResolver.resolve(activity.contentResolver, uri)
                        activity.runOnUiThread {
                            res.success(mapOf(
                                "uri" to uri.toString(),
                                "displayName" to name,
                                "looksLikeVault" to (format != null),
                                "format" to format,
                            ))
                        }
                    }
                }
            }
        } else {
            res.success(null)
        }
    }

    private val pickCryptomatorVaultLauncher = registerFolderVaultPickerLauncher()
    private val pickGocryptfsVaultLauncher = registerFolderVaultPickerLauncher()
    private val pickCryfsVaultLauncher = registerFolderVaultPickerLauncher()

    // Check & Repair tool's folder-vault picker (see
    // foldercheck/FolderVaultChecker.kt and RepairHandlers.handleCheckFolderVault).
    private val pickFolderVaultForRepairLauncher = registerFolderVaultPickerLauncher()

    // Used by the decoy Archive Explorer screen to let the user open a zip
    // that isn't sitting in the public Downloads folder. Unlike the other
    // launchers here, this doesn't take a persistable URI permission -- the
    // decoy screen only ever operates through plain dart:io, so all it
    // needs back is a real filesystem path (resolved via [UriToPath]) that
    // it can hand to [ArchiveContext.open] the same way it already does
    // for files it finds itself. If the picked document can't be resolved
    // to a raw path (e.g. it lives on a provider with no on-disk backing,
    // or "All files access" hasn't been granted), `path` comes back null
    // and the Dart side shows a friendly error instead of trying to open
    // a content:// URI the archive decoder doesn't understand.
    private val pickArchiveFileLauncher = activity.registerForActivityResult(
        ActivityResultContracts.StartActivityForResult()
    ) { activityResult ->
        val res = pendingResult.take() ?: return@registerForActivityResult
        val data = activityResult.data
        if (activityResult.resultCode == Activity.RESULT_OK && data?.data != null) {
            val uri = data.data!!
            ioExecutor.execute {
                val path = UriToPath.getRawPath(uri)
                val name = UriNameResolver.resolve(activity.contentResolver, uri)
                activity.runOnUiThread {
                    res.success(mapOf("path" to path, "displayName" to name))
                }
            }
        } else {
            res.success(null)
        }
    }

    private val pickExtractFolderLauncher = registerRoutedPickerLauncher { activityResult ->
        val res = pendingResult.take() ?: return@registerRoutedPickerLauncher
        val data = activityResult.data
        if (activityResult.resultCode == Activity.RESULT_OK && data?.data != null) {
            val uri = data.data!!

            // Refuse to let the user add one of this app's own exposed SAF
            // roots back to itself as an "external storage" location -- the
            // whole-vault root and every per-folder root (see
            // FolderDocumentProviderHandlers) are all served by this one
            // ContainerDocumentsProvider authority, so that content is
            // already reachable directly inside the app. Looping it back in
            // through SAF would just be a confusing, redundant alias for
            // the same data (and, if pointed at a currently-unlocked
            // session, is nonsensical to browse "as" a separate storage).
            // Checked before taking a persistable permission grant, so we
            // don't bother acquiring one for content we're about to reject.
            if (uri.authority == ContainerDocumentsProvider.AUTHORITY) {
                VeLog.i("VaultPickerHandlers") { "pickExtractFolder: rejected self-referential pick, uri=$uri" }
                activity.runOnUiThread {
                    res.success(mapOf("selfReference" to true))
                }
                return@registerRoutedPickerLauncher
            }

            val takeFlags = (data.flags and (Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_GRANT_WRITE_URI_PERMISSION))
            val persistableFlagOffered =
                (data.flags and Intent.FLAG_GRANT_PERSISTABLE_URI_PERMISSION) != 0
            var takeError: String? = null
            try {
                activity.contentResolver.takePersistableUriPermission(uri, takeFlags)
            } catch (e: Exception) {
                takeError = e.javaClass.simpleName
                try {
                    activity.contentResolver.takePersistableUriPermission(uri, Intent.FLAG_GRANT_READ_URI_PERMISSION)
                    takeError = null
                } catch (fallbackError: Exception) {
                    takeError = fallbackError.javaClass.simpleName
                }
            }
            val persistedPermissions = activity.contentResolver.persistedUriPermissions
            val exactPersistedGrant = persistedPermissions
                .firstOrNull { it.uri == uri || it.uri.toString() == uri.toString() }
            val folderWriteGranted =
                exactPersistedGrant?.isWritePermission == true || hasTemporaryWriteGrant(uri)
            VeLog.w("VaultPickerHandlers") {
                "pickExtractFolder grant: authority=${uri.authority}, pickerRoute=${router.currentRoute()}, " +
                    "writeUsable=$folderWriteGranted, persistableFlagOffered=$persistableFlagOffered, " +
                    "offeredRead=${(takeFlags and Intent.FLAG_GRANT_READ_URI_PERMISSION) != 0}, " +
                    "offeredWrite=${(takeFlags and Intent.FLAG_GRANT_WRITE_URI_PERMISSION) != 0}, " +
                    "exactPersistedRead=${exactPersistedGrant?.isReadPermission == true}, " +
                    "exactPersistedWrite=${exactPersistedGrant?.isWritePermission == true}, " +
                    "sameAuthorityGrantCount=${persistedPermissions.count { it.uri.authority == uri.authority }}, " +
                    "takeError=${takeError ?: "none"}"
            }
            // Same OEM-picker retry as the vault pickers: an export / storage
            // folder that cannot be written is useless, so offer the AOSP picker.
            if (tryRetryThroughAospOnUi(res, uri, folderWriteGranted || UriToPath.getRawFile(activity, uri) != null)) {
                return@registerRoutedPickerLauncher
            }
            ioExecutor.execute {
                var path = UriToPath.getRawPath(uri)
                if (path.isNullOrEmpty()) {
                    path = resolveTreeUriToPath(activity, uri)
                }

                var name = DocumentFile.fromTreeUri(activity, uri)?.name
                if (name.isNullOrEmpty() || name.contains("acc=") || name.contains("encoded=")) {
                    try {
                        val docId = DocumentsContract.getTreeDocumentId(uri)
                        val docUri = DocumentsContract.buildDocumentUriUsingTree(uri, docId)
                        activity.contentResolver.query(docUri, arrayOf(DocumentsContract.Document.COLUMN_DISPLAY_NAME), null, null, null)?.use { c ->
                            if (c.moveToFirst()) {
                                name = c.getString(0)
                            }
                        }
                    } catch (_: Exception) {}
                }

                if (name.isNullOrEmpty() || name!!.contains("acc=") || name == "primary" || name!!.matches(Regex("^[0-9A-Fa-f]{4}-[0-9A-Fa-f]{4}$"))) {
                    name = when (uri.authority) {
                        "com.google.android.apps.docs.storage" -> "Google Drive"
                        "org.nextcloud.documents" -> "Nextcloud"
                        "com.microsoft.skydrive.content.StorageAccessProvider" -> "OneDrive"
                        "com.dropbox.android.provider.SDK" -> "Dropbox"
                        else -> UriNameResolver.resolve(activity.contentResolver, uri)
                    }
                }

                if (name!!.contains("acc=") || name!!.isEmpty()) {
                    name = if (uri.authority == "com.google.android.apps.docs.storage") "Google Drive" else "Cloud Storage"
                }

                VeLog.i("VaultPickerHandlers") {
                    "pickExtractFolder resolved: authority=${uri.authority}, " +
                        "pathResolved=${!path.isNullOrEmpty()}, displayNamePresent=${!name.isNullOrEmpty()}"
                }

                activity.runOnUiThread {
                    res.success(mapOf("path" to path, "displayName" to name, "treeUri" to uri.toString()))
                }
            }
        } else {
            res.success(null)
        }
    }

    private fun resolveTreeUriToPath(context: android.content.Context, uri: Uri): String? {
        // A folder picked from the Private Space / a work profile has no path here.
        if (com.aeidolon.vaultexplorer.RawFileResolver.isOtherUserUri(uri)) return null
        try {
            val docId = if (DocumentsContract.isTreeUri(uri)) {
                DocumentsContract.getTreeDocumentId(uri)
            } else {
                DocumentsContract.getDocumentId(uri)
            } ?: return null

            val split = docId.split(":")
            if (split.isEmpty()) return null
            val type = split[0]
            val relativePath = if (split.size > 1) split[1].trimStart('/') else ""

            if ("primary".equals(type, ignoreCase = true)) {
                val base = android.os.Environment.getExternalStorageDirectory().absolutePath
                return if (relativePath.isNotEmpty()) "$base/$relativePath" else base
            }

            // Removable SD Card / USB volume UUID matching
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
                val sm = context.getSystemService(android.content.Context.STORAGE_SERVICE) as android.os.storage.StorageManager
                for (vol in sm.storageVolumes) {
                    val uuid = vol.uuid
                    if (uuid != null && uuid.equals(type, ignoreCase = true)) {
                        val dir = vol.directory
                        if (dir != null) {
                            return if (relativePath.isNotEmpty()) "${dir.absolutePath}/$relativePath" else dir.absolutePath
                        }
                    }
                }
            }

            // Standard Linux mount fallback: /storage/XXXX-XXXX
            val candidate = java.io.File("/storage/$type", relativePath)
            if (candidate.exists()) return candidate.absolutePath
            val rootCandidate = java.io.File("/storage/$type")
            if (rootCandidate.exists()) {
                return if (relativePath.isNotEmpty()) "${rootCandidate.absolutePath}/$relativePath" else rootCandidate.absolutePath
            }
        } catch (_: Exception) {}
        return null
    }

    private val pickKeyfilesLauncher = activity.registerForActivityResult(
        ActivityResultContracts.StartActivityForResult()
    ) { activityResult ->
        val res = pendingResult.take() ?: return@registerForActivityResult
        val data = activityResult.data
        if (activityResult.resultCode != Activity.RESULT_OK || data == null) {
            res.success(null)
            return@registerForActivityResult
        }
        val uris = mutableListOf<Uri>()
        data.clipData?.let { clip ->
            for (i in 0 until clip.itemCount) uris.add(clip.getItemAt(i).uri)
        }
        if (uris.isEmpty()) data.data?.let { uris.add(it) }

        val picked = uris.mapNotNull { uri ->
            try {
                activity.contentResolver.takePersistableUriPermission(uri, Intent.FLAG_GRANT_READ_URI_PERMISSION)
            } catch (_: SecurityException) {}
            try {
                mapOf(
                    "uri" to uri.toString(),
                    "displayName" to UriNameResolver.resolve(activity.contentResolver, uri)
                )
            } catch (_: Exception) { null }
        }
        res.success(picked)
    }

    // Multi-select source-file picker for the encrypt/decrypt file tool's
    // batch mode. Same shape as pickKeyfilesLauncher (clipData fan-out,
    // best-effort persistable-permission grant, uri/displayName map per
    // item) but kept as its own launcher/handler pair -- see
    // pickCryptoFiles's doc comment in vault_explorer_api_container_lifecycle.dart.
    //
    // This is also the unlock sheet's container picker (so composite
    // containers can be multi-selected), which means it has to do the same
    // split-part folder follow-up as pickContainerLauncher above -- but only
    // when the caller opts in (see cryptoPickWantsSplitFolderAccess) and
    // exactly one document came back. A multi-selection is a composite
    // carrier set, never "the first part of a split container".
    private val pickCryptoFilesLauncher = registerRoutedPickerLauncher { activityResult ->
        val res = pendingResult.take() ?: return@registerRoutedPickerLauncher
        val wantsSplitFolderAccess = cryptoPickWantsSplitFolderAccess
        cryptoPickWantsSplitFolderAccess = false
        val data = activityResult.data
        if (activityResult.resultCode != Activity.RESULT_OK || data == null) {
            res.success(null)
            return@registerRoutedPickerLauncher
        }
        val uris = mutableListOf<Uri>()
        data.clipData?.let { clip ->
            for (i in 0 until clip.itemCount) uris.add(clip.getItemAt(i).uri)
        }
        if (uris.isEmpty()) data.data?.let { uris.add(it) }
        // This is the unlock sheet's container picker, so it is the grant the
        // mounted container will live on. Persist what the picker actually
        // offered and log it (read-only grants from vendor pickers otherwise
        // only show up later as a container that cannot be written).
        val resultShape = if (data.clipData != null) "clip(${uris.size})" else "data"
        var allWriteUsable = true
        val picked = uris.mapNotNull { uri ->
            val writeGranted = persistPickedContainerGrant(
                uri, data.flags, source = "pickCryptoFiles", resultShape = resultShape,
            )
            if (!writeGranted && UriToPath.getRawFile(activity, uri) == null) allWriteUsable = false
            try {
                mapOf(
                    "uri" to uri.toString(),
                    "displayName" to UriNameResolver.resolve(activity.contentResolver, uri)
                )
            } catch (_: Exception) { null }
        }

        // Only picks that will be mounted need write access (see
        // handlePickCryptoFiles); the router ignores the rest. The retry
        // decision looks at the first pick's provider, which is the same
        // provider for the whole multi-selection in practice.
        if (uris.isNotEmpty() && tryRetryThroughAospOnUi(res, uris.first(), allWriteUsable)) {
            // Re-arm the opt-in for the second pick's callback.
            cryptoPickWantsSplitFolderAccess = wantsSplitFolderAccess
            return@registerRoutedPickerLauncher
        }

        if (wantsSplitFolderAccess && picked.size == 1) {
            val only = picked[0]
            val onlyUri = Uri.parse(only.getValue("uri"))
            val onlyName = only.getValue("displayName")
            // Off the main thread, same as pickContainerLauncher: the
            // covering-grant lookup walks persistedUriPermissions.
            ioExecutor.execute {
                if (needsSplitParentFolder(onlyUri, onlyName)) {
                    requestSplitParentFolder(res, onlyUri, picked)
                } else {
                    activity.runOnUiThread { res.success(picked) }
                }
            }
            return@registerRoutedPickerLauncher
        }
        res.success(picked)
    }

    fun handlePickContainer(call: MethodCall, result: MethodChannel.Result) {
        pendingResult.stash(result)
        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
            addCategory(Intent.CATEGORY_OPENABLE)
            type = "*/*"
            // Same single-document shape the HyperOS 3 / Android 16 picker
            // documentation uses (type plus EXTRA_MIME_TYPES).
            putExtra(Intent.EXTRA_MIME_TYPES, arrayOf("*/*"))
            // Ask for write access explicitly. The AOSP picker grants it
            // regardless, but OEM pickers may key off the request flags, and a
            // read-only grant leaves the container unable to write.
            addFlags(WRITE_PICK_FLAGS)
        }
        // A container is mounted read-write, so it needs a write grant.
        router.launch(pickContainerLauncher, intent, needsWrite = true)
    }

    fun handlePickCryptomatorVault(call: MethodCall, result: MethodChannel.Result) {
        pendingResult.stash(result)
        router.launch(pickCryptomatorVaultLauncher, treeIntent(), needsWrite = true)
    }

    fun handlePickGocryptfsVault(call: MethodCall, result: MethodChannel.Result) {
        pendingResult.stash(result)
        router.launch(pickGocryptfsVaultLauncher, treeIntent(), needsWrite = true)
    }

    fun handlePickCryfsVault(call: MethodCall, result: MethodChannel.Result) {
        pendingResult.stash(result)
        router.launch(pickCryfsVaultLauncher, treeIntent(), needsWrite = true)
    }

    fun handlePickFolderVaultForRepair(call: MethodCall, result: MethodChannel.Result) {
        pendingResult.stash(result)
        router.launch(pickFolderVaultForRepairLauncher, treeIntent(), needsWrite = true)
    }

    fun handlePickArchiveFile(call: MethodCall, result: MethodChannel.Result) {
        pendingResult.stash(result)
        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
            addCategory(Intent.CATEGORY_OPENABLE)
            type = "application/zip"
            putExtra(Intent.EXTRA_MIME_TYPES, arrayOf("application/zip", "application/x-zip-compressed"))
        }
        pickArchiveFileLauncher.launch(intent)
    }

    fun handlePickExtractFolder(call: MethodCall, result: MethodChannel.Result) {
        pendingResult.stash(result)
        router.launch(pickExtractFolderLauncher, treeIntent(), needsWrite = true)
    }

    fun handlePickKeyfiles(call: MethodCall, result: MethodChannel.Result) {
        pendingResult.stash(result)
        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
            addCategory(Intent.CATEGORY_OPENABLE)
            type = "*/*"
            putExtra(Intent.EXTRA_ALLOW_MULTIPLE, true)
        }
        pickKeyfilesLauncher.launch(intent)
    }

    fun handlePickCryptoFiles(call: MethodCall, result: MethodChannel.Result) {
        pendingResult.stash(result)
        cryptoPickWantsSplitFolderAccess = call.argument<Boolean>("requestSplitFolderAccess") == true
        // Multi-select by default (crypto tool, hash verifier, composite
        // builder). The unlock sheet asks for a single document instead: that
        // is the plain "pick one file" request, with the MIME-type extra the
        // HyperOS 3 / Android 16 picker documentation uses, and it is the
        // shape VaultPony's picker has.
        val allowMultiple = call.argument<Boolean>("allowMultiple") != false
        // The unlock sheet (requestSplitFolderAccess) and the composite
        // carrier pickers (needsWrite) mount what they pick read-write, so
        // they need a write grant; the crypto tool and hash verifier only read.
        val needsWrite = cryptoPickWantsSplitFolderAccess || call.argument<Boolean>("needsWrite") == true
        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
            addCategory(Intent.CATEGORY_OPENABLE)
            type = "*/*"
            if (allowMultiple) {
                putExtra(Intent.EXTRA_ALLOW_MULTIPLE, true)
            } else {
                putExtra(Intent.EXTRA_MIME_TYPES, arrayOf("*/*"))
            }
        }
        if (needsWrite) intent.addFlags(WRITE_PICK_FLAGS)
        router.launch(pickCryptoFilesLauncher, intent, needsWrite)
    }

    /** ACTION_OPEN_DOCUMENT_TREE asking for a persistable read+write grant on the whole subtree. */
    private fun treeIntent(): Intent = Intent(Intent.ACTION_OPEN_DOCUMENT_TREE).apply {
        addFlags(WRITE_PICK_FLAGS or Intent.FLAG_GRANT_PREFIX_URI_PERMISSION)
    }

    private companion object {
        const val WRITE_PICK_FLAGS =
            Intent.FLAG_GRANT_READ_URI_PERMISSION or
                Intent.FLAG_GRANT_WRITE_URI_PERMISSION or
                Intent.FLAG_GRANT_PERSISTABLE_URI_PERMISSION
    }
}