import cv2
import os
import time
import face_recognition
import unicodedata


def remove_accents(text):
    if not text:
        return ""
    return ''.join(
        c for c in unicodedata.normalize('NFKD', text)
        if not unicodedata.combining(c)
    )


def capture_dataset(user_id, name=None, out_base="dataset", count_target=20, interval=1.0):


    safe_name = remove_accents(name).replace(" ", "") if name else ""
    folder_name = f"{user_id}_{safe_name}" if safe_name else user_id
    out_dir = os.path.join(out_base, folder_name)
    os.makedirs(out_dir, exist_ok=True)

    print(" BẮT ĐẦU THU THẬP DỮ LIỆU KHUÔN MẶT")
    print(f"User ID   : {user_id}")
    print(f"Họ và tên : {name}")
    print(f"Thư mục   : {out_dir}")
    print("Nhấn 'q' để thoát.\n")

    cam = cv2.VideoCapture(0)
    if not cam.isOpened():
        print("Không thể mở camera!")
        return

    count = len(os.listdir(out_dir))
    last_capture = 0

    while True:
        ret, frame = cam.read()
        if not ret:
            print("Không thể đọc khung hình.")
            break

        frame = cv2.flip(frame, 1)
        rgb = cv2.cvtColor(frame, cv2.COLOR_BGR2RGB)

        boxes = face_recognition.face_locations(rgb)

        # Vẽ khung
        for (top, right, bottom, left) in boxes:
            cv2.rectangle(frame, (left, top), (right, bottom), (0, 255, 0), 2)

        # Tự động chụp
        if len(boxes) > 0 and (time.time() - last_capture >= interval):
            top, right, bottom, left = boxes[0]

            # Chống out-of-range
            h, w = rgb.shape[:2]
            top = max(0, top)
            left = max(0, left)
            bottom = min(h, bottom)
            right = min(w, right)

            face = rgb[top:bottom, left:right]

            if face.size == 0:
                last_capture = time.time()
                continue

            face_bgr = cv2.cvtColor(face, cv2.COLOR_RGB2BGR)
            save_path = os.path.join(out_dir, f"{count}.jpg")
            cv2.imwrite(save_path, face_bgr)

            count += 1
            last_capture = time.time()

            print(f"[{count}/{count_target}] → {save_path}")

        cv2.imshow("Capture Dataset", frame)

        key = cv2.waitKey(1) & 0xFF
        if key == ord('q') or count >= count_target:
            break

    cam.release()
    cv2.destroyAllWindows()

    print("\n HOÀN THÀNH THU THẬP DỮ LIỆU ")
    print(f"Đã lưu {count} ảnh vào: {out_dir}")


if __name__ == "__main__":
    uid = input("MSSV: ").strip()
    name = input("Họ tên (optional): ").strip()
    capture_dataset(uid, name)
