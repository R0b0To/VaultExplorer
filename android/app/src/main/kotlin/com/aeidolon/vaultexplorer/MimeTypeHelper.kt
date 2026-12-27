package com.aeidolon.vaultexplorer

object MimeTypeHelper {
    /** The only mime type the system package installer registers for.
     *  An APK reported as `application/octet-stream` (what unknown
     *  extensions get) is offered to every generic file handler on the
     *  device and to the installer by none of them. */
    const val APK = "application/vnd.android.package-archive"

    private val BY_EXTENSION: Map<String, String> = mapOf(
        "png"   to "image/png",
        "jpg"   to "image/jpeg",
        "jpeg"  to "image/jpeg",
        "webp"  to "image/webp",
        "gif"   to "image/gif",
        "heic"  to "image/heic",
        "avif"  to "image/avif",
        "mp4"   to "video/mp4",
        "m4v"   to "video/mp4",
        "webm"  to "video/webm",
        "mkv"   to "video/x-matroska",
        "mov"   to "video/quicktime",
        "avi"   to "video/x-msvideo",
        "mpeg"  to "video/mpeg",
        "mpg"   to "video/mpeg",
        "mp3"   to "audio/mpeg",
        "m4a"   to "audio/mp4",
        "wav"   to "audio/wav",
        "flac"  to "audio/flac",
        "ogg"   to "audio/ogg",
        "aac"   to "audio/aac",
        "txt"   to "text/plain",
        "pdf"   to "application/pdf",
        "doc"   to "application/msword",
        "docx"  to "application/vnd.openxmlformats-officedocument.wordprocessingml.document",
        "xls"   to "application/vnd.ms-excel",
        "xlsx"  to "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet",
        "zip"   to "application/zip",
        "apk"   to APK,
        "html"  to "text/html",
        "htm"   to "text/html",
        "css"   to "text/css",
        "js"    to "text/javascript",
        "mjs"   to "text/javascript",
        "json"  to "application/json",
        "svg"   to "image/svg+xml",
        "ico"   to "image/x-icon",
        "bmp"   to "image/bmp",
        "woff2" to "font/woff2",
        "woff"  to "font/woff",
        "ttf"   to "font/ttf",
        "otf"   to "font/otf",
        "eot"   to "application/vnd.ms-fontobject",
        "xml"   to "application/xml",
    )

    /** Mime type for the extension after the last dot of [fileName] (case-insensitive), or octet-stream. */
    fun getMimeType(fileName: String): String =
        BY_EXTENSION[fileName.substringAfterLast('.', "").lowercase()] ?: "application/octet-stream"
}
