import cv2
import numpy as np
from PIL import Image
import os

def process_image(img_path, out_dir):
    os.makedirs(out_dir, exist_ok=True)
    img = cv2.imread(img_path, cv2.IMREAD_UNCHANGED)
    
    # Check if image has alpha channel. If not, treat white as transparent
    if img.shape[2] == 3:
        b, g, r = cv2.split(img)
        alpha = np.where((r > 240) & (g > 240) & (b > 240), 0, 255).astype(np.uint8)
        img = cv2.merge((b, g, r, alpha))
    
    # Binarize alpha channel for contour detection
    alpha = img[:,:,3]
    _, thresh = cv2.threshold(alpha, 10, 255, cv2.THRESH_BINARY)
    
    # Find contours
    contours, _ = cv2.findContours(thresh, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_SIMPLE)
    
    count = 0
    for cnt in contours:
        x, y, w, h = cv2.boundingRect(cnt)
        if w > 20 and h > 20:  # Filter out noise
            # Crop
            cropped = img[y:y+h, x:x+w]
            
            # Save
            out_path = os.path.join(out_dir, f"blob_{count}.png")
            cv2.imwrite(out_path, cropped)
            count += 1
            print(f"Saved {out_path} ({w}x{h})")

process_image('assets/images/mood_blobs.png', 'assets/images/blobs')
