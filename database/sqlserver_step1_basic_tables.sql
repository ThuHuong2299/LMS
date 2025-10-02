-- =============================================
-- HỆ THỐNG QUẢN LÝ HỌC TẬP (LEARNING MANAGEMENT SYSTEM)
-- SQL SERVER VERSION - BƯỚC 1: CÁC BẢNG CƠ BẢN
-- Thiết kế database tối ưu cho demo dưới 30 người
-- Sử dụng tên biến tiếng Việt
-- =============================================

-- Tạo database
IF NOT EXISTS (SELECT * FROM sys.databases WHERE name = 'he_thong_hoc_tap')
BEGIN
    CREATE DATABASE [he_thong_hoc_tap];
END
GO

USE [he_thong_hoc_tap];
GO

-- =============================================
-- BƯỚC 1: CÁC BẢNG CƠ BẢN
-- =============================================

-- Bảng vai trò
CREATE TABLE [vai_tro] (
    [id_vai_tro] INT IDENTITY(1,1) PRIMARY KEY,
    [ten_vai_tro] NVARCHAR(50) NOT NULL UNIQUE, -- giảng viên, sinh viên
    [mo_ta] NTEXT,
    [trang_thai] NVARCHAR(20) DEFAULT 'hoat_dong' CHECK ([trang_thai] IN ('hoat_dong', 'khong_hoat_dong')),
    [ngay_tao] DATETIME2 DEFAULT GETDATE()
);
GO

-- Bảng người dùng
CREATE TABLE [nguoi_dung] (
    [id_nguoi_dung] INT IDENTITY(1,1) PRIMARY KEY,
    [ma_nguoi_dung] NVARCHAR(20) NOT NULL UNIQUE, -- Mã sinh viên/giảng viên
    [ho_ten] NVARCHAR(100) NOT NULL,
    [email] NVARCHAR(100) NOT NULL UNIQUE,
    [mat_khau] NVARCHAR(255) NOT NULL, -- Mã hóa bằng password_hash
    [so_dien_thoai] NVARCHAR(15),
    [dia_chi] NTEXT,
    [anh_dai_dien] NVARCHAR(255) DEFAULT 'avatar_default.jpg',
    [id_vai_tro] INT NOT NULL,
    [trang_thai] NVARCHAR(20) DEFAULT 'hoat_dong' CHECK ([trang_thai] IN ('hoat_dong', 'tam_khoa', 'da_xoa')),
    [lan_dang_nhap_cuoi] DATETIME2 NULL,
    [ngay_tao] DATETIME2 DEFAULT GETDATE(),
    [ngay_cap_nhat] DATETIME2 DEFAULT GETDATE(),
    CONSTRAINT [FK_nguoi_dung_vai_tro] FOREIGN KEY ([id_vai_tro]) REFERENCES [vai_tro]([id_vai_tro])
);
GO

-- Tạo index cho bảng người dùng
CREATE INDEX [idx_email] ON [nguoi_dung]([email]);
CREATE INDEX [idx_ma_nguoi_dung] ON [nguoi_dung]([ma_nguoi_dung]);
CREATE INDEX [idx_vai_tro] ON [nguoi_dung]([id_vai_tro]);
GO

-- Trigger cập nhật ngày_cap_nhat cho bảng nguoi_dung
CREATE TRIGGER [tr_nguoi_dung_update]
ON [nguoi_dung]
AFTER UPDATE
AS
BEGIN
    UPDATE [nguoi_dung]
    SET [ngay_cap_nhat] = GETDATE()
    FROM [nguoi_dung] nd
    INNER JOIN inserted i ON nd.[id_nguoi_dung] = i.[id_nguoi_dung];
END
GO

-- Bảng môn học
CREATE TABLE [mon_hoc] (
    [id_mon_hoc] INT IDENTITY(1,1) PRIMARY KEY,
    [ma_mon_hoc] NVARCHAR(20) NOT NULL UNIQUE, -- Mã môn học (VD: CNPM01)
    [ten_mon_hoc] NVARCHAR(200) NOT NULL,
    [mo_ta] NTEXT,
    [so_tin_chi] INT DEFAULT 3,
    [trang_thai] NVARCHAR(20) DEFAULT 'hoat_dong' CHECK ([trang_thai] IN ('hoat_dong', 'ngung_day')),
    [ngay_tao] DATETIME2 DEFAULT GETDATE(),
    [ngay_cap_nhat] DATETIME2 DEFAULT GETDATE()
);
GO

-- Tạo index và trigger cho bảng môn học
CREATE INDEX [idx_ma_mon_hoc] ON [mon_hoc]([ma_mon_hoc]);
GO

