
import 'dart:async';
import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:haptic_feedback/haptic_feedback.dart';
import 'package:signify_flutter_app/api/hand_landmarker_api.dart';
import 'package:signify_flutter_app/services/inference_service.dart';
import 'package:signify_flutter_app/utils/image_converter.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Camera
  CameraController? _cameraController;
  List<CameraDescription>? _cameras;
  bool _isCameraInitialized = false;
  
  // Services
  late InferenceService _inferenceService;
  late FlutterTts _flutterTts;

  // State
  String _predictionText = "Prediction will appear here";
  String _lastSpokenWord = "";
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _inferenceService = InferenceService();
    _flutterTts = FlutterTts();
    _initializeServicesAndCamera();
  }

  Future<void> _initializeServicesAndCamera() async {
    await _inferenceService.initialize();
    await _initializeTts();
    
    _cameras = await availableCameras();
    _setupCameraController(CameraLensDirection.back);
  }

  Future<void> _initializeTts() async {
    await _flutterTts.setLanguage("en-US");
    await _flutterTts.setSpeechRate(0.5);
    await _flutterTts.setVolume(1.0);
    await _flutterTts.setPitch(1.0);
  }

  void _setupCameraController(CameraLensDirection direction) {
    if (_cameras == null || _cameras!.isEmpty) {
      print("No cameras available");
      return;
    }

    final camera = _cameras!.firstWhere(
      (cam) => cam.lensDirection == direction,
      orElse: () => _cameras!.first,
    );

    _cameraController = CameraController(
      camera,
      ResolutionPreset.medium,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.yuv420,
    );

    _cameraController!.initialize().then((_) {
      if (!mounted) return;
      
      setState(() { _isCameraInitialized = true; });
      
      _cameraController!.startImageStream(_processCameraImage);

    }).catchError((Object e) {
      if (e is CameraException) {
        print('Error initializing camera: ${e.code}\n${e.description}');
      }
    });
  }

  Future<void> _processCameraImage(CameraImage image) async {
    if (_isProcessing) return;

    _isProcessing = true;
    
    try {
      final imageBytes = await convertYUV420toImageColor(image);

      if (imageBytes != null) {
        final landmarks = await HandLandmarkerApi.detect(imageBytes);

        if (landmarks != null) {
          final prediction = _inferenceService.runInference(landmarks);
          if (prediction != null && prediction != _lastSpokenWord) {
            if (mounted) {
              setState(() {
                _predictionText = prediction;
                _lastSpokenWord = prediction;
              });
              // Give feedback
              Haptics.vibrate(HapticsType.light);
              _flutterTts.speak(prediction);
            }
          }
        }
      }
    } catch (e) {
      print("Error processing image: $e");
    } finally {
        _isProcessing = false;
    }
  }


  @override
  void dispose() {
    _cameraController?.stopImageStream();
    _cameraController?.dispose();
    _inferenceService.dispose();
    _flutterTts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Signify - Real-Time Translator"),
        actions: [
          IconButton(
            icon: const Icon(Icons.flip_camera_ios),
            onPressed: () {
              if (_cameraController != null) {
                _cameraController?.stopImageStream();
                final newDirection = _cameraController!.description.lensDirection == CameraLensDirection.back
                    ? CameraLensDirection.front
                    : CameraLensDirection.back;
                _setupCameraController(newDirection);
              }
            },
          )
        ],
      ),
      body: _isCameraInitialized
          ? Stack(
              fit: StackFit.expand,
              children: [
                CameraPreview(_cameraController!),
                _buildResultsWidget(),
              ],
            )
          : const Center(child: CircularProgressIndicator()),
    );
  }

  Widget _buildResultsWidget() {
    return Positioned(
      bottom: 20,
      left: 20,
      right: 20,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.6),
          borderRadius: BorderRadius.circular(10.0),
        ),
        child: Text(
          _predictionText,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20.0,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
