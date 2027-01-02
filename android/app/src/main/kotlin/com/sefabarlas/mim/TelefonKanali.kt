package com.sefabarlas.mim

import android.app.AppOpsManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.PowerManager
import android.os.Process
import android.provider.Settings
import com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/** Bildirim paketinin vermediği işler; Dart tarafı `telefon_kanali.dart`. */
class TelefonKanali(
    private val context: Context,
    private val bitti: (Boolean) -> Unit = {},
) : MethodChannel.MethodCallHandler {
    private val xiaomi =
        Build.MANUFACTURER.lowercase() in setOf("xiaomi", "redmi", "poco")

    fun bagla(motor: FlutterEngine) {
        MethodChannel(motor.dartExecutor.binaryMessenger, "mim/telefon").setMethodCallHandler(this)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "durum" -> result.success(
                mapOf(
                    "surum" to Build.VERSION.SDK_INT,
                    "xiaomi" to xiaomi,
                    "pil" to pilSerbest(),
                    "otomatik" to if (xiaomi) otomatikBaslatma() else null,
                ),
            )
            "pilAc" -> {
                pilAc()
                result.success(null)
            }
            "otomatikAc" -> {
                ac(
                    Intent().setComponent(
                        ComponentName(
                            "com.miui.securitycenter",
                            "com.miui.permcenter.autostart.AutoStartManagementActivity",
                        ),
                    ),
                    uygulamaBilgisi(),
                )
                result.success(null)
            }
            "tazele" -> {
                alarmlariYenile(context)
                result.success(null)
            }
            "bitti" -> {
                result.success(null)
                bitti(call.arguments as? Boolean ?: true)
            }
            else -> result.notImplemented()
        }
    }

    private fun pilSerbest(): Boolean =
        context.getSystemService(PowerManager::class.java)
            .isIgnoringBatteryOptimizations(context.packageName)

    private fun pilAc() {
        val paket = Uri.parse("package:${context.packageName}")
        // Xiaomi'nin kendi "Kısıtlama yok" sayfası; ötekilerde Android'in sorusu.
        val xiaomiSayfasi = Intent("miui.intent.action.HIDDEN_APPS_CONFIG_ACTIVITY")
            .putExtra("package_name", context.packageName)
            .putExtra("package_label", context.applicationInfo.loadLabel(context.packageManager))
        val soru = Intent(Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS, paket)
        val liste = Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS)
        when {
            xiaomi -> ac(xiaomiSayfasi, uygulamaBilgisi())
            // İzin verilmişse Android soruyu bir daha göstermez.
            pilSerbest() -> ac(uygulamaBilgisi())
            else -> ac(soru, liste, uygulamaBilgisi())
        }
    }

    private fun uygulamaBilgisi() =
        Intent(
            Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
            Uri.parse("package:${context.packageName}"),
        )

    /** Açılabilen ilk sayfayı açar. */
    private fun ac(vararg sayfalar: Intent) {
        for (sayfa in sayfalar) {
            try {
                context.startActivity(sayfa.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
                return
            } catch (_: Exception) {
                // Bu telefonda yok veya uygulamalara kapalı; sıradaki denenir.
            }
        }
    }

    /**
     * Xiaomi'nin belgesiz 10008 numaralı izni. Okunamazsa `null`; o zaman ayara
     * gidilmiş olması yeter sayılır.
     */
    private fun otomatikBaslatma(): Boolean? = try {
        val izin = AppOpsManager::class.java
            .getMethod(
                "checkOpNoThrow",
                Int::class.javaPrimitiveType,
                Int::class.javaPrimitiveType,
                String::class.java,
            )
            .invoke(
                context.getSystemService(AppOpsManager::class.java),
                10008,
                Process.myUid(),
                context.packageName,
            )
        izin == AppOpsManager.MODE_ALLOWED
    } catch (_: Throwable) {
        null
    }

    companion object {
        /** Paketin kendi listesindeki bütün bildirimleri AlarmManager'a yeniden verir. */
        fun alarmlariYenile(context: Context) =
            ScheduledNotificationBootReceiver()
                .onReceive(context, Intent(Intent.ACTION_MY_PACKAGE_REPLACED))
    }
}
