import face_recognition
import os
import pickle

known_encodings = []
known_names = []

for file in os.listdir("portraits"):
    image = face_recognition.load_image_file(f"portraits/{file}")
    enc = face_recognition.face_encodings(image)
    if enc:  # some images might fail
        known_encodings.append(enc[0])
        known_names.append(os.path.splitext(file)[0])

with open("known_faces.pkl", "wb") as f:
    pickle.dump((known_encodings, known_names), f)