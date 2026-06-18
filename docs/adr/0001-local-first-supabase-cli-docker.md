# ADR 0001 — Build local qua Supabase CLI + Docker, migration đồng bộ lên production

**Trạng thái:** Đã chốt
**Ngày:** 2026

## Bối cảnh

Dự án build 100% ở local trong giai đoạn MVP, chỉ deploy production sau khi hoàn thiện. Cần một cách chạy Supabase (Postgres + Auth + Storage) ở local mà không phải tạo lại schema bằng tay khi chuyển sang production.

## Quyết định

Dùng **Supabase CLI + Docker** để chạy bản local giống schema production. Mọi thay đổi schema viết thành file migration SQL trong `supabase/migrations/`, không sửa tay qua dashboard hay GUI. Khi sẵn sàng deploy, chạy `supabase db push` để áp migration lên project cloud — không có bước "viết lại từ đầu".

## Vì sao không chọn 2 hướng còn lại

- *Trỏ thẳng vào Supabase cloud free tier ngay từ đầu*: đơn giản hơn nhưng dữ liệu test nằm sẵn trên cloud suốt giai đoạn build, không khớp với mục tiêu "build local hoàn toàn trước khi đưa ra ngoài" mà dự án đã xác định.
- *Build nhanh bằng SQLite/Prisma rồi export sang Postgres sau*: tiết kiệm thời gian ban đầu nhưng tạo nợ kỹ thuật chắc chắn phải trả ở cuối Phase 1 (chuyển schema, viết lại RLS, rủi ro lệch kiểu dữ liệu) — không hợp với một dự án solo, ít thời gian dự phòng.

## Hệ quả

- Cần cài Docker Desktop + Supabase CLI trên máy local trước khi bắt đầu (xem `README.md` ở root kit này).
- Mọi feature chạm schema phải đi qua migration file, không có ngoại lệ.
- Khi cần đổi quyết định này (ví dụ nếu Docker quá nặng cho máy đang dùng), mở ADR mới tham chiếu ADR này, không sửa trực tiếp ADR đã chốt.
