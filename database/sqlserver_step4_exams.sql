-- =============================================
-- HỆ THỐNG QUẢN LÝ HỌC TẬP (LEARNING MANAGEMENT SYSTEM)
-- SQL SERVER VERSION - BƯỚC 4: QUẢN LÝ BÀI KIỂM TRA
-- Thiết kế database tối ưu cho demo dưới 30 người
-- Sử dụng tên biến tiếng Việt
-- =============================================

USE [he_thong_hoc_tap];
GO

-- =============================================
-- BƯỚC 4: QUẢN LÝ BÀI KIỂM TRA
-- =============================================

-- Bảng bài kiểm tra
CREATE TABLE [bai_kiem_tra] (
    [id_bai_kiem_tra] INT IDENTITY(1,1) PRIMARY KEY,
    [id_lop_hoc] INT NOT NULL,
    [tieu_de] NVARCHAR(300) NOT NULL,
    [mo_ta] NTEXT,
    [huong_dan] NTEXT,
    [thoi_gian_lam_bai] INT NOT NULL, -- Thời gian làm bài (phút)
    [so_lan_lam_toi_da] INT DEFAULT 1,
    [diem_toi_da] DECIMAL(4,2) DEFAULT 10.00,
    [trong_so] DECIMAL(3,2) DEFAULT 1.00, -- Trọng số trong tổng điểm môn
    [thoi_gian_bat_dau] DATETIME2 NULL,
    [thoi_gian_ket_thuc] DATETIME2 NULL,
    [tron_cau_hoi] BIT DEFAULT 1, -- Trộn thứ tự câu hỏi
    [tron_dap_an] BIT DEFAULT 1, -- Trộn thứ tự đáp án
    [khoa_tab] BIT DEFAULT 1, -- Chống gian lận bằng cách khóa tab
    [canh_bao_thoat_tab] BIT DEFAULT 1,
    [hien_thi_diem_ngay] BIT DEFAULT 1,
    [hien_thi_dap_an] BIT DEFAULT 0,
    [thoi_gian_hien_thi_dap_an] DATETIME2 NULL,
    [mat_khau_bai_thi] NVARCHAR(50) NULL, -- Mật khẩu để vào thi (nếu có)
    [trang_thai] NVARCHAR(20) DEFAULT 'nhap' CHECK ([trang_thai] IN ('nhap', 'da_mo', 'da_dong', 'huy')),
    [ngay_tao] DATETIME2 DEFAULT GETDATE(),
    [ngay_cap_nhat] DATETIME2 DEFAULT GETDATE(),
    CONSTRAINT [FK_bai_kiem_tra_lop_hoc] FOREIGN KEY ([id_lop_hoc]) REFERENCES [lop_hoc]([id_lop_hoc]) ON DELETE CASCADE
);
GO

-- Tạo index và trigger cho bảng bài kiểm tra
CREATE INDEX [idx_lop_thoi_gian] ON [bai_kiem_tra]([id_lop_hoc], [thoi_gian_bat_dau]);
CREATE INDEX [idx_trang_thai_bkt] ON [bai_kiem_tra]([trang_thai]);
GO

CREATE TRIGGER [tr_bai_kiem_tra_update]
ON [bai_kiem_tra]
AFTER UPDATE
AS
BEGIN
    UPDATE [bai_kiem_tra]
    SET [ngay_cap_nhat] = GETDATE()
    FROM [bai_kiem_tra] bkt
    INNER JOIN inserted i ON bkt.[id_bai_kiem_tra] = i.[id_bai_kiem_tra];
END
GO

-- Bảng câu hỏi
CREATE TABLE [cau_hoi] (
    [id_cau_hoi] INT IDENTITY(1,1) PRIMARY KEY,
    [id_bai_kiem_tra] INT NOT NULL,
    [loai_cau_hoi] NVARCHAR(20) NOT NULL CHECK ([loai_cau_hoi] IN ('trac_nghiem', 'tu_luan', 'dien_khuyet', 'ghep_doi', 'keo_tha')),
    [noi_dung_cau_hoi] NTEXT NOT NULL,
    [hinh_anh] NVARCHAR(500) NULL, -- Đường dẫn hình ảnh đính kèm
    [diem_cau_hoi] DECIMAL(4,2) DEFAULT 1.00,
    [thu_tu_hien_thi] INT DEFAULT 1,
    [bat_buoc] BIT DEFAULT 1,
    [giai_thich] NTEXT, -- Giải thích đáp án
    [trang_thai] NVARCHAR(20) DEFAULT 'hoat_dong' CHECK ([trang_thai] IN ('hoat_dong', 'an')),
    [ngay_tao] DATETIME2 DEFAULT GETDATE(),
    [ngay_cap_nhat] DATETIME2 DEFAULT GETDATE(),
    CONSTRAINT [FK_cau_hoi_bai_kiem_tra] FOREIGN KEY ([id_bai_kiem_tra]) REFERENCES [bai_kiem_tra]([id_bai_kiem_tra]) ON DELETE CASCADE
);
GO

