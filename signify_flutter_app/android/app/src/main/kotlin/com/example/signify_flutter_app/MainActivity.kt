
package com.example.signify_flutter_app

import android.graphics.BitmapFactory
import androidx.annotation.NonNull
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayInputStream

class MainActivity : FlutterActivity() {
    private val channel = "com.example.signify/hand_landmarker"
    private lateinit var handLandmarkerHelper: HandLandmarkerHelper

    override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        
        // Initialize the helper
        handLandmarkerHelper = HandLandmarkerHelper(context)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channel).setMethodCallHandler { call, result ->
            if (call.method == "detect") {
                // 1. Get image bytes from arguments
                val imageBytes = call.argument<ByteArray>("image")
                
                if (imageBytes != null) {
                    // 2. Convert bytes to Bitmap
                    val bitmap = BitmapFactory.decodeStream(ByteArrayInputStream(imageBytes))
                    
                    // 3. Run detection
                    val detectionResult = handLandmarkerHelper.detect(bitmap)

                    // 4. Process and format the results
                    if (detectionResult != null && detectionResult.landmarks().isNotEmpty()) {
                        // We have landmarks, let's format them
                        val allHandsData = mutableListOf<List<Map<String, Double>>>()
                        for (handLandmarks in detectionResult.landmarks()) {
                            val singleHandData = mutableListOf<Map<String, Double>>()
                            for (normalizedLandmark in handLandmarks) {
                                val landmarkMap = mapOf(
                                    "x" to normalizedLandmark.x().toDouble(),
                                    "y" to normalizedLandmark.y().toDouble(),
                                    "z" to normalizedLandmark.z().toDouble()
                                )
                                singleHandData.add(landmarkMap)
                            }
                            allHandsData.add(singleHandData)
                        }
                        // 5. Send the list of landmarks back to Flutter
                        result.success(allHandsData)
                    } else {
                        // No landmarks detected or an error occurred
                        result.success(null)
                    }
                } else {
                    result.error("INVALID_ARGUMENT", "Image byte array is null.", null)
                }
            } else {
                result.notImplemented()
            }
        }
    }
}
