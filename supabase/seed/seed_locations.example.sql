-- seed_locations.example.sql
-- Template seed dữ liệu. Copy thành seed_locations.sql (đã bị .gitignore) và điền dữ liệu thật.
--
-- LƯU Ý: created_by/approved_by phải là id có thật trong auth.users. Cách lấy nhanh ở local:
--   1. Chạy app, đăng ký 1 tài khoản cho chính bạn (founder).
--   2. Trong Supabase Studio local (http://localhost:54323), vào Table editor > public.users,
--      sửa is_moderator = true cho tài khoản đó.
--   3. Copy id của tài khoản đó, dán vào FOUNDER_ID dưới đây trước khi chạy seed.

-- begin;

-- ví dụ: thay '00000000-0000-0000-0000-000000000000' bằng id thật của bạn
-- \set founder_id '00000000-0000-0000-0000-000000000000'

insert into public.locations
  (name, slug, region, terrain_type, difficulty, amenities, description, env_status, status, created_by, approved_by, approved_at)
values
  (
    'Hồ Trị An – Khu vực bãi cỏ ven hồ',
    'ho-tri-an-bai-co-ven-ho',
    'Đồng Nai',
    'ven hồ, đồng cỏ',
    2,
    array['bãi đỗ xe', 'có sóng điện thoại', 'gần nguồn nước'],
    'Bãi camping ven hồ Trị An, phù hợp người mới, dễ tiếp cận bằng ô tô. Cần lưu ý mùa khô nước hồ rút sâu.',
    'good',
    'approved',
    '00000000-0000-0000-0000-000000000000', -- thay bằng founder_id thật
    '00000000-0000-0000-0000-000000000000',
    now()
  ),
  (
    'Tà Năng – Phan Dũng (điểm dừng chân giữa tuyến)',
    'ta-nang-phan-dung-diem-dung-chan',
    'Lâm Đồng / Bình Thuận',
    'đồi cỏ, trekking dài ngày',
    4,
    array['không có sóng điện thoại', 'cần porter hoặc dẫn đường địa phương'],
    'Điểm dừng chân quen thuộc trên tuyến trekking Tà Năng – Phan Dũng, view đồi cỏ nổi tiếng nhưng cần thể lực tốt.',
    'needs_attention',
    'approved',
    '00000000-0000-0000-0000-000000000000',
    '00000000-0000-0000-0000-000000000000',
    now()
  );

-- commit;

-- Mục tiêu Phase 1 (theo proposal mục 3.1): 50 địa điểm có thông tin đầy đủ trước soft launch.
-- Đừng seed địa điểm "rỗng" chỉ có tên — mỗi dòng phải đủ terrain/difficulty/description thật.
