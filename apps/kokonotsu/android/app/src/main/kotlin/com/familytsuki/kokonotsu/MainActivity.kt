package com.familytsuki.kokonotsu

import android.content.ActivityNotFoundException
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File

private const val UPDATE_CHANNEL = "kokonotsu/updates"
private const val INSTALL_METHOD = "installApk"
private const val PATH_ARGUMENT = "path"
private const val INSTALL_ERROR = "install_failed"
private const val LINK_CHANNEL = "kokonotsu/links"
private const val OPEN_METHOD = "openUrl"
private const val URL_ARGUMENT = "url"
private const val OPEN_ERROR = "open_failed"

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, UPDATE_CHANNEL)
            .setMethodCallHandler(::handleUpdateCall)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, LINK_CHANNEL)
            .setMethodCallHandler(::handleLinkCall)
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

    private fun handleLinkCall(call: MethodCall, result: MethodChannel.Result) {
        if (call.method != OPEN_METHOD) {
            result.notImplemented()
            return
        }
        val url = call.argument<String>(URL_ARGUMENT)
        if (url == null) {
            result.error(OPEN_ERROR, "Missing link address.", null)
            return
        }
        try {
            LinkOpener(applicationContext).open(url)
            result.success(null)
        } catch (error: ActivityNotFoundException) {
            result.error(OPEN_ERROR, error.message, null)
        }
    }
}
