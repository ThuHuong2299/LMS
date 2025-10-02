-- =============================================
-- HỆ THỐNG QUẢN LÝ HỌC TẬP (LEARNING MANAGEMENT SYSTEM)
-- SQL SERVER VERSION - BƯỚC 2: QUẢN LÝ BÀI GIẢNG VÀ CHƯƠNG HỌC
-- Thiết kế database tối ưu cho demo dưới 30 người
-- Sử dụng tên biến tiếng Việt
-- =============================================

USE [he_thong_hoc_tap];
GO

-- =============================================
-- BƯỚC 2: QUẢN LÝ BÀI GIẢNG VÀ CHƯƠNG HỌC
-- =============================================

-- Bảng chương học
CREATE TABLE [chuong_hoc] (
    [id_chuong] INT IDENTITY(1,1) PRIMARY KEY,
    [id_lop_hoc] INT NOT NULL,
    [so_chuong] INT NOT NULL, -- Số thứ tự chương
    [ten_chuong] NVARCHAR(200) NOT NULL,
    [mo_ta] NTEXT,
    [thu_tu_hien_thi] INT DEFAULT 1,
    [trang_thai] NVARCHAR(20) DEFAULT 'hoat_dong' CHECK ([trang_thai] IN ('hoat_dong', 'an', 'tam_khoa')),
    [ngay_tao] DATETIME2 DEFAULT GETDATE(),
    [ngay_cap_nhat] DATETIME2 DEFAULT GETDATE(),
    CONSTRAINT [FK_chuong_hoc_lop_hoc] FOREIGN KEY ([id_lop_hoc]) REFERENCES [lop_hoc]([id_lop_hoc]) ON DELETE CASCADE,
    CONSTRAINT [unique_chuong_lop] UNIQUE ([id_lop_hoc], [so_chuong])
);
GO

-- Tạo index và trigger cho bảng chương học
CREATE INDEX [idx_lop_chuong] ON [chuong_hoc]([id_lop_hoc], [thu_tu_hien_thi]);
GO

CREATE TRIGGER [tr_chuong_hoc_update]
ON [chuong_hoc]
AFTER UPDATE
AS
BEGIN
    UPDATE [chuong_hoc]
    SET [ngay_cap_nhat] = GETDATE()
    FROM [chuong_hoc] ch
    INNER JOIN inserted i ON ch.[id_chuong] = i.[id_chuong];
END
GO

-- Bảng bài giảng
CREATE TABLE [bai_giang] (
    [id_bai_giang] INT IDENTITY(1,1) PRIMARY KEY,
    [id_chuong] INT NOT NULL,
    [tieu_de] NVARCHAR(300) NOT NULL,
    [mo_ta] NTEXT,
    [loai_bai_giang] NVARCHAR(20) NOT NULL DEFAULT 'video' CHECK ([loai_bai_giang] IN ('video', 'document', 'link')),
    [duong_dan_file] NVARCHAR(500), -- Đường dẫn video/file hoặc URL link
    [thoi_luong_video] INT NULL, -- Thời lượng video tính bằng giây
    [kich_thuoc_file] BIGINT NULL, -- Kích thước file tính bằng byte
    [thu_tu_hien_thi] INT DEFAULT 1,
    [ngay_mo] DATETIME2 NULL, -- Thời gian mở bài giảng
    [ngay_dong] DATETIME2 NULL, -- Thời gian đóng bài giảng
    [co_bat_buoc] BIT DEFAULT 0, -- Bài giảng bắt buộc phải xem
    [trang_thai] NVARCHAR(20) DEFAULT 'hoat_dong' CHECK ([trang_thai] IN ('hoat_dong', 'an', 'tam_khoa')),
    [luot_xem] INT DEFAULT 0,
    [ngay_tao] DATETIME2 DEFAULT GETDATE(),
    [ngay_cap_nhat] DATETIME2 DEFAULT GETDATE(),
    CONSTRAINT [FK_bai_giang_chuong_hoc] FOREIGN KEY ([id_chuong]) REFERENCES [chuong_hoc]([id_chuong]) ON DELETE CASCADE
);
GO

-- Tạo index và trigger cho bảng bài giảng
CREATE INDEX [idx_chuong_thu_tu] ON [bai_giang]([id_chuong], [thu_tu_hien_thi]);
CREATE INDEX [idx_trang_thai] ON [bai_giang]([trang_thai]);
GO