-- Tạo index và trigger cho bảng câu hỏi
CREATE INDEX [idx_bai_kiem_tra_thu_tu] ON [cau_hoi]([id_bai_kiem_tra], [thu_tu_hien_thi]);
CREATE INDEX [idx_loai_cau_hoi] ON [cau_hoi]([loai_cau_hoi]);
GO

CREATE TRIGGER [tr_cau_hoi_update]
ON [cau_hoi]
AFTER UPDATE
AS
BEGIN
    UPDATE [cau_hoi]
    SET [ngay_cap_nhat] = GETDATE()
    FROM [cau_hoi] ch
    INNER JOIN inserted i ON ch.[id_cau_hoi] = i.[id_cau_hoi];
END
GO

-- Bảng đáp án (cho trắc nghiệm, ghép đôi, etc.)
CREATE TABLE [dap_an] (
    [id_dap_an] INT IDENTITY(1,1) PRIMARY KEY,
    [id_cau_hoi] INT NOT NULL,
    [noi_dung_dap_an] NTEXT NOT NULL,
    [hinh_anh] NVARCHAR(500) NULL,
    [la_dap_an_dung] BIT DEFAULT 0,
    [thu_tu_hien_thi] INT DEFAULT 1,
    [diem_dap_an] DECIMAL(4,2) DEFAULT 0.00, -- Điểm của đáp án này (cho câu nhiều đáp án)
    [ngay_tao] DATETIME2 DEFAULT GETDATE(),
    CONSTRAINT [FK_dap_an_cau_hoi] FOREIGN KEY ([id_cau_hoi]) REFERENCES [cau_hoi]([id_cau_hoi]) ON DELETE CASCADE
);
GO

-- Tạo index cho bảng đáp án
CREATE INDEX [idx_cau_hoi_da] ON [dap_an]([id_cau_hoi]);
CREATE INDEX [idx_dap_an_dung] ON [dap_an]([la_dap_an_dung]);
GO

-- Bảng lịch sử làm bài
CREATE TABLE [lich_su_lam_bai] (
    [id_lich_su] INT IDENTITY(1,1) PRIMARY KEY,
    [id_bai_kiem_tra] INT NOT NULL,
    [id_sinh_vien] INT NOT NULL,
    [lan_lam_thu] INT NOT NULL DEFAULT 1,
    [thoi_gian_bat_dau] DATETIME2 DEFAULT GETDATE(),
    [thoi_gian_ket_thuc] DATETIME2 NULL,
    [thoi_gian_lam_bai] INT NULL, -- Thời gian thực tế làm bài (giây)
    [diem_dat_duoc] DECIMAL(4,2) NULL,
    [tong_cau_hoi] INT NOT NULL,
    [so_cau_dung] INT DEFAULT 0,
    [so_cau_sai] INT DEFAULT 0,
    [so_cau_chua_lam] INT DEFAULT 0,
    [trang_thai] NVARCHAR(20) DEFAULT 'dang_lam' CHECK ([trang_thai] IN ('dang_lam', 'da_nop', 'qua_han', 'bi_huy')),
    [so_lan_thoat_tab] INT DEFAULT 0, -- Số lần thoát tab (chống gian lận)
    [dia_chi_ip] NVARCHAR(45), -- IP address khi làm bài
    [thong_tin_trinh_duyet] NTEXT, -- User agent string
    [ngay_cham] DATETIME2 NULL,
    CONSTRAINT [FK_lich_su_lam_bai_bai_kiem_tra] FOREIGN KEY ([id_bai_kiem_tra]) REFERENCES [bai_kiem_tra]([id_bai_kiem_tra]) ON DELETE CASCADE,
    CONSTRAINT [FK_lich_su_lam_bai_sinh_vien] FOREIGN KEY ([id_sinh_vien]) REFERENCES [nguoi_dung]([id_nguoi_dung]) ON DELETE NO ACTION
);
GO

-- Tạo index cho bảng lịch sử làm bài
CREATE INDEX [idx_bai_kiem_tra_sinh_vien] ON [lich_su_lam_bai]([id_bai_kiem_tra], [id_sinh_vien]);
CREATE INDEX [idx_trang_thai_lslb] ON [lich_su_lam_bai]([trang_thai]);
GO

