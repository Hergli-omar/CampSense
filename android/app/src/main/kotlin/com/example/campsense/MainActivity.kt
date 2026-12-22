package com.example.campsense

import android.Manifest
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    companion object {
        private const val PHONE_CALL_CHANNEL = "com.example.campsense/phone_call"
        private const val CALL_PERMISSION_REQUEST_CODE = 4201
    }

    private var pendingPhoneNumber: String? = null
    private var pendingResult: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            PHONE_CALL_CHANNEL
        ).setMethodCallHandler { call, result ->
            if (call.method == "placeDirectCall") {
                val rawNumber = call.argument<String>("number")?.trim() ?: ""
                val sanitized = rawNumber.replace(Regex("\\s+"), "")
                if (sanitized.isEmpty() || !Regex("^[+0-9*#()-]+$").matches(sanitized)) {
                    result.success("failed")
                    return@setMethodCallHandler
                }
                handleDirectCall(sanitized, result)
            } else {
                result.notImplemented()
            }
        }
    }

    private fun handleDirectCall(number: String, result: MethodChannel.Result) {
        val hasPermission = Build.VERSION.SDK_INT < Build.VERSION_CODES.M ||
            ContextCompat.checkSelfPermission(
                this,
                Manifest.permission.CALL_PHONE
            ) == PackageManager.PERMISSION_GRANTED

        if (hasPermission) {
            result.success(startCallIntent(number))
            return
        }

        // Complete any stale pending request so Flutter never hangs.
        pendingResult?.success("cancelled")
        pendingPhoneNumber = number
        pendingResult = result
        ActivityCompat.requestPermissions(
            this,
            arrayOf(Manifest.permission.CALL_PHONE),
            CALL_PERMISSION_REQUEST_CODE
        )
    }

    private fun startCallIntent(number: String): String {
        return try {
            val intent = Intent(Intent.ACTION_CALL).apply {
                data = Uri.parse("tel:$number")
            }
            startActivity(intent)
            "called"
        } catch (_: Exception) {
            "failed"
        }
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray
    ) {
        if (requestCode == CALL_PERMISSION_REQUEST_CODE) {
            val result = pendingResult
            val number = pendingPhoneNumber
            pendingResult = null
            pendingPhoneNumber = null

            val granted = grantResults.isNotEmpty() &&
                grantResults[0] == PackageManager.PERMISSION_GRANTED
            if (granted && number != null) {
                result?.success(startCallIntent(number))
            } else {
                result?.success("permission_denied")
            }
            return
        }
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
    }
}
