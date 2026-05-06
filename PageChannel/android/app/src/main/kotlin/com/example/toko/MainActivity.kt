// package com.example.toko

// import com.ryanheise.audioservice.AudioServiceActivity

// class MainActivity: AudioServiceActivity()

package com.example.toko

import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.EventChannel.EventSink
import io.flutter.plugin.common.EventChannel.StreamHandler

class MainActivity: FlutterActivity() {

    private val METHOD_CHANNEL = "page/channel"
    private val EVENT_CHANNEL = "page/event"

    private var eventSink: EventSink? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        // MethodChannel (Flutter -> Kotlin)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, METHOD_CHANNEL) //kotlin subscribe ke flutter| akan menerima data dari flutter pada invoke channel(invokeMethod)
            .setMethodCallHandler { call, result ->

                if (call.method == "requestData") { //nama event yg akan terima data dari flutter

                    val type = call.argument<String>("type")

                    val data = when(type) {
                        "page1" -> mapOf( //data model page_data.dart
                            "title" to "Halaman",
                            "desc" to "Ini dari Kotlin Page",
                            "page_number" to 1
                        )
                        "page2" -> mapOf(
                            "title" to "Halaman",
                            "desc" to "Ini dari Kotlin Page",
                            "page_number" to 2
                        )
                        else -> mapOf(
                            "title" to "Unknown",
                            "desc" to "Tidak diketahui",
                            "page_number" to 0
                        )
                    }

                    // Kirim ke Flutter via EventChannel
                    eventSink?.success( //kirim data event ke flutter yg akan diterima oleh listener flutter yg sudah subscribe channel event(_eventChannel.receiveBroadcastStream())
                        mapOf(
                            "action" to "changePage",
                            "data" to data
                        )
                    )

                    result.success(null)
                }
            }

        // EventChannel (Kotlin -> Flutter)
        EventChannel(flutterEngine.dartExecutor.binaryMessenger, EVENT_CHANNEL)
            .setStreamHandler(object : StreamHandler {
                override fun onListen(arguments: Any?, events: EventSink?) {
                    eventSink = events
                }

                override fun onCancel(arguments: Any?) {
                    eventSink = null
                }
            })
    }
}