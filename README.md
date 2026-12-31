# Easy Level (Cân Bằng)

App iPhone xem mặt bàn, kệ, tranh có phẳng không: cạnh nào của điện thoại sáng cam thì nâng cạnh đó; lệch dưới 0,1° mới là phẳng: cả màn xanh và máy rung.
12 tiếng (`ios/Sources/Chu.swift`), theo ngôn ngữ máy hoặc chọn bằng nút quả địa cầu. Tự nhận máy đang nằm hay dựng. Không mạng, không tài khoản, không thu thập dữ liệu. Miễn phí trên App Store.

- `ios/Sources/BoTinh.swift`: đổi hướng trọng lực thành câu trả lời (không dính cảm biến, có test).
- `ios/Sources/HieuChuan.swift`: khử độ kênh do cụm camera bằng hai lần đo xoay nửa vòng.
- `.github/workflows/ios.yml`: push = test + ảnh từng tư thế; `phat_hanh=true` = ký + tải lên TestFlight.
- `store/`: chữ giới thiệu, trang quyền riêng tư + hỗ trợ, `nop_ios.py hoso|anh|nop` (nộp App Store).
