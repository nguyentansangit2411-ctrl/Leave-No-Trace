# Leave No Trace — Starter Kit (Antigravity Desktop + Supabase local)

Bộ khung này đóng gói các quyết định kỹ thuật đã chốt trong tài liệu `CampSach_TechnicalReview_AgentSkillsPlan_v1.md`, kèm sẵn skill thật lấy từ `addyosmani/agent-skills` (MIT license) đã chọn lọc cho Phase 1. Copy toàn bộ nội dung trong kit này vào root repo Next.js của bạn (hoặc dùng làm điểm bắt đầu cho repo mới).

## Những gì có trong kit này

```
.
├── AGENTS.md                          # Antigravity Desktop đọc file này đầu mỗi session
├── .antigravity/
│   ├── skills/                        # 12 skill thật, đã chọn cho Phase 1
│   ├── agents/                        # 3 persona: code-reviewer, security-auditor, test-engineer
│   └── references/                    # security-checklist, testing-patterns, accessibility-checklist
├── docs/
│   ├── design-system.md               # template token thiết kế — điền sau khi dựng 3 trang mẫu trong Stitch
│   └── adr/                           # 3 quyết định đã chốt (local-first, Stitch-là-tham-chiếu, Manager View)
├── supabase/
│   ├── migrations/0001_init_schema.sql   # schema đầy đủ 5 bảng + RLS
│   └── seed/seed_locations.example.sql   # template seed địa điểm
└── .env.example
```

## Bước 1 — Cài Antigravity Desktop đọc được skill này

Antigravity Desktop tự phát hiện skill đặt ở `.antigravity/skills/<tên-skill>/SKILL.md` trong root project. Vì kit này đã đặt sẵn đúng cấu trúc, bạn chỉ cần:

1. Mở Antigravity Desktop, chọn workspace là thư mục repo (sau khi đã copy nội dung kit này vào root).
2. Mở một session mới, gõ thử: *"Đọc AGENTS.md và cho tôi biết quy trình bắt buộc cho mỗi feature là gì"* — nếu agent trả lời đúng theo nội dung `AGENTS.md`, nghĩa là đã đọc được.
3. Nếu Antigravity Desktop của bạn hỗ trợ Manager View, tạo 2 vai theo `docs/adr/0003-manager-view-phan-vai.md`: Implementer và Reviewer.

> Lưu ý: menu/giao diện cụ thể có thể khác nhau giữa các bản cập nhật Antigravity Desktop. Nếu không thấy skill được phát hiện tự động, kiểm tra phần Settings/Extensions trong app để xác nhận đường dẫn đang dùng có khớp `.antigravity/skills/` không.

## Bước 2 — Chạy Supabase ở local (0đ, theo ADR 0001)

```bash
# Cài Supabase CLI (một lần)
npm install -g supabase

# Trong root repo
supabase init      # nếu chưa có thư mục supabase/ (kit này đã có sẵn migrations/seed)
supabase start      # cần Docker Desktop đang chạy

# Áp schema đã viết sẵn trong kit
supabase db reset   # chạy lại toàn bộ migrations + seed từ đầu, dùng khi cần làm sạch local DB
```

`supabase start` sẽ in ra `API URL`, `anon key`, `service role key` — copy vào `.env.local` (xem `.env.example`).

## Bước 3 — Seed dữ liệu thật

1. Đăng ký 1 tài khoản cho chính bạn qua app (sau khi có UI auth cơ bản).
2. Vào Supabase Studio local (`http://localhost:54323`) → Table editor → `public.users` → set `is_moderator = true` cho tài khoản đó.
3. Copy `id` của tài khoản đó vào `supabase/seed/seed_locations.example.sql`, đổi tên thành `seed_locations.sql`, điền dần 50 địa điểm thật (mục tiêu Phase 1 theo proposal).
4. Chạy file seed qua `supabase db reset` hoặc psql trực tiếp vào local DB.

## Bước 4 — Bắt đầu build theo vòng lặp skill

Với mỗi feature, làm theo đúng thứ tự trong `AGENTS.md`: Spec → Plan → Build → Test (nếu có logic) → Review → Security check (nếu chạm dữ liệu) → Document (nếu có quyết định kiến trúc mới).

Gợi ý feature đầu tiên nên làm theo đúng "Quick Wins — 30 ngày đầu" trong proposal gốc: Trang Địa Điểm (listing + chi tiết + filter) trước, vì đây là trang dùng `docs/design-system.md` mục 4 làm chuẩn cho mọi trang sau.

## Mở rộng skill ở Phase 2/3

Kit này chỉ chứa 12/23 skill (chọn cho Phase 1). Khi vào Phase 2 (mở cho người dùng thật), copy thêm các skill sau từ cùng repo gốc vào `.antigravity/skills/`: `test-driven-development` (nếu chưa dùng sâu), `browser-testing-with-devtools`, `debugging-and-error-recovery`, `performance-optimization`, `shipping-and-launch`. Phase 3 thêm: `code-simplification`, `ci-cd-and-automation`, `deprecation-and-migration`.

```bash
git clone https://github.com/addyosmani/agent-skills.git
cp -r agent-skills/skills/shipping-and-launch .antigravity/skills/
```
