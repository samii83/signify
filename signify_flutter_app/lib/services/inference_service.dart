
import 'package:flutter/services.dart';
import 'package:tflite_flutter/tflite_flutter.dart';

class InferenceService {
  late Interpreter _interpreter;
  late List<String> _labels;

  Future<void> initialize() async {
    try {
      // Load the model
      _interpreter = await Interpreter.fromAsset("model.tflite");
      print("TFLite model loaded successfully.");

      // Load the labels
      final labelsData = await rootBundle.loadString("assets/labels.txt");
      _labels = labelsData.split('\n').where((label) => label.isNotEmpty).toList();
      print("Labels loaded successfully.");

    } catch (e) {
      print("Failed to initialize inference service: $e");
    }
  }

  String? runInference(List<dynamic> landmarks) {
    // 1. Preprocess the landmarks
    if (landmarks.isEmpty) return null;

    // The model expects a flat list of 42 values (21 landmarks * 2 coords)
    // The landmarks from native are a List<Map<String, double>>
    final wrist = landmarks[0]; // Landmark 0 is the wrist
    final wristX = wrist['x'];
    final wristY = wrist['y'];

    var inputData = <double>[];
    for (var landmark in landmarks) {
      inputData.add(landmark['x'] - wristX);
      inputData.add(landmark['y'] - wristY);
    }

    // The model expects an input of shape [1, 42]
    final input = [inputData];

    // 2. Prepare output tensor
    // The output shape depends on the number of classes
    final output = List.filled(1 * _labels.length, 0.0).reshape([1, _labels.length]);
    
    // 3. Run inference
    try {
      _interpreter.run(input, output);
      
      // 4. Post-process the output
      final predictionResult = output[0] as List<double>;
      
      // Find the index of the highest probability
      var maxProb = 0.0;
      var maxIndex = -1;
      for (int i = 0; i < predictionResult.length; i++) {
        if (predictionResult[i] > maxProb) {
          maxProb = predictionResult[i];
          maxIndex = i;
        }
      }

      if (maxIndex != -1 && maxProb > 0.7) { // Confidence threshold
        return _labels[maxIndex];
      }

    } catch (e) {
      print("Error running inference: $e");
    }
    
    return null;
  }

  void dispose() {
    _interpreter.close();
  }
}
