# Design System — Leave No Trace

Nguồn: layout/màu/spacing tham chiếu từ Google Stitch. File này là "bản dịch" những gì Stitch tạo ra thành token dùng được trong code, để mọi trang (component) dùng chung — tránh tình trạng mỗi trang một kiểu vì copy HTML rời rạc từ Stitch.

**Cách dùng:** Mỗi khi tạo mockup mới trong Stitch, không paste HTML thẳng vào component. Thay vào đó: (1) nhìn vào mockup, điền/cập nhật token ở dưới nếu có gì mới, (2) giao cho Antigravity (skill `frontend-ui-engineering`) dựng component React dùng các token này, không dùng giá trị màu/spacing viết tay rải rác trong code.

## 1. Màu sắc

| Token | Giá trị (điền từ Stitch) | Dùng cho |
|---|---|---|
| `--color-primary` | _(ví dụ: #2F5233 — xanh rừng)_ | Nút chính, link active, header |
| `--color-secondary` | _(ví dụ: #C97B3D — cam đất)_ | Badge, accent, CTA phụ |
| `--color-bg` | | Nền chính |
| `--color-bg-muted` | | Nền card, section phụ |
| `--color-text` | | Chữ chính |
| `--color-text-muted` | | Chữ phụ, caption |
| `--color-success` | | Trạng thái "đã xác thực", "Before/After hoàn thành" |
| `--color-warning` | | Trạng thái "pending", "chưa cập nhật" |
| `--color-danger` | | Báo lỗi, cảnh báo môi trường |

## 2. Typography

| Token | Giá trị | Dùng cho |
|---|---|---|
| `--font-heading` | | Tiêu đề trang, tên địa điểm |
| `--font-body` | | Nội dung bài viết, mô tả |
| `--text-xs` … `--text-3xl` | (theo scale Tailwind mặc định, chỉ ghi đè nếu Stitch khác) | |

## 3. Spacing & Layout

| Token | Giá trị | Ghi chú |
|---|---|---|
| `--radius-card` | | Bo góc card địa điểm/bài viết |
| `--gap-section` | | Khoảng cách giữa các section trong 1 trang |
| `--container-max-width` | | Độ rộng tối đa content (giữ đồng nhất giữa trang địa điểm và trang kiến thức) |

## 4. Pattern trang tham chiếu (3 trang gốc — các trang khác suy ra từ đây)

Theo quyết định ở `docs/adr/0002-stitch-la-tham-chieu.md`: chỉ dùng Stitch để dựng kỹ 3 trang sau làm chuẩn, các trang còn lại Antigravity tự suy ra theo pattern đã thiết lập.

1. **Trang chủ / Listing địa điểm** — định hình: card layout, filter bar, grid responsive.
2. **Trang chi tiết địa điểm** — định hình: hero ảnh, block thông tin (difficulty, terrain, amenities), block đánh giá, block báo cáo môi trường.
3. **Trang cá nhân** — định hình: layout sidebar/tab, hiển thị wishlist + lịch sử đóng góp.

Khi cần trang mới (ví dụ trang Kiến Thức, trang Leave No Trace feed), ưu tiên tái dùng component đã có từ 3 trang gốc trước khi tạo component mới.

## 5. Component đã chuẩn hoá (cập nhật dần khi build)

| Component | File | Trang dùng |
|---|---|---|
| `<LocationCard />` | _(điền path khi tạo)_ | Listing, Wishlist |
| `<RatingStars />` | | Chi tiết địa điểm, Reviews |
| `<BeforeAfterUpload />` | | Leave No Trace |
| `<EnvStatusBadge />` | | Listing, Chi tiết địa điểm |

> Quy ước: mỗi khi Antigravity dựng một component mới có khả năng dùng lại ở trang khác, thêm ngay vào bảng này — đừng để ai phải đoán component nào đã tồn tại.
