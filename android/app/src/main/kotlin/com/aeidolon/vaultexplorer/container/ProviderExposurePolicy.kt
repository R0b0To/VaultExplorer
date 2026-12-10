package com.aeidolon.vaultexplorer.container

/**
 * Decides whether a path inside an unlocked vault is currently exposed to
 * other apps through [ContainerDocumentsProvider].
 *
 * A path is exposed when the vault as a whole is exposed (the container-wide
 * [ContainerSession.documentProvider] toggle), or when it is one of the
 * folders mounted through [ContainerSession.subFolderMounts] or lives inside
 * one. Everything else is not, even though the vault is unlocked.
 *
 * Why this exists: an app that picked a folder through the system file
 * picker holds a persisted URI grant. That grant does not depend on the
 * folder still being listed as a root, so removing the root (Unmount in the
 * folder menu, Eject in the Files app) hid the folder without ending the
 * access of apps that already had the grant. The provider now asks this
 * policy before serving any document, so the root list and the data calls
 * agree.
 *
 * Kept free of Android and session types so it is plain-JVM testable.
 */
internal object ProviderExposurePolicy {

    /**
     * @param wholeVaultExposed [ContainerSession.documentProvider]
     * @param exposedFolders    keys of [ContainerSession.subFolderMounts]
     *                          (in-vault paths, no leading or trailing slash)
     * @param fatPath           the in-vault path being asked about; empty is
     *                          the vault root
     */
    fun isExposed(
        wholeVaultExposed: Boolean,
        exposedFolders: Collection<String>,
        fatPath: String,
    ): Boolean {
        if (wholeVaultExposed) return true
        // With only folders exposed, the vault root itself is not.
        if (fatPath.isEmpty()) return false
        if (exposedFolders.isEmpty()) return false
        // A path that climbs or doubles up ("Shared/../Private", "a//b")
        // must never be judged by its prefix: prefix matching would call
        // "Shared/../Private" a descendant of "Shared".
        if (!isCanonical(fatPath)) return false

        for (folder in exposedFolders) {
            if (folder.isEmpty()) continue
            if (fatPath == folder) return true
            if (fatPath.length > folder.length &&
                fatPath.startsWith(folder) &&
                fatPath[folder.length] == '/'
            ) {
                return true
            }
        }
        return false
    }

    private fun isCanonical(fatPath: String): Boolean {
        for (segment in fatPath.split('/')) {
            if (segment.isEmpty() || segment == "." || segment == "..") return false
        }
        return true
    }
}
