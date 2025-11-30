
import 'dart:typed_data';
import 'package:camera/camera.dart';
import 'package:image/image.dart' as img;

// Function to convert YUV420 format image from CameraImage to a Uint8List of JPEG format.
Future<Uint8List?> convertYUV420toImageColor(CameraImage image) async {
  try {
    final int width = image.width;
    final int height = image.height;
    final int uvRowStride = image.planes[1].bytesPerRow;
    final int uvPixelStride = image.planes[1].bytesPerPixel!;

    // Create a new image with the given dimensions
    var newImage = img.Image(width: width, height: height);

    // Fill image with pixels from camera image
    for (int y = 0; y < height; y++) {
      for (int x = 0; x < width; x++) {
        final int uvIndex = uvPixelStride * (x / 2).floor() + uvRowStride * (y / 2).floor();
        final int index = y * width + x;

        final yp = image.planes[0].bytes[index];
        final up = image.planes[1].bytes[uvIndex];
        final vp = image.planes[2].bytes[uvIndex];
        
        // Calculate pixel color
        int r = (yp + vp * 1.402).round().clamp(0, 255);
        int g = (yp - up * 0.344 - vp * 0.714).round().clamp(0, 255);
        int b = (yp + up * 1.772).round().clamp(0, 255);

        // Set pixel color
        newImage.setPixelRgba(x, y, r, g, b, 255);
      }
    }
    
    // Encode the image to JPEG format
    return img.encodeJpg(newImage);

  } catch (e) {
    print("Error during YUV conversion: $e");
    return null;
  }
}
