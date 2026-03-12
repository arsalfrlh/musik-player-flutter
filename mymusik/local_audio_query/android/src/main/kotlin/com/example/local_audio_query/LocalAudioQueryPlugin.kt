package com.example.local_audio_query

import android.content.ContentResolver
import android.provider.MediaStore
import android.database.Cursor
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result

class LocalAudioQueryPlugin: FlutterPlugin, MethodCallHandler {

  private lateinit var channel : MethodChannel
  private lateinit var contentResolver: ContentResolver

  override fun onAttachedToEngine(flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
    channel = MethodChannel(flutterPluginBinding.binaryMessenger, "local_audio_query")
    channel.setMethodCallHandler(this)
    contentResolver = flutterPluginBinding.applicationContext.contentResolver
  }

  // override fun onMethodCall(call: MethodCall, result: Result) {
  //   if (call.method == "getAllAudio") {
  //     result.success(getAllAudio())
  //   } else {
  //     result.notImplemented()
  //   }
  // }

  // override fun onMethodCall(call: MethodCall, result: Result) {
  //   if (call.method == "getAllAudio") {
  //       result.success(getAllAudio())
  //   } else if (call.method == "getAlbumArt") {
  //       val uriString = call.argument<String>("uri")
  //       if (uriString != null) {
  //           try {
  //               val inputStream = contentResolver.openInputStream(android.net.Uri.parse(uriString))
  //               val bytes = inputStream?.readBytes()
  //               inputStream?.close()
  //               result.success(bytes)
  //           } catch (e: Exception) {
  //               result.error("UNAVAILABLE", "Cannot load album art", null)
  //           }
  //       } else {
  //           result.error("INVALID", "Uri is null", null)
  //       }
  //   } else {
  //       result.notImplemented()
  //   }
  // }

  override fun onMethodCall(call: MethodCall, result: Result) {
    if (call.method == "getAllAudio") {
        result.success(getAllAudioWithAlbumArtBytes())
    } else {
        result.notImplemented()
    }
  }

  private fun getAllAudio(): List<Map<String, Any?>> {
    val audioList = mutableListOf<Map<String, Any?>>()

    val projection = arrayOf(
        MediaStore.Audio.Media._ID,
        MediaStore.Audio.Media.TITLE,
        MediaStore.Audio.Media.ARTIST,
        MediaStore.Audio.Media.ALBUM,
        MediaStore.Audio.Media.ALBUM_ID,
        MediaStore.Audio.Media.DISPLAY_NAME,
        MediaStore.Audio.Media.DURATION,
        MediaStore.Audio.Media.SIZE,
        MediaStore.Audio.Media.DATE_ADDED
    )

    val selection = "${MediaStore.Audio.Media.IS_MUSIC} != 0"

    val cursor: Cursor? = contentResolver.query(
        MediaStore.Audio.Media.EXTERNAL_CONTENT_URI,
        projection,
        selection,
        null,
        "${MediaStore.Audio.Media.DATE_ADDED} DESC"
    )

    cursor?.use {
        val idColumn = it.getColumnIndexOrThrow(MediaStore.Audio.Media._ID)
        val titleColumn = it.getColumnIndexOrThrow(MediaStore.Audio.Media.TITLE)
        val artistColumn = it.getColumnIndexOrThrow(MediaStore.Audio.Media.ARTIST)
        val albumColumn = it.getColumnIndexOrThrow(MediaStore.Audio.Media.ALBUM)
        val albumIdColumn = it.getColumnIndexOrThrow(MediaStore.Audio.Media.ALBUM_ID)
        val displayNameColumn = it.getColumnIndexOrThrow(MediaStore.Audio.Media.DISPLAY_NAME)
        val durationColumn = it.getColumnIndexOrThrow(MediaStore.Audio.Media.DURATION)
        val sizeColumn = it.getColumnIndexOrThrow(MediaStore.Audio.Media.SIZE)
        val dateAddedColumn = it.getColumnIndexOrThrow(MediaStore.Audio.Media.DATE_ADDED)

        while (it.moveToNext()) {
            val id = it.getLong(idColumn)
            val albumId = it.getLong(albumIdColumn)

            val contentUri = android.content.ContentUris.withAppendedId(
                MediaStore.Audio.Media.EXTERNAL_CONTENT_URI,
                id
            )

            val albumArtUri = android.content.ContentUris.withAppendedId(
                android.net.Uri.parse("content://media/external/audio/albumart"),
                albumId
            )

            audioList.add(
                mapOf(
                    "id" to id,
                    "title" to it.getString(titleColumn),
                    "artist" to it.getString(artistColumn),
                    "album" to it.getString(albumColumn),
                    "displayName" to it.getString(displayNameColumn),
                    "duration" to it.getLong(durationColumn),
                    "size" to it.getLong(sizeColumn),
                    "dateAdded" to it.getLong(dateAddedColumn),
                    "uri" to contentUri.toString(),
                    "albumArt" to albumArtUri.toString()
                )
            )
        }
    }

    return audioList
  }

