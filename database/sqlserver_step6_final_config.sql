-- =============================================
-- HỆ THỐNG QUẢN LÝ HỌC TẬP (LEARNING MANAGEMENT SYSTEM)
-- SQL SERVER VERSION - BƯỚC 6: CẤU HÌNH HỆ THỐNG VÀ CÁC THÀNH PHẦN CUỐI CÙNG
-- Thiết kế database tối ưu cho demo dưới 30 người
-- Sử dụng tên biến tiếng Việt
-- =============================================

USE [he_thong_hoc_tap];
GO

-- =============================================
-- BƯỚC 6: BẢO MẬT VÀ CẤU HÌNH HỆ THỐNG
-- =============================================

-- Bảng token đặt lại mật khẩu
CREATE TABLE [token_dat_lai_mat_khau] (
    [id_token] INT IDENTITY(1,1) PRIMARY KEY,
    [id_nguoi_dung] INT NOT NULL,
    [token] NVARCHAR(255) NOT NULL UNIQUE,
    [ngay_tao] DATETIME2 DEFAULT GETDATE(),
    [ngay_het_han] DATETIME2 NULL,
    [da_su_dung] BIT DEFAULT 0,
    CONSTRAINT [FK_token_dat_lai_mat_khau] FOREIGN KEY ([id_nguoi_dung]) REFERENCES [nguoi_dung]([id_nguoi_dung]) ON DELETE CASCADE
);
GO

-- Tạo index cho bảng token
CREATE INDEX [idx_token] ON [token_dat_lai_mat_khau]([token]);
CREATE INDEX [idx_het_han_token] ON [token_dat_lai_mat_khau]([ngay_het_han]);
GO

-- Bảng cấu hình hệ thống
CREATE TABLE [cau_hinh_he_thong] (
    [id_cau_hinh] INT IDENTITY(1,1) PRIMARY KEY,
    [ten_cau_hinh] NVARCHAR(100) NOT NULL UNIQUE,
    [gia_tri] NTEXT NOT NULL,
    [mo_ta] NTEXT,
    [loai_du_lieu] NVARCHAR(20) DEFAULT 'string' CHECK ([loai_du_lieu] IN ('string', 'number', 'boolean', 'json')),
    [ngay_cap_nhat] DATETIME2 DEFAULT GETDATE()
);
GO

-- Trigger cập nhật ngày_cap_nhat cho bảng cấu hình
CREATE TRIGGER [tr_cau_hinh_he_thong_update]
ON [cau_hinh_he_thong]
AFTER UPDATE
AS
BEGIN
    UPDATE [cau_hinh_he_thong]
    SET [ngay_cap_nhat] = GETDATE()
    FROM [cau_hinh_he_thong] ch
    INNER JOIN inserted i ON ch.[id_cau_hinh] = i.[id_cau_hinh];
END
GO

-- Insert dữ liệu cấu hình mặc định
INSERT INTO [cau_hinh_he_thong] ([ten_cau_hinh], [gia_tri], [mo_ta], [loai_du_lieu]) VALUES
(N'ten_he_thong', N'Hệ thống Quản lý Học tập', N'Tên hiển thị của hệ thống', 'string'),
(N'email_he_thong', N'admin@hethong.edu.vn', N'Email gửi thông báo tự động', 'string'),
(N'kich_thuoc_file_toi_da', N'31457280', N'Kích thước file upload tối đa (30MB)', 'number'),
(N'thoi_gian_luu_thong_bao', N'180', N'Số ngày lưu thông báo (6 tháng)', 'number'),
(N'ty_le_hoan_thanh_bai_giang', N'80', N'Tỷ lệ % coi như đã hoàn thành bài giảng', 'number');
GO

-- =============================================
-- CÁC VIEW HỮU ÍCH CHO BÁO CÁO VÀ THỐNG KÊ
-- =============================================

