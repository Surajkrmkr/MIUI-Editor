package com.example.miui_icon_generator

import android.webkit.CookieManager
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterFragmentActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Theme Stats login: the WebView's cookie store, including HttpOnly session
        // cookies that page JavaScript (and webview_flutter) cannot read.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "theme_stats/cookies")
            .setMethodCallHandler { call, result ->
                val cm = CookieManager.getInstance()
                when (call.method) {
                    "get" -> result.success(cm.getCookie(call.argument<String>("url")))
                    "clear" -> cm.removeAllCookies { result.success(it) }
                    "flush" -> {
                        cm.flush()
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }
}
