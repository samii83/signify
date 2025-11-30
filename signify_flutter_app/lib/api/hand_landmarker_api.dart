
import 'package:flutter/services.dart';

class HandLandmarkerApi {
  static const _channel = MethodChannel('com.example.signify/hand_landmarker');

  /// Calls the native method to detect hand landmarks from an image.
  ///
  /// Takes the image bytes and returns a List of landmarks,
  /// where each landmark is a Map containing 'x', 'y', and 'z' coordinates.
  /// Returns null if no landmarks are detected.
  static Future<List<dynamic>?> detect(Uint8List imageBytes) async {
    try {
      final dynamic result = await _channel.invokeMethod('detect', {'image': imageBytes});
      if (result != null) {
        // The result from Kotlin is List<List<Map<String, Double>>>
        // We are interested in the first hand for now.
        final List<dynamic> handData = result;
        if (handData.isNotEmpty) {
          return handData.first; // Return landmarks for the first hand
        }
      }
    } on PlatformException catch (e) {
      print("Failed to detect landmarks: '${e.message}'.");
    }
    return null;
  }
}