CREATE TRIGGER [tr_mon_hoc_update]
ON [mon_hoc]
AFTER UPDATE
AS
BEGIN
    UPDATE [mon_hoc]
    SET [ngay_cap_nhat] = GETDATE()
    FROM [mon_hoc] mh
    INNER JOIN inserted i ON mh.[id_mon_hoc] = i.[id_mon_hoc];
END
GO

-- Bảng lớp học
CREATE TABLE [lop_hoc] (
    [id_lop_hoc] INT IDENTITY(1,1) PRIMARY KEY,
    [ma_lop_hoc] NVARCHAR(20) NOT NULL UNIQUE, -- Mã lớp (VD: CNPM01_2024_01)
    [ten_lop_hoc] NVARCHAR(200) NOT NULL,
    [id_mon_hoc] INT NOT NULL,
    [id_giang_vien] INT NOT NULL, -- Giảng viên phụ trách
    [so_luong_toi_da] INT DEFAULT 30,
    [mo_ta] NTEXT,
    [ngay_bat_dau] DATE NOT NULL,
    [ngay_ket_thuc] DATE NOT NULL,
    [trang_thai] NVARCHAR(20) DEFAULT 'chua_bat_dau' CHECK ([trang_thai] IN ('chua_bat_dau', 'dang_hoc', 'da_ket_thuc', 'tam_dung')),
    [ngay_tao] DATETIME2 DEFAULT GETDATE(),
    [ngay_cap_nhat] DATETIME2 DEFAULT GETDATE(),
    CONSTRAINT [FK_lop_hoc_mon_hoc] FOREIGN KEY ([id_mon_hoc]) REFERENCES [mon_hoc]([id_mon_hoc]),
    CONSTRAINT [FK_lop_hoc_giang_vien] FOREIGN KEY ([id_giang_vien]) REFERENCES [nguoi_dung]([id_nguoi_dung])
);
GO

-- Tạo index và trigger cho bảng lớp học
CREATE INDEX [idx_ma_lop_hoc] ON [lop_hoc]([ma_lop_hoc]);
CREATE INDEX [idx_giang_vien] ON [lop_hoc]([id_giang_vien]);
CREATE INDEX [idx_mon_hoc] ON [lop_hoc]([id_mon_hoc]);
GO

CREATE TRIGGER [tr_lop_hoc_update]
ON [lop_hoc]
AFTER UPDATE
AS
BEGIN
    UPDATE [lop_hoc]
    SET [ngay_cap_nhat] = GETDATE()
    FROM [lop_hoc] lh
    INNER JOIN inserted i ON lh.[id_lop_hoc] = i.[id_lop_hoc];
END
GO

-- Bảng đăng ký lớp học (quan hệ nhiều-nhiều giữa sinh viên và lớp)
CREATE TABLE [dang_ky_lop] (
    [id_dang_ky] INT IDENTITY(1,1) PRIMARY KEY,
    [id_sinh_vien] INT NOT NULL,
    [id_lop_hoc] INT NOT NULL,
    [ngay_dang_ky] DATETIME2 DEFAULT GETDATE(),
    [trang_thai] NVARCHAR(20) DEFAULT 'dang_hoc' CHECK ([trang_thai] IN ('dang_hoc', 'da_hoan_thanh', 'da_bo', 'bi_loai')),
    [diem_tong_ket] DECIMAL(4,2) NULL, -- Điểm từ 0-10
    [ghi_chu] NTEXT,
    CONSTRAINT [FK_dang_ky_lop_sinh_vien] FOREIGN KEY ([id_sinh_vien]) REFERENCES [nguoi_dung]([id_nguoi_dung]),
    CONSTRAINT [FK_dang_ky_lop_lop_hoc] FOREIGN KEY ([id_lop_hoc]) REFERENCES [lop_hoc]([id_lop_hoc]),
    CONSTRAINT [unique_sinh_vien_lop] UNIQUE ([id_sinh_vien], [id_lop_hoc])
);
GO

-- Tạo index cho bảng đăng ký lớp
CREATE INDEX [idx_sinh_vien] ON [dang_ky_lop]([id_sinh_vien]);
CREATE INDEX [idx_lop_hoc] ON [dang_ky_lop]([id_lop_hoc]);
GO

-- Insert dữ liệu mẫu cho bảng vai trò
INSERT INTO [vai_tro] ([ten_vai_tro], [mo_ta]) VALUES 
(N'giang_vien', N'Giảng viên - có quyền tạo lớp, bài giảng, bài tập'),
(N'sinh_vien', N'Sinh viên - tham gia học và làm bài tập');
GO

-- Thông báo hoàn tất bước 1
PRINT 'BƯỚC 1: Đã tạo thành công các bảng cơ bản (vai_tro, nguoi_dung, mon_hoc, lop_hoc, dang_ky_lop)';
PRINT 'Có thể tiếp tục với bước 2: Quản lý bài giảng và chương học';