# evaluate_threshold.py
import os, face_recognition, numpy as np
from sklearn.metrics import roc_curve, auc
from itertools import combinations

def load_one_embedding(path):
    img = face_recognition.load_image_file(path)
    enc = face_recognition.face_encodings(img)
    return enc[0] if enc else None

dataset = "dataset"
ems = {}  # sửa tên biến
for student in os.listdir(dataset):
    folder = os.path.join(dataset, student)
    if not os.path.isdir(folder): 
        continue
    em = []
    for f in os.listdir(folder):
        e = load_one_embedding(os.path.join(folder, f))
        if e is not None:
            em.append(e)
    if em:
        ems[student] = em

# tạo cặp ảnh
y_true, dists = [], []
for s, items in ems.items():
    for a, b in combinations(items, 2):
        d = np.linalg.norm(a - b)
        dists.append(d)
        y_true.append(1)

students = list(ems.keys())
for i in range(len(students)):
    for j in range(i + 1, len(students)):
        for a in ems[students[i]]:
            for b in ems[students[j]]:
                d = np.linalg.norm(a - b)
                dists.append(d)
                y_true.append(0)

# ROC curve
fpr, tpr, thr = roc_curve(y_true, -np.array(dists))  # -dist => càng giống càng lớn
roc_auc = auc(fpr, tpr)
best_idx = np.argmax(tpr - fpr)
best_thr = thr[best_idx]

print(f"AUC = {roc_auc:.4f}")
print(f"Threshold tối ưu = {-best_thr:.4f}")  # đảo dấu vì đã đảo ở trên
