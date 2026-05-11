package com.stabilix.doc_scanner

import android.app.Activity
import android.content.Intent
import android.content.IntentSender
import androidx.activity.result.IntentSenderRequest
import androidx.activity.result.contract.ActivityResultContracts
import com.google.mlkit.vision.documentscanner.GmsDocumentScanner
import com.google.mlkit.vision.documentscanner.GmsDocumentScannerOptions
import com.google.mlkit.vision.documentscanner.GmsDocumentScanning
import com.google.mlkit.vision.documentscanner.GmsDocumentScanningResult
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

class DocScannerPlugin : FlutterPlugin, MethodChannel.MethodCallHandler, ActivityAware {
    private lateinit var channel: MethodChannel
    private var activity: Activity? = null
    private var pendingResult: MethodChannel.Result? = null
    private var activityBinding: ActivityPluginBinding? = null

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel = MethodChannel(binding.binaryMessenger, "doc_scanner")
        channel.setMethodCallHandler(this)
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        activityBinding = binding
        activity = binding.activity
        binding.addActivityResultListener { requestCode, resultCode, data ->
            if (pendingResult == null) return@addActivityResultListener false

            val gmsResult = GmsDocumentScanningResult.fromActivityResultIntent(data)
            if (resultCode == Activity.RESULT_OK && gmsResult != null) {
                val pages = gmsResult.pages?.map { page ->
                    page.imageUri.toString()
                }
                pendingResult?.success(pages)
            } else {
                pendingResult?.error("CANCELLED", "User cancelled document scan", null)
            }
            pendingResult = null
            true
        }
    }

    override fun onDetachedFromActivity() {
        activity = null
        activityBinding = null
    }

    override fun onDetachedFromActivityForConfigChanges() {
        activity = null
        activityBinding = null
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {
        onAttachedToActivity(binding)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        if (call.method == "scanDocument") {
            startScan(result)
        } else {
            result.notImplemented()
        }
    }

    private fun startScan(result: MethodChannel.Result) {
        val options = GmsDocumentScannerOptions.Builder()
            .setGalleryImportAllowed(true)
            .setPageLimit(5)
            .setResultFormats(GmsDocumentScannerOptions.RESULT_FORMAT_JPEG)
            .build()

        val scanner: GmsDocumentScanner = GmsDocumentScanning.getClient(options)

        scanner.getStartScanIntent(activity!!)
            .addOnSuccessListener { intentSender: IntentSender ->
                try {
                    activity?.startIntentSenderForResult(
                        intentSender,
                        1234, // requestCode
                        null,
                        0,
                        0,
                        0
                    )
                    pendingResult = result
                } catch (e: Exception) {
                    result.error("FAILED", e.localizedMessage, null)
                }
            }
            .addOnFailureListener { e ->
                result.error("FAILED", e.localizedMessage, null)
            }
    }
}
