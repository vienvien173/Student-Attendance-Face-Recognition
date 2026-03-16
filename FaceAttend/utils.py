import numpy as np
import cv2
import face_recognition


def emb_to_bytes(emb: np.ndarray):
  
    return emb.astype("float32").tobytes()


def bytes_to_emb(b: bytes, dim=128):
 
    return np.frombuffer(b, dtype="float32").reshape((dim,))


def preprocess_face(img):

    if img is None or img.size == 0:
        return None

    if len(img.shape) == 3 and img.shape[2] == 3:
        rgb = cv2.cvtColor(img, cv2.COLOR_BGR2RGB)
    else:
        rgb = img

    face_resized = cv2.resize(rgb, (160, 160))
    return face_resized


def normalize_embedding(emb):
 
    norm = np.linalg.norm(emb)
    if norm == 0:
        return emb
    return emb / norm


def cosine_similarity(a, b):
  
    return float(np.dot(a, b) / (np.linalg.norm(a) * np.linalg.norm(b)))
