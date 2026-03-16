import os
import face_recognition
from db import get_session, User, Embedding
from utils import emb_to_bytes, preprocess_face, normalize_embedding


def encode_all(dataset_dir="dataset"):
    """
    Mã hoá khuôn mặt từ thư mục dataset và lưu vào bảng embeddings.
    Chỉ lưu embedding, không tạo mới user.
    User bắt buộc phải tồn tại trong database (đã tạo khi đăng nhập Google).
    """

    session = get_session()
    tong_so_luu = 0

    for folder in os.listdir(dataset_dir):
        folder_path = os.path.join(dataset_dir, folder)
        if not os.path.isdir(folder_path):
            continue

        # Lấy user_id từ tên thư mục
        parts = folder.split("_", 1)
        user_id = parts[0]

        # Kiểm tra user có tồn tại trong DB không
        user = session.query(User).filter_by(user_id=user_id).first()
        if not user:
            print(f"Bỏ qua thư mục '{folder}' vì user_id '{user_id}' không tồn tại trong database.")
            continue

        print(f"Đang mã hoá cho user_id={user_id}, họ tên={user.name}, vai trò={user.role}")

        # Lấy danh sách ảnh trong thư mục
        img_files = [
            f for f in os.listdir(folder_path)
            if f.lower().endswith((".jpg", ".png"))
        ]

        da_luu = 0

        for img_file in img_files:
            img_path = os.path.join(folder_path, img_file)

            try:
                image = face_recognition.load_image_file(img_path)
                processed = preprocess_face(image)

                if processed is None:
                    print(f"Không tìm thấy khuôn mặt trong ảnh: {img_file}")
                    continue

                enc = face_recognition.face_encodings(processed)
                if not enc:
                    print(f"Không thể tạo mã khuôn mặt từ ảnh: {img_file}")
                    continue

                emb = normalize_embedding(enc[0])

                if len(emb) != 128:
                    print(f"Kích thước vector sai ({len(emb)}). Bỏ qua: {img_file}")
                    continue

                # Lưu vào DB
                emb_obj = Embedding(
                    user_id=user_id,
                    emb=emb_to_bytes(emb),
                    dim=128
                )

                session.add(emb_obj)
                da_luu += 1
                tong_so_luu += 1

            except Exception as err:
                print(f"Lỗi xử lý ảnh {img_file}: {err}")

        session.commit()
        print(f"Hoàn tất: đã lưu {da_luu} embedding cho user {user_id}\n")

    print(f"Tổng số embedding đã lưu: {tong_so_luu}")


if __name__ == "__main__":
    encode_all()
