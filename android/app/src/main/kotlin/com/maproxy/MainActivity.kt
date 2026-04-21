package com.maproxy

import android.app.Activity
import android.content.Intent
import android.net.VpnService
import androidx.annotation.NonNull
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity: FlutterActivity() {
    private val CHANNEL = "com.maproxy/vpn"
    private val VPN_REQUEST_CODE = 24

    private var pendingMethodResult: MethodChannel.Result? = null
    private var pendingConfig: Map<String, Any>? = null

    override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "startVpn" -> {
                    val config = call.arguments as Map<String, Any>?
                    if (config != null) {
                        startVpnService(config, result)
                    } else {
                        result.error("NO_CONFIG", "Configuration is required", null)
                    }
                }
                "stopVpn" -> {
                    val intent = Intent(this, ProxyVpnService::class.java)
                    intent.action = "STOP"
                    startService(intent)
                    result.success(true)
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun startVpnService(config: Map<String, Any>, result: MethodChannel.Result) {
        val intent = VpnService.prepare(this)
        if (intent != null) {
            // Нужны права на создание VPN интерфейса
            pendingMethodResult = result
            pendingConfig = config
            startActivityForResult(intent, VPN_REQUEST_CODE)
        } else {
            // Права уже есть, запускаем сразу
            launchVpnService(config)
            result.success(true)
        }
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode == VPN_REQUEST_CODE) {
            if (resultCode == Activity.RESULT_OK) {
                pendingConfig?.let { launchVpnService(it) }
                pendingMethodResult?.success(true)
            } else {
                pendingMethodResult?.error("DENIED", "VPN permission denied", null)
            }
            pendingMethodResult = null
            pendingConfig = null
        }
    }

    private fun launchVpnService(config: Map<String, Any>) {
        val intent = Intent(this, ProxyVpnService::class.java)
        intent.action = "START"
        
        // Передаем настройки
        val includedApps = config["includedApps"] as? List<String> ?: emptyList()
        val excludedApps = config["excludedApps"] as? List<String> ?: emptyList()
        val isWhiteListMode = config["isWhiteListMode"] as? Boolean ?: true
        
        intent.putStringArrayListExtra("includedApps", ArrayList(includedApps))
        intent.putStringArrayListExtra("excludedApps", ArrayList(excludedApps))
        intent.putExtra("isWhiteListMode", isWhiteListMode)
        
        startService(intent)
    }
}
