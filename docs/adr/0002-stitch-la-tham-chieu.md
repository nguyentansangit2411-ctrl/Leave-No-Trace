# ADR 0002 — Stitch là tài liệu tham chiếu thị giác, không phải nguồn code trực tiếp

**Trạng thái:** Đã chốt
**Ngày:** 2026

## Bối cảnh

Stitch (Google Labs) xuất code chính ở dạng HTML/CSS/Tailwind. Tính năng xuất thẳng sang component React/Next.js sạch chưa được xác nhận ổn định ở mọi phiên bản. Dự án dùng Next.js, nếu copy HTML từ Stitch trực tiếp cho từng trang một cách rời rạc sẽ tạo ra giao diện không chia sẻ component, khó đồng bộ branding khi có 500+ địa điểm cùng layout.

## Quyết định

Stitch chỉ dùng để **dựng kỹ 3 trang tham chiếu** (Trang chủ/Listing, Chi tiết địa điểm, Trang cá nhân — xem `docs/design-system.md` mục 4) làm chuẩn ngôn ngữ thiết kế. Từ 3 trang này, trích token màu/spacing/typography vào `docs/design-system.md`. Antigravity dùng skill `frontend-ui-engineering` dựng lại thành component React chuẩn dùng token đó — không paste HTML xuất ra từ Stitch thẳng vào codebase. Các trang còn lại suy ra từ pattern/component đã có, không quay lại Stitch cho từng màn hình nhỏ.

## Vì sao không chọn hướng "tự động hoá qua MCP server"

Một số bản Stitch có MCP server kết nối trực tiếp Antigravity, có thể giảm bước thủ công. Không chọn hướng này làm mặc định vì tính năng còn mới, hành vi có thể thay đổi giữa các bản cập nhật, và dự án ưu tiên một pipeline ổn định, dễ kiểm soát hơn là pipeline nhanh nhưng phụ thuộc tính năng chưa kiểm chứng kỹ. Có thể thử lại hướng này ở Phase 2 nếu tính năng đã ổn định, và nếu thử, ghi ADR mới tham chiếu ADR này.

## Hệ quả

- Mỗi component có khả năng dùng lại phải được thêm vào bảng "Component đã chuẩn hoá" trong `docs/design-system.md`.
- Trước khi tạo trang mới, kiểm tra design-system.md trước, không mở Stitch ngay.
