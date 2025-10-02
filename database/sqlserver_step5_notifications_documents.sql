-- =============================================
-- HỆ THỐNG QUẢN LÝ HỌC TẬP (LEARNING MANAGEMENT SYSTEM)
-- SQL SERVER VERSION - BƯỚC 5: QUẢN LÝ THÔNG BÁO VÀ TÀI LIỆU
-- Thiết kế database tối ưu cho demo dưới 30 người
-- Sử dụng tên biến tiếng Việt
-- =============================================

USE [he_thong_hoc_tap];
GO

-- =============================================
-- BƯỚC 5: QUẢN LÝ THÔNG BÁO VÀ TÀI LIỆU
-- =============================================

-- Bảng thông báo
CREATE TABLE [thong_bao] (
    [id_thong_bao] INT IDENTITY(1,1) PRIMARY KEY,
    [id_nguoi_gui] INT NOT NULL, -- Người gửi (giảng viên hoặc hệ thống)
    [id_lop_hoc] INT NULL, -- Gửi cho lớp cụ thể (null = thông báo hệ thống)
    [loai_thong_bao] NVARCHAR(20) NOT NULL CHECK ([loai_thong_bao] IN ('he_thong', 'giang_vien', 'nhac_lich', 'ket_qua')),
    [tieu_de] NVARCHAR(300) NOT NULL,
    [noi_dung] NTEXT NOT NULL,
    [muc_do_uu_tien] NVARCHAR(20) DEFAULT 'trung_binh' CHECK ([muc_do_uu_tien] IN ('thap', 'trung_binh', 'cao', 'khan_cap')),
    [co_gui_email] BIT DEFAULT 0,
    [thoi_gian_gui] DATETIME2 DEFAULT GETDATE(),
    [trang_thai] NVARCHAR(20) DEFAULT 'da_gui' CHECK ([trang_thai] IN ('nhap', 'da_gui', 'da_huy')),
    [ngay_het_han] DATETIME2 NULL, -- Thông báo tự động xóa sau 6 tháng
    CONSTRAINT [FK_thong_bao_nguoi_gui] FOREIGN KEY ([id_nguoi_gui]) REFERENCES [nguoi_dung]([id_nguoi_dung]) ON DELETE CASCADE,
    CONSTRAINT [FK_thong_bao_lop_hoc] FOREIGN KEY ([id_lop_hoc]) REFERENCES [lop_hoc]([id_lop_hoc]) ON DELETE CASCADE
);
GO

-- Tạo index cho bảng thông báo
CREATE INDEX [idx_lop_thoi_gian_tb] ON [thong_bao]([id_lop_hoc], [thoi_gian_gui]);
CREATE INDEX [idx_loai_uu_tien] ON [thong_bao]([loai_thong_bao], [muc_do_uu_tien]);
CREATE INDEX [idx_het_han] ON [thong_bao]([ngay_het_han]);
GO

-- Bảng trạng thái đọc thông báo
CREATE TABLE [trang_thai_doc_thong_bao] (
    [id_trang_thai] INT IDENTITY(1,1) PRIMARY KEY,
    [id_thong_bao] INT NOT NULL,
    [id_nguoi_nhan] INT NOT NULL,
    [da_doc] BIT DEFAULT 0,
    [thoi_gian_doc] DATETIME2 NULL,
    [da_xem_chi_tiet] BIT DEFAULT 0,
    [ngay_tao] DATETIME2 DEFAULT GETDATE(),
    CONSTRAINT [FK_trang_thai_doc_thong_bao] FOREIGN KEY ([id_thong_bao]) REFERENCES [thong_bao]([id_thong_bao]) ON DELETE CASCADE,
    CONSTRAINT [FK_trang_thai_doc_nguoi_nhan] FOREIGN KEY ([id_nguoi_nhan]) REFERENCES [nguoi_dung]([id_nguoi_dung]) ON DELETE NO ACTION,
    CONSTRAINT [unique_thong_bao_nguoi_nhan] UNIQUE ([id_thong_bao], [id_nguoi_nhan])
);
GO

-- Tạo index cho bảng trạng thái đọc thông báo
CREATE INDEX [idx_da_doc] ON [trang_thai_doc_thong_bao]([da_doc]);
CREATE INDEX [idx_nguoi_nhan] ON [trang_thai_doc_thong_bao]([id_nguoi_nhan]);
GO

-- Bảng tài liệu học tập
CREATE TABLE [tai_lieu] (
    [id_tai_lieu] INT IDENTITY(1,1) PRIMARY KEY,
    [id_lop_hoc] INT NOT NULL,
    [id_chuong] INT NULL, -- Thuộc chương cụ thể (có thể null)
    [loai_tai_lieu] NVARCHAR(30) NOT NULL CHECK ([loai_tai_lieu] IN ('slide_giang_day', 'tai_lieu_tham_khao', 'tai_lieu_on_tap', 'de_cuong', 'khac')),
    [tieu_de] NVARCHAR(300) NOT NULL,
    [mo_ta] NTEXT,
    [duong_dan_file] NVARCHAR(500), -- Đường dẫn file hoặc URL
    [ten_file_goc] NVARCHAR(255),
    [kich_thuoc_file] BIGINT, -- Kích thước file (byte)
    [dinh_dang_file] NVARCHAR(10), -- pdf, doc, docx, ppt, etc.
    [tac_gia] NVARCHAR(200) NULL,
    [nam_xuat_ban] INT NULL,
    [tu_khoa] NTEXT, -- Từ khóa tìm kiếm, cách nhau bởi dấu phẩy
    [luot_tai] INT DEFAULT 0,
    [thu_tu_hien_thi] INT DEFAULT 1,
    [trang_thai] NVARCHAR(20) DEFAULT 'hoat_dong' CHECK ([trang_thai] IN ('hoat_dong', 'an', 'tam_khoa')),
    [ngay_tao] DATETIME2 DEFAULT GETDATE(),
    [ngay_cap_nhat] DATETIME2 DEFAULT GETDATE(),
    CONSTRAINT [FK_tai_lieu_lop_hoc] FOREIGN KEY ([id_lop_hoc]) REFERENCES [lop_hoc]([id_lop_hoc]) ON DELETE CASCADE,
    CONSTRAINT [FK_tai_lieu_chuong_hoc] FOREIGN KEY ([id_chuong]) REFERENCES [chuong_hoc]([id_chuong]) ON DELETE NO ACTION
);
GO

