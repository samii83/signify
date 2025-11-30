
import pandas as pd
from sklearn.model_selection import train_test_split
from sklearn.preprocessing import LabelEncoder
from tensorflow.keras.utils import to_categorical
from model import create_model

# --- Constants ---
DATASET_PATH = "dataset.csv"
SAVED_MODEL_NAME = "gesture_model.h5"

def train():
    """
    Loads data, preprocesses it, and trains the neural network.
    Saves the trained model to disk.
    """
    # 1. Load Data
    try:
        df = pd.read_csv(DATASET_PATH)
    except FileNotFoundError:
        print(f"Error: Dataset file not found at '{DATASET_PATH}'.")
        print("Please run 'src/data_preprocessing.py' first to generate the dataset.")
        return

    print("Dataset loaded successfully.")
    
    # 2. Preprocess Data
    # Separate features (X) and labels (y)
    X = df.drop('label', axis=1).values
    y_labels = df['label'].values

    # Encode labels (convert strings to numbers)
    label_encoder = LabelEncoder()
    y_encoded = label_encoder.fit_transform(y_labels)
    
    # Convert to categorical (one-hot encoding)
    num_classes = len(label_encoder.classes_)
    y_categorical = to_categorical(y_encoded, num_classes=num_classes)
    
    # Get the input shape for the model
    input_shape = X.shape[1]

    # Split data into training and validation sets
    X_train, X_val, y_train, y_val = train_test_split(
        X, y_categorical, test_size=0.2, random_state=42, stratify=y_categorical
    )
    
    print(f"Data preprocessed: {num_classes} classes found.")
    print(f"Class names: {label_encoder.classes_}")

    # 3. Create and Train the Model
    model = create_model(num_classes, input_shape)
    
    print("Starting model training...")
    history = model.fit(
        X_train,
        y_train,
        epochs=50,  # You can adjust the number of epochs
        batch_size=32,
        validation_data=(X_val, y_val),
        callbacks=[
            # Optional: Add callbacks like EarlyStopping to prevent overfitting
            # tf.keras.callbacks.EarlyStopping(monitor='val_loss', patience=5, restore_best_weights=True)
        ]
    )
    
    print("Training complete.")

    # 4. Save the Model
    model.save(SAVED_MODEL_NAME)
    print(f"Model saved as '{SAVED_MODEL_NAME}'.")

    # Save the label encoder classes for use during inference
    with open("labels.txt", "w") as f:
        for label in label_encoder.classes_:
            f.write(label + "\n")
    print("Labels saved to 'labels.txt'.")


if __name__ == '__main__':
    train()