CREATE TRIGGER [tr_bai_giang_update]
ON [bai_giang]
AFTER UPDATE
AS
BEGIN
    UPDATE [bai_giang]
    SET [ngay_cap_nhat] = GETDATE()
    FROM [bai_giang] bg
    INNER JOIN inserted i ON bg.[id_bai_giang] = i.[id_bai_giang];
END
GO

-- Bảng tiến độ xem bài giảng
CREATE TABLE [tien_do_xem] (
    [id_tien_do] INT IDENTITY(1,1) PRIMARY KEY,
    [id_sinh_vien] INT NOT NULL,
    [id_bai_giang] INT NOT NULL,
    [thoi_gian_xem] INT DEFAULT 0, -- Thời gian đã xem (giây)
    [ty_le_hoan_thanh] DECIMAL(5,2) DEFAULT 0.00, -- Tỷ lệ % hoàn thành
    [da_hoan_thanh] BIT DEFAULT 0, -- Đã xem >= 80%
    [lan_xem_dau] DATETIME2 NULL, -- Lần đầu tiên xem
    [lan_xem_cuoi] DATETIME2 NULL, -- Lần cuối xem
    [so_lan_xem] INT DEFAULT 0,
    [ngay_cap_nhat] DATETIME2 DEFAULT GETDATE(),
    CONSTRAINT [FK_tien_do_xem_sinh_vien] FOREIGN KEY ([id_sinh_vien]) REFERENCES [nguoi_dung]([id_nguoi_dung]) ON DELETE CASCADE,
    CONSTRAINT [FK_tien_do_xem_bai_giang] FOREIGN KEY ([id_bai_giang]) REFERENCES [bai_giang]([id_bai_giang]) ON DELETE CASCADE,
    CONSTRAINT [unique_sinh_vien_bai_giang] UNIQUE ([id_sinh_vien], [id_bai_giang])
);
GO

-- Tạo index và trigger cho bảng tiến độ xem
CREATE INDEX [idx_hoan_thanh] ON [tien_do_xem]([da_hoan_thanh]);
CREATE INDEX [idx_ty_le] ON [tien_do_xem]([ty_le_hoan_thanh]);
GO

CREATE TRIGGER [tr_tien_do_xem_update]
ON [tien_do_xem]
AFTER UPDATE
AS
BEGIN
    UPDATE [tien_do_xem]
    SET [ngay_cap_nhat] = GETDATE()
    FROM [tien_do_xem] tdx
    INNER JOIN inserted i ON tdx.[id_tien_do] = i.[id_tien_do];
END
GO

-- Trigger: Tự động cập nhật số lượt xem bài giảng
CREATE TRIGGER [tr_cap_nhat_luot_xem] 
ON [tien_do_xem]
AFTER INSERT
AS
BEGIN
    UPDATE [bai_giang] 
    SET [luot_xem] = [luot_xem] + 1
    FROM [bai_giang] bg
    INNER JOIN inserted i ON bg.[id_bai_giang] = i.[id_bai_giang];
END
GO

-- Trigger: Tự động cập nhật trạng thái hoàn thành bài giảng
CREATE TRIGGER [tr_cap_nhat_hoan_thanh_bai_giang]
ON [tien_do_xem]
AFTER UPDATE
AS
BEGIN
    DECLARE @ty_le_toi_thieu DECIMAL(5,2) = 80.00; -- Mặc định 80%
    
    -- Cập nhật trạng thái hoàn thành dựa trên tỷ lệ
    UPDATE tdx
    SET [da_hoan_thanh] = CASE 
        WHEN tdx.[ty_le_hoan_thanh] >= @ty_le_toi_thieu THEN 1 
        ELSE 0 
    END
    FROM [tien_do_xem] tdx
    INNER JOIN inserted i ON tdx.[id_tien_do] = i.[id_tien_do];
END
GO

-- Thông báo hoàn tất bước 2
PRINT 'BƯỚC 2: Đã tạo thành công các bảng quản lý bài giảng (chuong_hoc, bai_giang, tien_do_xem)';
PRINT 'Có thể tiếp tục với bước 3: Quản lý bài tập';