-- View: Thống kê tiến độ học tập theo lớp
CREATE VIEW [view_thong_ke_lop_hoc] AS
SELECT 
    lh.[id_lop_hoc],
    lh.[ten_lop_hoc],
    mh.[ten_mon_hoc],
    nd_gv.[ho_ten] AS [ten_giang_vien],
    COUNT(DISTINCT dkl.[id_sinh_vien]) AS [so_sinh_vien],
    COUNT(DISTINCT bg.[id_bai_giang]) AS [tong_bai_giang],
    COUNT(DISTINCT bt.[id_bai_tap]) AS [tong_bai_tap],
    COUNT(DISTINCT bkt.[id_bai_kiem_tra]) AS [tong_bai_kiem_tra],
    lh.[trang_thai] AS [trang_thai_lop]
FROM [lop_hoc] lh
INNER JOIN [mon_hoc] mh ON lh.[id_mon_hoc] = mh.[id_mon_hoc]
INNER JOIN [nguoi_dung] nd_gv ON lh.[id_giang_vien] = nd_gv.[id_nguoi_dung]
LEFT JOIN [dang_ky_lop] dkl ON lh.[id_lop_hoc] = dkl.[id_lop_hoc]
LEFT JOIN [chuong_hoc] ch ON lh.[id_lop_hoc] = ch.[id_lop_hoc]
LEFT JOIN [bai_giang] bg ON ch.[id_chuong] = bg.[id_chuong]
LEFT JOIN [bai_tap] bt ON lh.[id_lop_hoc] = bt.[id_lop_hoc]
LEFT JOIN [bai_kiem_tra] bkt ON lh.[id_lop_hoc] = bkt.[id_lop_hoc]
GROUP BY lh.[id_lop_hoc], lh.[ten_lop_hoc], mh.[ten_mon_hoc], nd_gv.[ho_ten], lh.[trang_thai];
GO

-- View: Tiến độ cá nhân sinh viên
CREATE VIEW [view_tien_do_sinh_vien] AS
SELECT 
    nd.[id_nguoi_dung],
    nd.[ho_ten],
    lh.[id_lop_hoc],
    lh.[ten_lop_hoc],
    COUNT(DISTINCT bg.[id_bai_giang]) AS [tong_bai_giang],
    COUNT(DISTINCT CASE WHEN tdx.[da_hoan_thanh] = 1 THEN bg.[id_bai_giang] END) AS [bai_giang_da_xem],
    CASE 
        WHEN COUNT(DISTINCT bg.[id_bai_giang]) > 0 THEN
            ROUND(COUNT(DISTINCT CASE WHEN tdx.[da_hoan_thanh] = 1 THEN bg.[id_bai_giang] END) * 100.0 / COUNT(DISTINCT bg.[id_bai_giang]), 2)
        ELSE 0
    END AS [ty_le_hoan_thanh_bai_giang],
    COUNT(DISTINCT bt.[id_bai_tap]) AS [tong_bai_tap],
    COUNT(DISTINCT nbt.[id_bai_tap]) AS [bai_tap_da_nop],
    AVG(nbt.[diem]) AS [diem_trung_binh_bai_tap],
    COUNT(DISTINCT bkt.[id_bai_kiem_tra]) AS [tong_bai_kiem_tra],
    COUNT(DISTINCT lslb.[id_bai_kiem_tra]) AS [bai_kiem_tra_da_lam],
    AVG(lslb.[diem_dat_duoc]) AS [diem_trung_binh_kiem_tra]
FROM [nguoi_dung] nd
INNER JOIN [dang_ky_lop] dkl ON nd.[id_nguoi_dung] = dkl.[id_sinh_vien]
INNER JOIN [lop_hoc] lh ON dkl.[id_lop_hoc] = lh.[id_lop_hoc]
LEFT JOIN [chuong_hoc] ch ON lh.[id_lop_hoc] = ch.[id_lop_hoc]
LEFT JOIN [bai_giang] bg ON ch.[id_chuong] = bg.[id_chuong]
LEFT JOIN [tien_do_xem] tdx ON nd.[id_nguoi_dung] = tdx.[id_sinh_vien] AND bg.[id_bai_giang] = tdx.[id_bai_giang]
LEFT JOIN [bai_tap] bt ON lh.[id_lop_hoc] = bt.[id_lop_hoc]
LEFT JOIN [nop_bai_tap] nbt ON bt.[id_bai_tap] = nbt.[id_bai_tap] AND nd.[id_nguoi_dung] = nbt.[id_sinh_vien]
LEFT JOIN [bai_kiem_tra] bkt ON lh.[id_lop_hoc] = bkt.[id_lop_hoc]
LEFT JOIN [lich_su_lam_bai] lslb ON bkt.[id_bai_kiem_tra] = lslb.[id_bai_kiem_tra] AND nd.[id_nguoi_dung] = lslb.[id_sinh_vien] AND lslb.[trang_thai] = 'da_nop'
WHERE nd.[id_vai_tro] = (SELECT [id_vai_tro] FROM [vai_tro] WHERE [ten_vai_tro] = N'sinh_vien')
GROUP BY nd.[id_nguoi_dung], nd.[ho_ten], lh.[id_lop_hoc], lh.[ten_lop_hoc];
GO

