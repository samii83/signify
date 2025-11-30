
import tensorflow as tf
from tensorflow.keras.models import Sequential
from tensorflow.keras.layers import Dense, Dropout

def create_model(num_classes, input_shape):
    """
    Creates and compiles a Keras Sequential model for gesture classification.

    Args:
        num_classes (int): The number of unique gestures to classify.
        input_shape (int): The number of input features (e.g., 42 for 21 landmarks * 2 coords).

    Returns:
        A compiled Keras model.
    """
    model = Sequential([
        # Input layer
        Dense(128, activation='relu', input_shape=(input_shape,)),
        Dropout(0.3),
        
        # Hidden layers
        Dense(64, activation='relu'),
        Dropout(0.3),

        Dense(32, activation='relu'),
        
        # Output layer
        Dense(num_classes, activation='softmax')
    ])

    # Compile the model
    model.compile(
        optimizer='adam',
        loss='categorical_crossentropy',
        metrics=['accuracy']
    )
    
    model.summary()
    
    return model

if __name__ == '__main__':
    # Example of how to create the model
    # This is for demonstration; the actual training script will use this function.
    NUM_CLASSES = 26  # Example: For A-Z alphabet
    INPUT_SHAPE = 42  # 21 landmarks * 2 coordinates (x, y)
    
    print("Creating a demo model...")
    demo_model = create_model(NUM_CLASSES, INPUT_SHAPE)
    print("Model created successfully.")
    
