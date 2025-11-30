
import tensorflow as tf

# --- Constants ---
KERAS_MODEL_PATH = "gesture_model.h5"
TFLITE_MODEL_PATH = "model.tflite"

def convert():
    """
    Loads a trained Keras model and converts it to a TensorFlow Lite model.
    """
    try:
        # 1. Load the trained Keras model
        model = tf.keras.models.load_model(KERAS_MODEL_PATH)
        print("Keras model loaded successfully.")

        # 2. Create a TFLiteConverter object
        converter = tf.lite.TFLiteConverter.from_keras_model(model)
        
        # 3. (Optional) Apply optimizations
        # converter.optimizations = [tf.lite.Optimize.DEFAULT]
        
        # 4. Convert the model
        tflite_model = converter.convert()
        print("Model converted to TensorFlow Lite format.")

        # 5. Save the TFLite model to a file
        with open(TFLITE_MODEL_PATH, 'wb') as f:
            f.write(tflite_model)
        
        print(f"TensorFlow Lite model saved as '{TFLITE_MODEL_PATH}'.")
        print(f"You should now copy '{TFLITE_MODEL_PATH}' and 'labels.txt' to your Flutter project's 'assets' folder.")

    except Exception as e:
        print(f"An error occurred during conversion: {e}")
        print(f"Please make sure '{KERAS_MODEL_PATH}' exists and was trained successfully.")

if __name__ == '__main__':
    convert()
