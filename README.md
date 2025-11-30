
# Signify - Real-Time Sign Language Translator

Signify is a cross-platform mobile application built with Flutter that translates sign language gestures into text and speech in real-time. It uses the device's camera to run a custom-trained machine learning model entirely on-device, ensuring low latency and offline functionality.

## Features

- **Real-Time Gesture Recognition:** Translates sign language using the live camera feed.
- **On-Device Inference:** All processing is done on the device; no internet connection is required after initial setup.
- **Text and Speech Output:** Recognized signs are displayed as text and spoken aloud.
- **Haptic Feedback:** Provides physical confirmation when a new sign is recognized.
- **Cross-Platform:** Built with Flutter for both Android and iOS (Note: native iOS bridge not yet implemented).

## Technology Stack

- **Application Framework:** Flutter (Dart)
- **Hand Tracking:** Google MediaPipe
- **ML Model:** TensorFlow Lite
- **ML Training:** Python, TensorFlow (Keras), Scikit-learn
- **Native Bridge:** Kotlin (Android) with Flutter Platform Channels
- **Text-to-Speech:** `flutter_tts` plugin
- **Haptics:** `haptic_feedback` plugin

## Project Structure

The project is divided into two main parts:

```
/
├── machine_learning/   # Contains all Python code for data processing and model training.
└── signify_flutter_app/ # The Flutter application code.
```

## How to Run the Project

### Part 1: Train the Machine Learning Model (Optional)

The project comes with a pre-trained model concept. However, if you want to retrain it or add new signs, follow these steps.

1.  **Navigate to the ML directory:**
    ```bash
    cd machine_learning
    ```
2.  **Install dependencies:**
    ```bash
    pip install -r requirements.txt
    ```
3.  **Download the MediaPipe model:**
    Download the `hand_landmarker.task` file from [here](https://storage.googleapis.com/mediapipe-models/hand_landmarker/hand_landmarker/float16/1/hand_landmarker.task) and place it in the `machine_learning` directory.

4.  **Add Data:**
    Create subdirectories inside the `machine_learning/data` folder for each gesture (e.g., `A`, `B`, `Hello`). Place corresponding images in each folder.

5.  **Run the Pipeline:**
    Execute the scripts in order:
    ```bash
    # 1. Process images into landmark data
    python src/data_preprocessing.py

    # 2. Train the model on the new dataset
    python src/train.py

    # 3. Convert the trained model to TFLite format
    python src/convert_to_tflite.py
    ```

### Part 2: Run the Flutter Application

1.  **Copy Assets:**
    Copy the `model.tflite` and `labels.txt` files from the `machine_learning` directory to the `signify_flutter_app/assets/` directory.

2.  **Navigate to the app directory:**
    ```bash
    cd signify_flutter_app
    ```

3.  **Install Flutter dependencies:**
    ```bash
    flutter pub get
    ```

4.  **Run the app:**
    Connect a device or start an emulator and run:
    ```bash
    flutter run
    ```

## Next Steps and Improvements

-   **iOS Implementation:** The native bridge for iOS needs to be created in Swift, mirroring the logic in `MainActivity.kt`. This involves setting up a `MethodChannel` in `AppDelegate.swift` and creating a Swift equivalent of `HandLandmarkerHelper`.

-   **Expanded Vocabulary:** The model's accuracy and utility will improve dramatically with more data and more signs.

-   **Dynamic Gesture Recognition:** The current model recognizes static signs. To recognize signs involving movement (e.g., "goodbye"), the model architecture should be updated to use a Recurrent Neural Network (RNN) like an LSTM or GRU, which can process sequences of landmarks over time.

-   **UI/UX Polish:**
    -   Create a settings screen to control TTS speed, volume, and other preferences.
    -   Add an onboarding flow for new users.
    -   Visualize the hand landmarks on the screen for better user feedback.

-   **Performance Optimization:** The image conversion and processing pipeline can be further optimized for speed and battery efficiency.