-- =============================================
-- STORED PROCEDURES HỮU ÍCH
-- =============================================

-- Procedure: Lấy thống kê tổng quan hệ thống
CREATE PROCEDURE [sp_thong_ke_tong_quan]
AS
BEGIN
    SELECT 
        N'Tổng quan hệ thống' AS [thong_ke],
        (SELECT COUNT(*) FROM [nguoi_dung] WHERE [id_vai_tro] = (SELECT [id_vai_tro] FROM [vai_tro] WHERE [ten_vai_tro] = N'giang_vien')) AS [tong_giang_vien],
        (SELECT COUNT(*) FROM [nguoi_dung] WHERE [id_vai_tro] = (SELECT [id_vai_tro] FROM [vai_tro] WHERE [ten_vai_tro] = N'sinh_vien')) AS [tong_sinh_vien],
        (SELECT COUNT(*) FROM [lop_hoc]) AS [tong_lop_hoc],
        (SELECT COUNT(*) FROM [mon_hoc]) AS [tong_mon_hoc],
        (SELECT COUNT(*) FROM [bai_giang]) AS [tong_bai_giang],
        (SELECT COUNT(*) FROM [bai_tap]) AS [tong_bai_tap],
        (SELECT COUNT(*) FROM [bai_kiem_tra]) AS [tong_bai_kiem_tra];
END
GO

-- Procedure: Xóa thông báo cũ hơn thời gian quy định
CREATE PROCEDURE [sp_xoa_thong_bao_cu]
AS
BEGIN
    DECLARE @so_ngay_luu INT;
    DECLARE @gia_tri_text NVARCHAR(MAX);
    
    -- Lấy số ngày lưu thông báo từ cấu hình
    SELECT @gia_tri_text = CAST([gia_tri] AS NVARCHAR(MAX))
    FROM [cau_hinh_he_thong]
    WHERE [ten_cau_hinh] = N'thoi_gian_luu_thong_bao';
    
    -- Chuyển đổi sang INT
    SET @so_ngay_luu = CAST(@gia_tri_text AS INT);
    
    -- Xóa thông báo cũ
    DELETE FROM [thong_bao]
    WHERE [ngay_het_han] < DATEADD(day, -@so_ngay_luu, GETDATE())
    AND [ngay_het_han] IS NOT NULL;
    
    PRINT N'Đã xóa thông báo cũ thành công';
END
GO

-- Procedure: Cập nhật tiến độ xem bài giảng
CREATE PROCEDURE [sp_cap_nhat_tien_do_xem]
    @id_sinh_vien INT,
    @id_bai_giang INT,
    @thoi_gian_xem INT
