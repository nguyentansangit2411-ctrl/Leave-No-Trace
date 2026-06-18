# ADR 0003 — Dùng Manager View của Antigravity Desktop để phân vai kiểm soát chất lượng

**Trạng thái:** Đã chốt
**Ngày:** 2026

## Bối cảnh

Dự án solo founder, không có ai review chéo code do AI agent viết ra. Nếu không có cổng kiểm soát chất lượng, nợ kỹ thuật tích lũy âm thầm và rất khó phát hiện cho đến khi gây lỗi thật.

## Quyết định

Dùng tính năng Manager View của Antigravity Desktop để mô phỏng một bước review độc lập:

- Vai **Implementer**: chỉ tải skill build (`incremental-implementation`, `frontend-ui-engineering`, `api-and-interface-design`).
- Vai **Reviewer**: chỉ tải skill `code-review-and-quality` + persona `code-reviewer`, không có context về lý do implementer chọn cách viết đó — buộc phải đánh giá code dựa trên kết quả thực tế, giống review chéo thật.
- Vai **Security auditor** (chỉ bật khi feature chạm dữ liệu/quyền truy cập): persona `security-auditor` + skill `security-and-hardening`.

`test-driven-development` áp dụng cho mọi logic có tính toán hoặc rẽ nhánh điều kiện (tính rating, filter, kiểm tra quyền sở hữu nội dung), không áp dụng bắt buộc cho UI tĩnh thuần hiển thị.

## Vì sao không chọn checklist tối giản làm mặc định

Một checklist tự kiểm tra (build pass, lint pass) nhẹ hơn nhưng không tạo được "con mắt thứ hai" thật — vẫn là chính agent vừa viết code tự đánh giá lại, dễ bỏ sót lỗi logic dù qua được build/lint. Vì Antigravity Desktop đã có Manager View sẵn, chi phí thiết lập review độc lập gần như bằng 0, nên không có lý do chọn phương án yếu hơn.

## Hệ quả

- Mỗi feature có quy mô vừa/lớn phải đi qua ít nhất 2 vai (Implementer + Reviewer) trước khi coi là xong.
- Nếu thấy quy trình này làm chậm tốc độ ra MVP quá nhiều ở Phase 1, có thể tạm rút gọn cho các trang tĩnh không chạm dữ liệu — nhưng phải ghi rõ ngoại lệ này, không âm thầm bỏ qua.