-- Bảng chi tiết câu trả lời
CREATE TABLE [chi_tiet_tra_loi] (
    [id_tra_loi] INT IDENTITY(1,1) PRIMARY KEY,
    [id_lich_su] INT NOT NULL,
    [id_cau_hoi] INT NOT NULL,
    [id_dap_an] INT NULL, -- Dành cho trắc nghiệm, ghép đôi
    [noi_dung_tra_loi] NTEXT NULL, -- Dành cho tự luận, điền khuyết
    [diem_dat_duoc] DECIMAL(4,2) DEFAULT 0.00,
    [la_dap_an_dung] BIT DEFAULT 0,
    [thoi_gian_tra_loi] DATETIME2 DEFAULT GETDATE(),
    [nhan_xet_giang_vien] NTEXT, -- Nhận xét cho câu tự luận
    CONSTRAINT [FK_chi_tiet_tra_loi_lich_su] FOREIGN KEY ([id_lich_su]) REFERENCES [lich_su_lam_bai]([id_lich_su]) ON DELETE CASCADE,
    CONSTRAINT [FK_chi_tiet_tra_loi_cau_hoi] FOREIGN KEY ([id_cau_hoi]) REFERENCES [cau_hoi]([id_cau_hoi]) ON DELETE NO ACTION,
    CONSTRAINT [FK_chi_tiet_tra_loi_dap_an] FOREIGN KEY ([id_dap_an]) REFERENCES [dap_an]([id_dap_an]) ON DELETE NO ACTION,
    CONSTRAINT [unique_lich_su_cau_hoi] UNIQUE ([id_lich_su], [id_cau_hoi])
);
GO

-- Tạo index cho bảng chi tiết trả lời
CREATE INDEX [idx_dap_an_dung_ctl] ON [chi_tiet_tra_loi]([la_dap_an_dung]);
GO

-- Trigger: Tự động tính điểm và số câu đúng/sai khi hoàn thành bài kiểm tra
IF EXISTS (SELECT * FROM sys.triggers WHERE name = 'tr_tinh_diem_kiem_tra')
    DROP TRIGGER [tr_tinh_diem_kiem_tra];
GO

CREATE TRIGGER [tr_tinh_diem_kiem_tra]
ON [lich_su_lam_bai]
AFTER UPDATE
AS
BEGIN
    IF EXISTS (SELECT 1 FROM inserted i INNER JOIN deleted d ON i.[id_lich_su] = d.[id_lich_su] 
               WHERE i.[trang_thai] = 'da_nop' AND d.[trang_thai] != 'da_nop')
    BEGIN
        DECLARE @id_lich_su INT, @tong_diem DECIMAL(4,2), @so_dung INT, @so_sai INT, @tong_cau INT;
        
        DECLARE cur CURSOR FOR 
        SELECT i.[id_lich_su] FROM inserted i INNER JOIN deleted d ON i.[id_lich_su] = d.[id_lich_su] 
        WHERE i.[trang_thai] = 'da_nop' AND d.[trang_thai] != 'da_nop';
        
        OPEN cur;
        FETCH NEXT FROM cur INTO @id_lich_su;
        
        WHILE @@FETCH_STATUS = 0
        BEGIN
            -- Tính tổng số câu hỏi
            SELECT @tong_cau = COUNT(*)
            FROM [cau_hoi] ch
            INNER JOIN [lich_su_lam_bai] lslb ON ch.[id_bai_kiem_tra] = lslb.[id_bai_kiem_tra]
            WHERE lslb.[id_lich_su] = @id_lich_su;
            
            -- Tính điểm và số câu đúng/sai
            SELECT 
                @tong_diem = ISNULL(SUM(ctl.[diem_dat_duoc]), 0),
                @so_dung = COUNT(CASE WHEN ctl.[la_dap_an_dung] = 1 THEN 1 END),
                @so_sai = COUNT(CASE WHEN ctl.[la_dap_an_dung] = 0 THEN 1 END)
            FROM [chi_tiet_tra_loi] ctl
            WHERE ctl.[id_lich_su] = @id_lich_su;
            
            -- Cập nhật kết quả
            UPDATE [lich_su_lam_bai]
            SET 
                [diem_dat_duoc] = @tong_diem,
                [so_cau_dung] = @so_dung,
                [so_cau_sai] = @so_sai,
                [so_cau_chua_lam] = @tong_cau - @so_dung - @so_sai,
                [tong_cau_hoi] = @tong_cau,
                [thoi_gian_ket_thuc] = GETDATE(),
                [thoi_gian_lam_bai] = DATEDIFF(SECOND, [thoi_gian_bat_dau], GETDATE())
            WHERE [id_lich_su] = @id_lich_su;
            
            FETCH NEXT FROM cur INTO @id_lich_su;
        END
        
        CLOSE cur;
        DEALLOCATE cur;
    END
END
GO

-- Thông báo hoàn tất bước 4
PRINT 'BƯỚC 4: Đã tạo thành công các bảng quản lý bài kiểm tra (bai_kiem_tra, cau_hoi, dap_an, lich_su_lam_bai, chi_tiet_tra_loi)';
PRINT 'Có thể tiếp tục với bước 5: Quản lý thông báo và tài liệu';