  private fun getAllAudioWithAlbumArtBytes(): List<Map<String, Any?>> {
    val audioList = mutableListOf<Map<String, Any?>>()

    val projection = arrayOf(
        MediaStore.Audio.Media._ID,
        MediaStore.Audio.Media.TITLE,
        MediaStore.Audio.Media.ARTIST,
        MediaStore.Audio.Media.ALBUM,
        MediaStore.Audio.Media.ALBUM_ID,
        MediaStore.Audio.Media.DISPLAY_NAME,
        MediaStore.Audio.Media.DURATION,
        MediaStore.Audio.Media.SIZE,
        MediaStore.Audio.Media.DATE_ADDED
    )

    val selection = "${MediaStore.Audio.Media.IS_MUSIC} != 0"

    val cursor = contentResolver.query(
        MediaStore.Audio.Media.EXTERNAL_CONTENT_URI,
        projection,
        selection,
        null,
        "${MediaStore.Audio.Media.DATE_ADDED} DESC"
    )

    cursor?.use {
        val idCol = it.getColumnIndexOrThrow(MediaStore.Audio.Media._ID)
        val albumIdCol = it.getColumnIndexOrThrow(MediaStore.Audio.Media.ALBUM_ID)

        while (it.moveToNext()) {
            val id = it.getLong(idCol)
            val albumId = it.getLong(albumIdCol)

            val contentUri = android.content.ContentUris.withAppendedId(
                MediaStore.Audio.Media.EXTERNAL_CONTENT_URI, id
            )

            // Ambil album art langsung sebagai bytes
            val albumArtUri = android.content.ContentUris.withAppendedId(
                android.net.Uri.parse("content://media/external/audio/albumart"),
                albumId
            )
            val albumBytes = try {
                contentResolver.openInputStream(albumArtUri)?.use { stream ->
                    stream.readBytes()
                }
            } catch (e: Exception) {
                null
            }

            audioList.add(mapOf(
                "id" to id,
                "title" to it.getString(it.getColumnIndexOrThrow(MediaStore.Audio.Media.TITLE)),
                "artist" to it.getString(it.getColumnIndexOrThrow(MediaStore.Audio.Media.ARTIST)),
                "album" to it.getString(it.getColumnIndexOrThrow(MediaStore.Audio.Media.ALBUM)),
                "displayName" to it.getString(it.getColumnIndexOrThrow(MediaStore.Audio.Media.DISPLAY_NAME)),
                "duration" to it.getLong(it.getColumnIndexOrThrow(MediaStore.Audio.Media.DURATION)),
                "size" to it.getLong(it.getColumnIndexOrThrow(MediaStore.Audio.Media.SIZE)),
                "dateAdded" to it.getLong(it.getColumnIndexOrThrow(MediaStore.Audio.Media.DATE_ADDED)),
                "uri" to contentUri.toString(),
                "albumArtBytes" to albumBytes // <-- bytes langsung
            ))
        }
    }

    return audioList
  }

  override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
    channel.setMethodCallHandler(null)
  }
}