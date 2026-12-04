package com.example.file_crypto

import android.app.Activity
import android.content.Intent
import android.net.Uri
import android.os.Handler
import android.os.Looper
import androidx.documentfile.provider.DocumentFile
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.Executors

class MainActivity : FlutterActivity() {
    companion object {
        private const val SAF_CHANNEL = "com.intejor.file_crypto/saf"
        private const val REQUEST_OPEN_DOCUMENT_TREE = 4201
    }

    private var pendingTreeResult: MethodChannel.Result? = null
    private val ioExecutor = Executors.newSingleThreadExecutor()
    private val mainHandler = Handler(Looper.getMainLooper())

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, SAF_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "getPersistedTreeUri" -> handleGetPersistedTreeUri(result)
                    "openDocumentTree" -> handleOpenDocumentTree(result)
                    "createFileAsBytes" -> {
                        val treeUriStr = call.argument<String>("treeUri")
                        val displayName = call.argument<String>("displayName")
                        val mimeType = call.argument<String>("mimeType") ?: "application/octet-stream"
                        val bytes = call.argument<ByteArray>("bytes")
                        if (treeUriStr == null || displayName == null || bytes == null) {
                            result.error("INVALID_ARGS", "Missing required arguments", null)
                        } else {
                            handleCreateFileAsBytes(treeUriStr, displayName, mimeType, bytes, result)
                        }
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun handleGetPersistedTreeUri(result: MethodChannel.Result) {
        val persisted = contentResolver.persistedUriPermissions
        for (perm in persisted) {
            if (!perm.isWritePermission) continue
            val doc = DocumentFile.fromTreeUri(this, perm.uri)
            if (doc != null && doc.exists() && doc.canWrite()) {
                result.success(perm.uri.toString())
                return
            } else {
                try {
                    contentResolver.releasePersistableUriPermission(
                        perm.uri,
                        Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_GRANT_WRITE_URI_PERMISSION
                    )
                } catch (_: SecurityException) {
                    // Ignore already released permissions.
                }
            }
        }
        result.success(null)
    }

    private fun handleOpenDocumentTree(result: MethodChannel.Result) {
        if (pendingTreeResult != null) {
            result.error("ALREADY_ACTIVE", "Document tree picker is already open", null)
            return
        }
        pendingTreeResult = result
        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT_TREE).apply {
            addFlags(
                Intent.FLAG_GRANT_READ_URI_PERMISSION or
                    Intent.FLAG_GRANT_WRITE_URI_PERMISSION or
                    Intent.FLAG_GRANT_PERSISTABLE_URI_PERMISSION or
                    Intent.FLAG_GRANT_PREFIX_URI_PERMISSION
            )
        }
        @Suppress("DEPRECATION")
        startActivityForResult(intent, REQUEST_OPEN_DOCUMENT_TREE)
    }

    @Suppress("DEPRECATION")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (requestCode == REQUEST_OPEN_DOCUMENT_TREE) {
            val callback = pendingTreeResult
            pendingTreeResult = null

            val uri: Uri? = if (resultCode == Activity.RESULT_OK) data?.data else null
            if (uri != null) {
                try {
                    val flags = Intent.FLAG_GRANT_READ_URI_PERMISSION or
                        Intent.FLAG_GRANT_WRITE_URI_PERMISSION
                    contentResolver.takePersistableUriPermission(uri, flags)
                    callback?.success(uri.toString())
                } catch (e: Exception) {
                    callback?.error("PERMISSION_ERROR", e.message, null)
                }
            } else {
                callback?.success(null)
            }
            return
        }
        super.onActivityResult(requestCode, resultCode, data)
    }

    private fun handleCreateFileAsBytes(
        treeUriStr: String,
        displayName: String,
        mimeType: String,
        bytes: ByteArray,
        result: MethodChannel.Result
    ) {
        ioExecutor.execute {
            try {
                val treeUri = Uri.parse(treeUriStr)
                val treeDoc = DocumentFile.fromTreeUri(this, treeUri)
                    ?: throw IllegalStateException("Unable to access output directory")
                val created = treeDoc.createFile(mimeType, displayName)
                    ?: throw IllegalStateException("Unable to create file: $displayName")

                contentResolver.openOutputStream(created.uri)?.use { out ->
                    out.write(bytes)
                    out.flush()
                } ?: throw IllegalStateException("Unable to open output stream for $displayName")

                val savedName = created.name ?: displayName
                mainHandler.post { result.success(savedName) }
            } catch (e: Exception) {
                mainHandler.post { result.error("WRITE_ERROR", e.message, null) }
            }
        }
    }

    override fun onDestroy() {
        ioExecutor.shutdown()
        super.onDestroy()
    }
}
