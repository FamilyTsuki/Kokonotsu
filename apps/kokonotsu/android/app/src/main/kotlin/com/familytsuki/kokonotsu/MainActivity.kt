package com.familytsuki.kokonotsu

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File

private const val UPDATE_CHANNEL = "kokonotsu/updates"
private const val INSTALL_METHOD = "installApk"
private const val PATH_ARGUMENT = "path"
private const val INSTALL_ERROR = "install_failed"

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, UPDATE_CHANNEL)
            .setMethodCallHandler(::handleUpdateCall)
    }

    private fun handleUpdateCall(call: MethodCall, result: MethodChannel.Result) {
        if (call.method != INSTALL_METHOD) {
            result.notImplemented()
            return
        }
        val path = call.argument<String>(PATH_ARGUMENT)
        if (path == null) {
            result.error(INSTALL_ERROR, "Missing APK path.", null)
            return
        }
        try {
            ApkInstaller(applicationContext).install(File(path))
            result.success(null)
        } catch (error: Exception) {
            result.error(INSTALL_ERROR, error.message, null)
        }
    }
}
