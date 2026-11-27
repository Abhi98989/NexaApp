package com.dynamatrixsolution.nexaedu

import android.os.Build
import android.telephony.SmsManager
import androidx.annotation.NonNull
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.nexaedu/sms_relay"

    override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "sendSms" -> {
                    val phone = call.argument<String>("phone")
                    val message = call.argument<String>("message")
                    val simSlot = call.argument<Int>("simSlot") ?: -1

                    if (phone.isNullOrBlank() || message.isNullOrBlank()) {
                        result.error("INVALID_ARGS", "Phone and message are required", null)
                        return@setMethodCallHandler
                    }

                    try {
                        val smsManager: SmsManager = when {
                            Build.VERSION.SDK_INT >= Build.VERSION_CODES.S && simSlot >= 0 -> {
                                context.getSystemService(SmsManager::class.java)
                                    .createForSubscriptionId(simSlot)
                            }
                            Build.VERSION.SDK_INT >= Build.VERSION_CODES.S -> {
                                context.getSystemService(SmsManager::class.java)
                            }
                            Build.VERSION.SDK_INT >= Build.VERSION_CODES.LOLLIPOP_MR1 && simSlot >= 0 -> {
                                @Suppress("DEPRECATION")
                                SmsManager.getSmsManagerForSubscriptionId(simSlot)
                            }
                            else -> {
                                @Suppress("DEPRECATION")
                                SmsManager.getDefault()
                            }
                        }

                        val parts = smsManager.divideMessage(message)
                        if (parts.size > 1) {
                            smsManager.sendMultipartTextMessage(phone, null, parts, null, null)
                        } else {
                            smsManager.sendTextMessage(phone, null, message, null, null)
                        }
                        result.success(true)
                    } catch (e: Exception) {
                        result.error("SMS_SEND_FAILED", e.localizedMessage ?: "Failed to send SMS via device SIM", null)
                    }
                }
                else -> result.notImplemented()
            }
        }
    }
}
