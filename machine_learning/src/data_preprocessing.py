
import os
import cv2
import numpy as np
import mediapipe as mp
from mediapipe.tasks import python
from mediapipe.tasks.python import vision
import pandas as pd

# Constants
DATA_PATH = "data"
OUTPUT_CSV = "dataset.csv"
MODEL_ASSET_PATH = "hand_landmarker.task" # Download from https://storage.googleapis.com/mediapipe-models/hand_landmarker/hand_landmarker/float16/1/hand_landmarker.task

def create_landmarker():
    """Creates and returns a MediaPipe HandLandmarker object."""
    base_options = python.BaseOptions(model_asset_path=MODEL_ASSET_PATH)
    options = vision.HandLandmarkerOptions(base_options=base_options, num_hands=2)
    return vision.HandLandmarker.create_from_options(options)

def process_image(landmarker, image_path):
    """Processes a single image to extract and normalize hand landmarks."""
    try:
        image = mp.Image.create_from_file(image_path)
        detection_result = landmarker.detect(image)
        
        if not detection_result.hand_landmarks:
            return None

        # For simplicity, we'll use the first detected hand
        # In a real scenario, you might handle multiple hands differently
        hand = detection_result.hand_landmarks[0]
        
        # Normalize landmarks
        wrist_x = hand[0].x
        wrist_y = hand[0].y
        
        normalized_landmarks = []
        for landmark in hand:
            normalized_landmarks.append(landmark.x - wrist_x)
            normalized_landmarks.append(landmark.y - wrist_y)
            # We skip the z-coordinate as it's less stable for 2D images
        
        return normalized_landmarks

    except Exception as e:
        print(f"Error processing image {image_path}: {e}")
        return None

def create_dataset():
    """
    Creates the dataset by processing all images in the data directory.
    The data directory should have subdirectories for each class.
    e.g., data/A/, data/B/, etc.
    """
    landmarker = create_landmarker()
    data = []
    labels = []

    if not os.path.exists(DATA_PATH):
        print(f"Error: Data directory '{DATA_PATH}' not found.")
        print("Please create it and place labeled subdirectories with images inside.")
        return

    # Get the list of class names (subdirectories)
    class_names = [d for d in os.listdir(DATA_PATH) if os.path.isdir(os.path.join(DATA_PATH, d))]
    print(f"Found classes: {class_names}")

    for class_name in class_names:
        class_path = os.path.join(DATA_PATH, class_name)
        image_files = [f for f in os.listdir(class_path) if f.lower().endswith(('.png', '.jpg', '.jpeg'))]
        
        print(f"Processing {len(image_files)} images for class '{class_name}'...")

        for image_name in image_files:
            image_path = os.path.join(class_path, image_name)
            landmarks = process_image(landmarker, image_path)
            
            if landmarks:
                data.append(landmarks)
                labels.append(class_name)

    # Convert to a pandas DataFrame and save as CSV
    if data:
        # Each hand has 21 landmarks, with x and y for each.
        num_coords = 21 * 2
        columns = []
        for i in range(21):
            columns.append(f'x{i}')
            columns.append(f'y{i}')

        df = pd.DataFrame(data, columns=columns)
        df['label'] = labels
        df.to_csv(OUTPUT_CSV, index=False)
        print(f"Dataset successfully created at {OUTPUT_CSV}")
    else:
        print("No data was processed. The dataset could not be created.")

if __name__ == "__main__":
    print("Starting data preprocessing...")
    print(f"Please ensure you have downloaded '{MODEL_ASSET_PATH}' and placed it in the 'machine_learning' directory.")
    create_dataset()
