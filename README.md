# Easy Level (Cân Bằng)

App iPhone xem mặt bàn, kệ, tranh có phẳng không: cạnh nào của điện thoại sáng cam thì nâng cạnh đó; lệch dưới 0,1° mới là phẳng: cả màn xanh và máy rung.
Tiếng Việt + tiếng Anh theo ngôn ngữ máy. Tự nhận máy đang nằm hay dựng. Không mạng, không tài khoản, không thu thập dữ liệu. Chỉ phát hành TestFlight.

- `ios/Sources/BoTinh.swift`: đổi hướng trọng lực thành câu trả lời (không dính cảm biến, có test).
- `ios/Sources/HieuChuan.swift`: khử độ kênh do cụm camera bằng hai lần đo xoay nửa vòng.
- `.github/workflows/ios.yml`: push = test + ảnh từng tư thế; `phat_hanh=true` = ký + tải lên TestFlight.
