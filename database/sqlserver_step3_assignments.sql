-- =============================================
-- HỆ THỐNG QUẢN LÝ HỌC TẬP (LEARNING MANAGEMENT SYSTEM)
-- SQL SERVER VERSION - BƯỚC 3: QUẢN LÝ BÀI TẬP
-- Thiết kế database tối ưu cho demo dưới 30 người
-- Sử dụng tên biến tiếng Việt
-- =============================================

USE [he_thong_hoc_tap];
GO

-- =============================================
-- BƯỚC 3: QUẢN LÝ BÀI TẬP
-- =============================================

-- Bảng bài tập
CREATE TABLE [bai_tap] (
    [id_bai_tap] INT IDENTITY(1,1) PRIMARY KEY,
    [id_lop_hoc] INT NOT NULL,
    [id_chuong] INT NULL, -- Thuộc chương nào (có thể null)
    [tieu_de] NVARCHAR(300) NOT NULL,
    [mo_ta] NTEXT,
    [huong_dan] NTEXT, -- Hướng dẫn làm bài
    [loai_nop_bai] NVARCHAR(20) DEFAULT 'text' CHECK ([loai_nop_bai] IN ('text', 'file', 'text_va_file')),
    [dinh_dang_file_cho_phep] NVARCHAR(200), -- pdf,doc,docx,txt (cách nhau bởi dấu phẩy)
    [kich_thuoc_file_toi_da] INT DEFAULT 10, -- MB
    [diem_toi_da] DECIMAL(4,2) DEFAULT 10.00,
    [trong_so] DECIMAL(3,2) DEFAULT 1.00, -- Trọng số trong tổng điểm môn
    [han_nop] DATETIME2 NOT NULL,
    [cho_nop_tre] BIT DEFAULT 0,
    [giam_diem_nop_tre] DECIMAL(3,2) DEFAULT 0.50, -- Điểm trừ mỗi ngày nộp trễ
    [hien_thi_dap_an] BIT DEFAULT 0,
    [thoi_gian_hien_thi_dap_an] DATETIME2 NULL,
    [dap_an] NTEXT, -- Đáp án hoặc lời giải
    [trang_thai] NVARCHAR(20) DEFAULT 'nhap' CHECK ([trang_thai] IN ('nhap', 'da_giao', 'da_dong', 'huy')),
    [ngay_tao] DATETIME2 DEFAULT GETDATE(),
    [ngay_cap_nhat] DATETIME2 DEFAULT GETDATE(),
    CONSTRAINT [FK_bai_tap_lop_hoc] FOREIGN KEY ([id_lop_hoc]) REFERENCES [lop_hoc]([id_lop_hoc]) ON DELETE CASCADE,
    CONSTRAINT [FK_bai_tap_chuong_hoc] FOREIGN KEY ([id_chuong]) REFERENCES [chuong_hoc]([id_chuong]) ON DELETE NO ACTION
);
GO

-- Tạo index và trigger cho bảng bài tập
CREATE INDEX [idx_lop_han_nop] ON [bai_tap]([id_lop_hoc], [han_nop]);
CREATE INDEX [idx_trang_thai_bt] ON [bai_tap]([trang_thai]);
GO

CREATE TRIGGER [tr_bai_tap_update]
ON [bai_tap]
AFTER UPDATE
AS
BEGIN
    UPDATE [bai_tap]
    SET [ngay_cap_nhat] = GETDATE()
    FROM [bai_tap] bt
    INNER JOIN inserted i ON bt.[id_bai_tap] = i.[id_bai_tap];
END
GO

