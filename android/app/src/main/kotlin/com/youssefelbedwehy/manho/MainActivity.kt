package com.youssefelbedwehy.manho

import android.content.ContentValues
import android.os.Build
import android.provider.BlockedNumberContract
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.youssefelbedwehy.manho/blocker"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            CHANNEL
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "blockNumber" -> {
                    val number = call.argument<String>("number") ?: ""
                    if (number.isNotEmpty()) {
                        blockNumber(number)
                        result.success(true)
                    } else {
                        result.error("INVALID", "Number is empty", null)
                    }
                }
                "unblockNumber" -> {
                    val number = call.argument<String>("number") ?: ""
                    if (number.isNotEmpty()) {
                        unblockNumber(number)
                        result.success(true)
                    } else {
                        result.error("INVALID", "Number is empty", null)
                    }
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun blockNumber(number: String) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.N) return
        try {
            if (!BlockedNumberContract.canCurrentUserBlockNumbers(this)) return
            val values = ContentValues().apply {
                put(BlockedNumberContract.BlockedNumbers.COLUMN_ORIGINAL_NUMBER, number)
            }
            contentResolver.insert(
                BlockedNumberContract.BlockedNumbers.CONTENT_URI,
                values
            )
        } catch (_: Exception) {
        }
    }

    private fun unblockNumber(number: String) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.N) return
        try {
            contentResolver.delete(
                BlockedNumberContract.BlockedNumbers.CONTENT_URI,
                "${BlockedNumberContract.BlockedNumbers.COLUMN_ORIGINAL_NUMBER} = ?",
                arrayOf(number)
            )
        } catch (_: Exception) {
        }
    }
}
