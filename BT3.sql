-- =========================================================
-- ANTI-FRAUD SQL SCRIPT
-- Phát hiện tài khoản đặt phòng đáng ngờ
-- =========================================================
--
-- Điều kiện nghiệp vụ:
-- 1. Tổng số booking >= 10
-- 2. Số booking bị hủy (CANCELLED) > 5
--
-- Ý tưởng xử lý:
-- - GROUP BY user_id để gom tất cả booking của từng user
-- - COUNT(*) để đếm tổng booking
-- - CASE WHEN để kiểm tra booking nào bị hủy
-- - SUM() cộng các giá trị 1/0 để đếm riêng booking CANCELLED
-- - HAVING dùng để lọc dữ liệu sau khi aggregate
--
-- =========================================================

SELECT 
    user_id,

    -- COUNT(*) đếm toàn bộ số booking của mỗi user
    COUNT(*) AS total_bookings,

    -- CASE WHEN:
    -- Nếu status = 'CANCELLED' -> trả về 1
    -- Ngược lại -> trả về 0
    --
    -- SUM() sẽ cộng tất cả:
    -- Ví dụ:
    -- 1 + 1 + 0 + 0 + 1 = 3 booking bị hủy
    --
    SUM(
        CASE
            WHEN status = 'CANCELLED' THEN 1
            ELSE 0
        END
    ) AS cancelled_bookings

FROM Bookings

-- Gom tất cả booking theo từng user
GROUP BY user_id

-- HAVING dùng để lọc dữ liệu sau GROUP BY
HAVING 

    -- Điều kiện 1:
    -- User phải có ít nhất 10 booking
    COUNT(*) >= 10

    AND

    -- Điều kiện 2:
    -- User phải có hơn 5 booking bị hủy
    SUM(
        CASE
            WHEN status = 'CANCELLED' THEN 1
            ELSE 0
        END
    ) > 5;

-- =========================================================
-- Ví dụ kết quả:
--
-- user_id | total_bookings | cancelled_bookings
-- ------------------------------------------------
-- U01     | 15             | 8
-- U07     | 20             | 9
--
-- Đây là các tài khoản đáng ngờ cần kiểm tra.
-- =========================================================