AS
BEGIN
    DECLARE @thoi_luong_video INT, @ty_le DECIMAL(5,2);
    
    -- Lấy thời lượng video
    SELECT @thoi_luong_video = [thoi_luong_video]
    FROM [bai_giang]
    WHERE [id_bai_giang] = @id_bai_giang;
    
    -- Tính tỷ lệ hoàn thành
    IF @thoi_luong_video > 0
        SET @ty_le = (@thoi_gian_xem * 100.0) / @thoi_luong_video;
    ELSE
        SET @ty_le = 0;
    
    -- Giới hạn tỷ lệ không vượt quá 100%
    IF @ty_le > 100
        SET @ty_le = 100;
    
    -- Cập nhật hoặc insert tiến độ
    IF EXISTS (SELECT 1 FROM [tien_do_xem] WHERE [id_sinh_vien] = @id_sinh_vien AND [id_bai_giang] = @id_bai_giang)
    BEGIN
        UPDATE [tien_do_xem]
        SET 
            [thoi_gian_xem] = @thoi_gian_xem,
            [ty_le_hoan_thanh] = @ty_le,
            [lan_xem_cuoi] = GETDATE(),
            [so_lan_xem] = [so_lan_xem] + 1
        WHERE [id_sinh_vien] = @id_sinh_vien AND [id_bai_giang] = @id_bai_giang;
    END
    ELSE
    BEGIN
        INSERT INTO [tien_do_xem] ([id_sinh_vien], [id_bai_giang], [thoi_gian_xem], [ty_le_hoan_thanh], [lan_xem_dau], [lan_xem_cuoi], [so_lan_xem])
        VALUES (@id_sinh_vien, @id_bai_giang, @thoi_gian_xem, @ty_le, GETDATE(), GETDATE(), 1);
    END
END
GO

-- =============================================
-- JOB XÓA THÔNG BÁO CŨ (SQL Server Agent Job)
-- =============================================

-- Tạo job xóa thông báo cũ (chạy hàng ngày)
-- Lưu ý: Cần SQL Server Agent được enable
/*
EXEC msdb.dbo.sp_add_job 
    @job_name = N'Xóa thông báo cũ hàng ngày',
    @description = N'Job tự động xóa thông báo cũ hơn thời gian quy định';

EXEC msdb.dbo.sp_add_jobstep
    @job_name = N'Xóa thông báo cũ hàng ngày',
    @step_name = N'Thực hiện xóa',
    @command = N'EXEC [he_thong_hoc_tap].[dbo].[sp_xoa_thong_bao_cu]',
    @database_name = N'he_thong_hoc_tap';

EXEC msdb.dbo.sp_add_schedule
    @schedule_name = N'Hàng ngày lúc 2:00 AM',
    @freq_type = 4,
    @freq_interval = 1,
    @active_start_time = 020000;

EXEC msdb.dbo.sp_attach_schedule
    @job_name = N'Xóa thông báo cũ hàng ngày',
    @schedule_name = N'Hàng ngày lúc 2:00 AM';

EXEC msdb.dbo.sp_add_jobserver
    @job_name = N'Xóa thông báo cũ hàng ngày';
*/

-- =============================================
-- HOÀN TẤT THIẾT KẾ DATABASE
-- =============================================

-- Thông báo hoàn tất
PRINT N'=============================================';
PRINT N'DATABASE ĐÃ ĐƯỢC TẠO THÀNH CÔNG!';
PRINT N'=============================================';
PRINT N'✓ BƯỚC 1: Các bảng cơ bản (vai_tro, nguoi_dung, mon_hoc, lop_hoc, dang_ky_lop)';
PRINT N'✓ BƯỚC 2: Quản lý bài giảng (chuong_hoc, bai_giang, tien_do_xem)';
PRINT N'✓ BƯỚC 3: Quản lý bài tập (bai_tap, nop_bai_tap)';
PRINT N'✓ BƯỚC 4: Quản lý bài kiểm tra (bai_kiem_tra, cau_hoi, dap_an, lich_su_lam_bai, chi_tiet_tra_loi)';
PRINT N'✓ BƯỚC 5: Quản lý thông báo và tài liệu (thong_bao, trang_thai_doc_thong_bao, tai_lieu, nhat_ky_hoat_dong)';
PRINT N'✓ BƯỚC 6: Cấu hình hệ thống (token_dat_lai_mat_khau, cau_hinh_he_thong)';
PRINT N'';
PRINT N'Tổng cộng: 20+ bảng, 10+ trigger, 2 view, 3 stored procedure';
PRINT N'Charset: NVARCHAR hỗ trợ tiếng Việt hoàn hảo';
PRINT N'Engine: SQL Server với đầy đủ ràng buộc và index tối ưu';
PRINT N'';
PRINT N'Có thể bắt đầu phát triển ứng dụng PHP với database này!';

-- Chạy thống kê tổng quan
EXEC [sp_thong_ke_tong_quan];
GO