-- Bảng nộp bài tập
CREATE TABLE [nop_bai_tap] (
    [id_nop_bai] INT IDENTITY(1,1) PRIMARY KEY,
    [id_bai_tap] INT NOT NULL,
    [id_sinh_vien] INT NOT NULL,
    [noi_dung_text] NTEXT, -- Nội dung bài làm dạng text
    [duong_dan_file] NVARCHAR(500), -- Đường dẫn file nộp
    [ten_file_goc] NVARCHAR(255), -- Tên file gốc khi upload
    [kich_thuoc_file] BIGINT, -- Kích thước file (byte)
    [link_tham_khao] NTEXT, -- Link tham khảo nếu có
    [ngay_nop] DATETIME2 DEFAULT GETDATE(),
    [nop_tre] BIT DEFAULT 0,
    [so_ngay_tre] INT DEFAULT 0,
    [diem] DECIMAL(4,2) NULL, -- Điểm được chấm
    [nhan_xet] NTEXT, -- Nhận xét từ giảng viên
    [trang_thai] NVARCHAR(20) DEFAULT 'da_nop' CHECK ([trang_thai] IN ('da_nop', 'dang_cham', 'da_cham', 'can_sua')),
    [ngay_cham] DATETIME2 NULL,
    [id_giang_vien_cham] INT NULL, -- Giảng viên chấm bài
    CONSTRAINT [FK_nop_bai_tap_bai_tap] FOREIGN KEY ([id_bai_tap]) REFERENCES [bai_tap]([id_bai_tap]) ON DELETE CASCADE,
    CONSTRAINT [FK_nop_bai_tap_sinh_vien] FOREIGN KEY ([id_sinh_vien]) REFERENCES [nguoi_dung]([id_nguoi_dung]) ON DELETE NO ACTION,
    CONSTRAINT [FK_nop_bai_tap_giang_vien] FOREIGN KEY ([id_giang_vien_cham]) REFERENCES [nguoi_dung]([id_nguoi_dung]) ON DELETE SET NULL,
    CONSTRAINT [unique_bai_tap_sinh_vien] UNIQUE ([id_bai_tap], [id_sinh_vien])
);
GO

-- Tạo index cho bảng nộp bài tập
CREATE INDEX [idx_trang_thai_cham] ON [nop_bai_tap]([trang_thai]);
CREATE INDEX [idx_ngay_nop] ON [nop_bai_tap]([ngay_nop]);
GO

-- Trigger: Tự động tính toán nộp trễ khi insert/update
CREATE TRIGGER [tr_tinh_nop_tre]
ON [nop_bai_tap]
AFTER INSERT, UPDATE
AS
BEGIN
    UPDATE [nop_bai_tap]
    SET 
        [nop_tre] = CASE 
            WHEN nbt.[ngay_nop] > bt.[han_nop] THEN 1 
            ELSE 0 
        END,
        [so_ngay_tre] = CASE 
            WHEN nbt.[ngay_nop] > bt.[han_nop] THEN DATEDIFF(day, bt.[han_nop], nbt.[ngay_nop])
            ELSE 0 
        END
    FROM [nop_bai_tap] nbt
    INNER JOIN [bai_tap] bt ON nbt.[id_bai_tap] = bt.[id_bai_tap]
    INNER JOIN inserted i ON nbt.[id_nop_bai] = i.[id_nop_bai];
END
GO

-- Trigger: Cập nhật trạng thái bài tập khi có bài nộp
CREATE TRIGGER [tr_cap_nhat_trang_thai_bai_tap]
ON [nop_bai_tap]
AFTER INSERT
AS
BEGIN
    -- Cập nhật trạng thái bài tập thành 'da_giao' nếu chưa giao
    UPDATE [bai_tap]
    SET [trang_thai] = 'da_giao'
    FROM [bai_tap] bt
    INNER JOIN inserted i ON bt.[id_bai_tap] = i.[id_bai_tap]
    WHERE bt.[trang_thai] = 'nhap';
END
GO

-- Thông báo hoàn tất bước 3
PRINT 'BƯỚC 3: Đã tạo thành công các bảng quản lý bài tập (bai_tap, nop_bai_tap)';
PRINT 'Có thể tiếp tục với bước 4: Quản lý bài kiểm tra';