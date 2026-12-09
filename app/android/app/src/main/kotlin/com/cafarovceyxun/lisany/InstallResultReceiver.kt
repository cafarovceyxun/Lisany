package com.cafarovceyxun.lisany

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.pm.PackageInstaller
import android.os.Build

/** PackageInstaller sessiyasının nəticəsi ([UpdateBridge.install]). Manifest-də `exported=false`. */
class InstallResultReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val status = intent.getIntExtra(PackageInstaller.EXTRA_STATUS, PackageInstaller.STATUS_FAILURE)
        val message = intent.getStringExtra(PackageInstaller.EXTRA_STATUS_MESSAGE)
        when (status) {
            PackageInstaller.STATUS_PENDING_USER_ACTION -> {
                val confirm: Intent? = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                    intent.getParcelableExtra(Intent.EXTRA_INTENT, Intent::class.java)
                } else {
                    @Suppress("DEPRECATION")
                    intent.getParcelableExtra(Intent.EXTRA_INTENT)
                }
                if (confirm == null) {
                    UpdateBridge.emit("failure", status, "no confirm intent")
                    return
                }
                UpdateBridge.startConfirm(context, confirm)
                UpdateBridge.emit("pendingUserAction", status)
            }
            PackageInstaller.STATUS_SUCCESS -> UpdateBridge.emit("success", status)
            PackageInstaller.STATUS_FAILURE_ABORTED -> UpdateBridge.emit("aborted", status, message)
            else -> UpdateBridge.emit("failure", status, message)
        }
    }
}
