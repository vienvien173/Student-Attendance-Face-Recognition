import cv2
import numpy as np
import face_recognition
import time
import random
from db import get_session, Embedding, User
from utils import bytes_to_emb, normalize_embedding, cosine_similarity
from PIL import ImageFont, ImageDraw, Image


def load_known_embeddings():

    session = get_session()
    rows = session.query(Embedding).all()

    known_embs = []
    known_ids = []

    for r in rows:
        emb = bytes_to_emb(r.emb, dim=r.dim)
        known_embs.append(emb)
        known_ids.append(r.user_id)

    if len(known_embs) == 0:
        return np.array([]), []

    return np.vstack(known_embs), known_ids


def draw_text_vi(frame, text, pos, color=(0, 0, 0), size=28):

    img_pil = Image.fromarray(cv2.cvtColor(frame, cv2.COLOR_BGR2RGB))
    draw = ImageDraw.Draw(img_pil)

    try:
        font = ImageFont.truetype("arial.ttf", size)
    except:
        font = ImageFont.load_default()

    draw.text(pos, text, font=font, fill=color)
    return cv2.cvtColor(np.array(img_pil), cv2.COLOR_RGB2BGR)


def recognize_face(threshold=0.45):

    known_embs, known_ids = load_known_embeddings()
    if known_embs.size == 0:
        return {
            "status": "failed",
            "message": "Không có dữ liệu khuôn mặt trong hệ thống",
            "timestamp": time.strftime('%Y-%m-%d %H:%M:%S'),
            "class_id": None
        }

    session = get_session()

    cam = cv2.VideoCapture(0)
    print("Đang nhận diện khuôn mặt...")

    frame_width = int(cam.get(cv2.CAP_PROP_FRAME_WIDTH))
    frame_height = int(cam.get(cv2.CAP_PROP_FRAME_HEIGHT))

    # Khung nhận diện
    box_w, box_h = 280, 320
    box_x1 = frame_width // 2 - box_w // 2
    box_y1 = frame_height // 2 - box_h // 2
    box_x2 = box_x1 + box_w
    box_y2 = box_y1 + box_h

    # Hành động chống giả mạo
    actions = ["Đưa mặt lại gần khung", "Quay đầu sang trái", "Quay đầu sang phải", "Nhìn thẳng vào khung"]
    random.shuffle(actions)
    required_actions = actions[:3]

    current_index = 0
    current_action = required_actions[current_index]
    progress = 0

    face_center_x_prev = None

    # ------------------------------ LOOP CAMERA --------------------------------
    while True:
        ret, frame = cam.read()
        if not ret:
            break

        frame = cv2.flip(frame, 1)  # Lật gương
        rgb = cv2.cvtColor(frame, cv2.COLOR_BGR2RGB)

        boxes = face_recognition.face_locations(rgb)
        encodings = face_recognition.face_encodings(rgb, boxes)

        # Vẽ khung
        cv2.rectangle(frame, (box_x1, box_y1), (box_x2, box_y2), (180, 180, 180), 3)

        # Thanh tiến trình chạy quanh khung
        progress_ratio = progress / len(required_actions)
        progress_ratio = np.clip(progress_ratio, 0, 1)

        perimeter = 2 * (box_w + box_h)
        progress_length = int(perimeter * progress_ratio)

        edges = [
            ((box_x1, box_y1), (box_x2, box_y1)),
            ((box_x2, box_y1), (box_x2, box_y2)),
            ((box_x2, box_y2), (box_x1, box_y2)),
            ((box_x1, box_y2), (box_x1, box_y1))
        ]

        remaining = progress_length
        for p1, p2 in edges:
            side_len = int(np.hypot(p2[0] - p1[0], p2[1] - p1[1]))
            if remaining <= 0:
                break
            if remaining < side_len:
                x = int(p1[0] + (p2[0] - p1[0]) * remaining / side_len)
                y = int(p1[1] + (p2[1] - p1[1]) * remaining / side_len)
                cv2.line(frame, p1, (x, y), (0, 255, 0), 3)
                break
            else:
                cv2.line(frame, p1, p2, (0, 255, 0), 3)
                remaining -= side_len

        # ------------------------------ XỬ LÝ FACE ------------------------------
        if len(encodings) > 0:
            top, right, bottom, left = boxes[0]

            face_center_x = (left + right) / 2
            face_w = right - left

            face_center_x_prev = face_center_x_prev or face_center_x

            # Khuôn mặt trong khung
            if left > box_x1 and right < box_x2 and top > box_y1 and bottom < box_y2:

                # -------- Kiểm tra từng hành động --------
                if current_action == "Đưa mặt lại gần khung":
                    if abs(face_w - box_w) < 100:
                        progress += 1

                elif current_action == "Quay đầu sang trái":
                    if face_center_x_prev - face_center_x > 15:
                        progress += 1

                elif current_action == "Quay đầu sang phải":
                    if face_center_x - face_center_x_prev > 15:
                        progress += 1

                elif current_action == "Nhìn thẳng vào khung":
                    if abs(face_w - box_w) < 100 and abs(face_center_x - frame_width // 2) < 30:
                        progress += 1

                face_center_x_prev = face_center_x

                # Chuyển sang hành động tiếp theo
                if progress > current_index:
                    current_index += 1
                    if current_index < len(required_actions):
                        current_action = required_actions[current_index]
                    else:
                        # -------------------- NHẬN DIỆN --------------------
                        encoding = normalize_embedding(encodings[0])
                        sims = [cosine_similarity(encoding, emb) for emb in known_embs]
                        idx = np.argmax(sims)

                        if sims[idx] > threshold:
                            uid = known_ids[idx]
                            user = session.query(User).filter_by(user_id=uid).first()

                            timestamp = time.strftime('%Y-%m-%d %H:%M:%S')
                            cam.release()
                            cv2.destroyAllWindows()

                            return {
                                "status": "success",
                                "user_id": user.user_id,
                                "name": user.name,
                                "confidence": float(sims[idx]),
                                "timestamp": timestamp,
                                "class_id": None
                            }

            else:
                face_center_x_prev = None

        # In hướng dẫn hành động
        frame = draw_text_vi(frame, f"Hãy thực hiện: {current_action}", (40, 40), (0, 0, 0), 32)
        cv2.imshow("Attendance Recognition", frame)

        if cv2.waitKey(1) & 0xFF == ord('q'):
            break

    cam.release()
    cv2.destroyAllWindows()

    return {
        "status": "failed",
        "message": "Không khớp người dùng",
        "timestamp": time.strftime('%Y-%m-%d %H:%M:%S'),
        "class_id": None
    }


if __name__ == "__main__":
    print(recognize_face())
