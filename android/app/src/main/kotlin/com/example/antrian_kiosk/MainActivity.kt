package com.example.antrian_kiosk

import android.app.admin.DevicePolicyManager
import android.content.Context
import android.content.Intent
import android.os.Bundle
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity: FlutterActivity() {
    private val CHANNEL = "com.example.antrian_kiosk/kiosk"
    private lateinit var methodChannel: MethodChannel

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        methodChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
        methodChannel.setMethodCallHandler { call, result ->
            when (call.method) {
                "enableKioskMode" -> {
                    val success = enableKioskMode()
                    result.success(success)
                }
                "disableKioskMode" -> {
                    val success = disableKioskMode()
                    result.success(success)
                }
                "isKioskModeEnabled" -> {
                    val isEnabled = isKioskModeEnabled()
                    result.success(isEnabled)
                }
                else -> {
                    result.notImplemented()
                }
            }
        }
    }

    private fun enableKioskMode(): Boolean {
        return try {
            // Start lock task
            customStartLockTask()

            // Set preferred launcher
            setPreferredLauncher()

            // Disable status bar
            disableStatusBar()

            true
        } catch (e: Exception) {
            e.printStackTrace()
            false
        }
    }

    private fun disableKioskMode(): Boolean {
        return try {
            // Stop lock task
            customStopLockTask()

            // Restore default launcher
            restoreDefaultLauncher()

            true
        } catch (e: Exception) {
            e.printStackTrace()
            false
        }
    }

    private fun isKioskModeEnabled(): Boolean {
        return try {
            val devicePolicyManager = getSystemService(Context.DEVICE_POLICY_SERVICE) as DevicePolicyManager
            devicePolicyManager.isDeviceOwnerApp(packageName)
        } catch (e: Exception) {
            false
        }
    }

    private fun customStartLockTask() {
        if (android.os.Build.VERSION.SDK_INT >= android.os.Build.VERSION_CODES.LOLLIPOP) {
            this.startLockTask()
        }
    }

    private fun customStopLockTask() {
        if (android.os.Build.VERSION.SDK_INT >= android.os.Build.VERSION_CODES.LOLLIPOP) {
            this.stopLockTask()
        }
    }

    private fun setPreferredLauncher() {
        val devicePolicyManager = getSystemService(Context.DEVICE_POLICY_SERVICE) as DevicePolicyManager
        val componentName = this.componentName
        // Note: setProfileOwner or setDeviceOwner is required to use setPackagesSuspended
        // This is just a placeholder - actual implementation requires device admin privileges
    }

    private fun restoreDefaultLauncher() {
        val devicePolicyManager = getSystemService(Context.DEVICE_POLICY_SERVICE) as DevicePolicyManager
        // Note: Actual implementation requires device admin privileges
    }

    private fun disableStatusBar() {
        // This requires system-level permissions
        try {
            val intent = Intent(Settings.ACTION_ACCESSIBILITY_SETTINGS)
            startActivity(intent)
        } catch (e: Exception) {
            e.printStackTrace()
        }
    }
}