package com.maproxy.maproxy

import android.content.Intent
import android.net.VpnService
import android.os.ParcelFileDescriptor
import android.util.Log
import java.io.IOException

class ProxyVpnService : VpnService() {

    private var vpnInterface: ParcelFileDescriptor? = null
    private val TAG = "ProxyVpnService"

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        val action = intent?.action
        if (action == "START") {
            val includedApps = intent.getStringArrayListExtra("includedApps") ?: ArrayList()
            val excludedApps = intent.getStringArrayListExtra("excludedApps") ?: ArrayList()
            val isWhiteListMode = intent.getBooleanExtra("isWhiteListMode", true)
            
            startVpn(includedApps, excludedApps, isWhiteListMode)
        } else if (action == "STOP") {
            stopVpn()
        }
        return START_NOT_STICKY
    }

    private fun startVpn(includedApps: List<String>, excludedApps: List<String>, isWhiteListMode: Boolean) {
        val builder = Builder()

        // Базовая настройка TUN интерфейса
        builder.setSession("MAProxy")
        builder.addAddress("10.0.0.2", 32)
        builder.addDnsServer("8.8.8.8")
        builder.addRoute("0.0.0.0", 0) // Маршрутизируем весь трафик (затем фильтруем)
        builder.setMtu(1500)

        // Выборочное проксирование по приложениям
        try {
            if (isWhiteListMode) {
                // Если список не пуст, проксируем ТОЛЬКО эти приложения
                if (includedApps.isNotEmpty()) {
                    for (app in includedApps) {
                        Log.d(TAG, "Adding allowed app: $app")
                        builder.addAllowedApplication(app)
                    }
                } else {
                    // Если список пуст, мы не можем добавить 0 allowed apps (весь трафик пройдет мимо)
                    // Добавим хотя бы само приложение
                    builder.addAllowedApplication(packageName)
                }
            } else {
                // Режим Exclude: проксируем все, КРОМЕ выбранных
                // Само приложение MAProxy всегда исключаем, чтобы избежать петель маршрутизации
                builder.addDisallowedApplication(packageName)
                
                for (app in excludedApps) {
                    Log.d(TAG, "Adding disallowed app: $app")
                    builder.addDisallowedApplication(app)
                }
            }
        } catch (e: Exception) {
            Log.e(TAG, "Failed to apply app filtering rules", e)
        }

        try {
            vpnInterface?.close()
            vpnInterface = builder.establish()
            Log.i(TAG, "VPN Interface established")
            
            // В реальном приложении здесь запускается движок (например, sing-box)
            // Он читает данные из vpnInterface!!.fd и отправляет на удаленный прокси сервер
            
        } catch (e: Exception) {
            Log.e(TAG, "Failed to establish VPN interface", e)
        }
    }

    private fun stopVpn() {
        try {
            vpnInterface?.close()
            vpnInterface = null
            Log.i(TAG, "VPN Interface closed")
            
            // Здесь также должен быть остановлен процесс движка (sing-box)
            
            stopSelf()
        } catch (e: IOException) {
            Log.e(TAG, "Error closing VPN interface", e)
        }
    }

    override fun onDestroy() {
        stopVpn()
        super.onDestroy()
    }
}