-- Tạo index và trigger cho bảng tài liệu
CREATE INDEX [idx_lop_loai] ON [tai_lieu]([id_lop_hoc], [loai_tai_lieu]);
CREATE INDEX [idx_chuong_tl] ON [tai_lieu]([id_chuong]);
GO

-- Tạo Full-Text Catalog và Index cho tìm kiếm tài liệu (nếu SQL Server hỗ trợ)
IF NOT EXISTS (SELECT * FROM sys.fulltext_catalogs WHERE name = 'ftc_tai_lieu')
BEGIN
    CREATE FULLTEXT CATALOG [ftc_tai_lieu];
END
GO

-- Tạo Full-Text Index trên các cột text (bỏ qua nếu không cần thiết cho demo)
-- IF NOT EXISTS (SELECT * FROM sys.fulltext_indexes WHERE object_id = OBJECT_ID('[tai_lieu]'))
-- BEGIN
--     CREATE FULLTEXT INDEX ON [tai_lieu]([tieu_de], [mo_ta], [tu_khoa])
--     KEY INDEX [PRIMARY]
--     ON [ftc_tai_lieu];
-- END
-- GO

CREATE TRIGGER [tr_tai_lieu_update]
ON [tai_lieu]
AFTER UPDATE
AS
BEGIN
    UPDATE [tai_lieu]
    SET [ngay_cap_nhat] = GETDATE()
    FROM [tai_lieu] tl
    INNER JOIN inserted i ON tl.[id_tai_lieu] = i.[id_tai_lieu];
END
GO

-- Bảng nhật ký hoạt động
CREATE TABLE [nhat_ky_hoat_dong] (
    [id_nhat_ky] INT IDENTITY(1,1) PRIMARY KEY,
    [id_nguoi_dung] INT NOT NULL,
    [loai_hoat_dong] NVARCHAR(30) NOT NULL CHECK ([loai_hoat_dong] IN ('dang_nhap', 'dang_xuat', 'xem_bai_giang', 'nop_bai_tap', 'lam_kiem_tra', 'tai_tai_lieu', 'gui_thong_bao')),
    [mo_ta_hoat_dong] NTEXT,
    [id_doi_tuong] INT NULL, -- ID của đối tượng liên quan (bài giảng, bài tập, etc.)
    [loai_doi_tuong] NVARCHAR(50) NULL, -- Loại đối tượng (bai_giang, bai_tap, bai_kiem_tra, etc.)
    [dia_chi_ip] NVARCHAR(45),
    [thong_tin_trinh_duyet] NTEXT,
    [thoi_gian] DATETIME2 DEFAULT GETDATE(),
    CONSTRAINT [FK_nhat_ky_hoat_dong_nguoi_dung] FOREIGN KEY ([id_nguoi_dung]) REFERENCES [nguoi_dung]([id_nguoi_dung]) ON DELETE CASCADE
);
GO

-- Tạo index cho bảng nhật ký hoạt động
CREATE INDEX [idx_nguoi_dung_thoi_gian] ON [nhat_ky_hoat_dong]([id_nguoi_dung], [thoi_gian]);
CREATE INDEX [idx_loai_hoat_dong] ON [nhat_ky_hoat_dong]([loai_hoat_dong]);
CREATE INDEX [idx_thoi_gian_nk] ON [nhat_ky_hoat_dong]([thoi_gian]);
GO

-- Trigger: Tự động tạo thông báo trạng thái đọc khi có thông báo mới
CREATE TRIGGER [tr_tao_trang_thai_doc_thong_bao]
ON [thong_bao]
AFTER INSERT
AS
BEGIN
    INSERT INTO [trang_thai_doc_thong_bao] ([id_thong_bao], [id_nguoi_nhan])
    SELECT i.[id_thong_bao], dkl.[id_sinh_vien]
    FROM inserted i
    INNER JOIN [dang_ky_lop] dkl ON i.[id_lop_hoc] = dkl.[id_lop_hoc]
    WHERE i.[id_lop_hoc] IS NOT NULL 
    AND dkl.[trang_thai] = 'dang_hoc';
END
GO

-- Trigger: Tự động cập nhật lượt tải khi tài liệu được tải
CREATE TRIGGER [tr_cap_nhat_luot_tai]
ON [nhat_ky_hoat_dong]
AFTER INSERT
AS
BEGIN
    UPDATE [tai_lieu]
    SET [luot_tai] = [luot_tai] + 1
    FROM [tai_lieu] tl
    INNER JOIN inserted i ON tl.[id_tai_lieu] = i.[id_doi_tuong]
    WHERE i.[loai_hoat_dong] = 'tai_tai_lieu' 
    AND i.[loai_doi_tuong] = 'tai_lieu';
END
GO

-- Thông báo hoàn tất bước 5
PRINT 'BƯỚC 5: Đã tạo thành công các bảng quản lý thông báo và tài liệu (thong_bao, trang_thai_doc_thong_bao, tai_lieu, nhat_ky_hoat_dong)';
PRINT 'Có thể tiếp tục với bước 6: Cấu hình hệ thống và các thành phần cuối cùng';