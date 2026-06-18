# AGENTS.md — Leave No Trace (CampSach)

File này dành cho Antigravity Desktop và bất kỳ AI coding agent nào làm việc trong repo này. Đọc file này đầu mỗi session trước khi code.

## Dự án này là gì

Website cộng đồng camping có trách nhiệm tại Việt Nam. Ba mảng chính: kho địa điểm camping (có cấu trúc, do cộng đồng đóng góp), kiến thức camping thực hành, và chiến dịch môi trường "Leave No Trace" (ảnh Before/After). Chi tiết đầy đủ về mục tiêu, KPI, ngân sách nằm ở `docs/CampSach_Proposal_v1.md` (không sửa file đó — đó là tài liệu chiến lược gốc).

Giai đoạn hiện tại: **MVP, build 100% ở local, chưa public**. Chưa tối ưu cho production, chưa cần lo traffic lớn. Ưu tiên: đúng schema, đúng bảo mật dữ liệu từ đầu, UI nhất quán — không phải tốc độ ra feature bằng mọi giá.

## Quyết định kiến trúc đã chốt (không tự đổi nếu chưa hỏi lại)

- Backend/DB: Supabase, chạy **local qua Supabase CLI + Docker** trong giai đoạn build. Schema viết thành migration file trong `supabase/migrations/`, không sửa tay trực tiếp qua dashboard.
- Frontend: Next.js (App Router) + Tailwind, đặt trong `apps/web/`.
- UI gốc lấy cảm hứng từ Google Stitch — **Stitch chỉ là tài liệu tham chiếu thị giác (layout/màu/spacing), KHÔNG paste thẳng HTML xuất ra từ Stitch vào component**. Mọi UI cuối cùng phải là component React chuẩn, dùng token trong `docs/design-system.md`. Lý do nằm ở `docs/adr/0002-stitch-la-tham-chieu.md`.
- Mọi bảng dữ liệu công khai cho người dùng đóng góp (`locations`, `reviews`, `camp_clean_posts`) phải có Row Level Security (RLS) viết cùng lúc với migration tạo bảng — không có bảng nào "thêm RLS sau".
- Nội dung do người dùng tạo (địa điểm mới, đánh giá) mặc định ở trạng thái `pending`, chỉ hiển thị public sau khi có `approved_at`.

## Quy trình bắt buộc cho mọi feature (không bỏ qua bước)

1. **Spec** — dùng skill `spec-driven-development` viết spec ngắn cho feature, lưu vào `docs/specs/<ten-feature>.md`.
2. **Plan** — dùng skill `planning-and-task-breakdown` chia spec thành task nhỏ, có thứ tự phụ thuộc.
3. **Build** — dùng skill `incremental-implementation`, code theo từng lát mỏng, commit nhỏ theo `git-workflow-and-versioning`.
4. **Test** — dùng skill `test-driven-development` cho mọi logic có tính toán hoặc điều kiện rẽ nhánh (tính rating, filter, kiểm tra quyền). UI tĩnh thuần hiển thị có thể bỏ qua bước này.
5. **Review** — dùng skill `code-review-and-quality`, đóng vai persona `code-reviewer` (`.antigravity/agents/code-reviewer.md`) để tự rà code trước khi coi là "xong".
6. **Security check** — bất kỳ feature nào chạm vào bảng dữ liệu mới hoặc quyền truy cập, chạy thêm skill `security-and-hardening` và persona `security-auditor` trước khi merge.
7. **Document** — quyết định kiến trúc quan trọng (đổi công nghệ, đổi cấu trúc bảng, đổi cách xác thực) phải ghi thành ADR mới trong `docs/adr/` theo skill `documentation-and-adrs`. Đừng chỉ sửa code mà không ghi lại lý do.

Không bỏ bước 1–3 dù feature có vẻ nhỏ. Bước 4–6 có thể rút gọn nhưng không bỏ hoàn toàn cho bất cứ thứ gì chạm vào dữ liệu người dùng.

## Cách dùng Manager View (phân vai agent)

Khi build một feature có quy mô vừa/lớn (ví dụ: toàn bộ trang chi tiết địa điểm), thiết lập tối thiểu 2 vai trong Manager View:

- **Implementer** — chỉ tải skill `incremental-implementation`, `frontend-ui-engineering`, `api-and-interface-design`. Nhiệm vụ: viết code theo plan đã có.
- **Reviewer** — chỉ tải skill `code-review-and-quality` + persona `code-reviewer`, không thấy lý do implementer chọn cách viết đó, chỉ đánh giá code đã viết ra. Nếu feature chạm dữ liệu/quyền truy cập, thêm vai **Security auditor** dùng persona `security-auditor`.

Mục đích: mô phỏng một bước review độc lập dù chỉ một người (bạn) vận hành toàn bộ dự án.

## Quy ước đặt tên & cấu trúc

- Route tiếng Việt không dấu, kebab-case: `/dia-diem`, `/dia-diem/[slug]`, `/kien-thuc`, `/leave-no-trace`, `/ho-so`.
- Bảng dữ liệu giữ đúng tên đã thống nhất trong proposal: `locations`, `reviews`, `articles`, `camp_clean_posts`, `users`. Không tự đổi tên bảng nếu chưa cập nhật ADR.
- Component dùng chung đặt ở `apps/web/components/`, không lặp lại layout giống nhau ở nhiều trang — nếu thấy lặp, dừng lại và tạo component chung trước khi tiếp tục.

## Khi không chắc nên làm gì

Chạy skill meta `using-agent-skills` để tự định tuyến đúng skill cho việc đang làm, thay vì tự suy luận hoặc code thẳng không qua skill nào.
