-- =============================================
-- HỆ THỐNG QUẢN LÝ HỌC TẬP (LEARNING MANAGEMENT SYSTEM)
-- Thiết kế database tối ưu cho demo dưới 30 người
-- Sử dụng tên biến tiếng Việt
-- =============================================

-- Tạo database
CREATE DATABASE IF NOT EXISTS `he_thong_hoc_tap` 
DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

USE `he_thong_hoc_tap`;

-- =============================================
-- BƯỚC 1: CÁC BẢNG CƠ BẢN
-- =============================================

-- Bảng vai trò
CREATE TABLE `vai_tro` (
    `id_vai_tro` INT AUTO_INCREMENT PRIMARY KEY,
    `ten_vai_tro` VARCHAR(50) NOT NULL UNIQUE COMMENT 'giảng viên, sinh viên',
    `mo_ta` TEXT,
    `trang_thai` ENUM('hoat_dong', 'khong_hoat_dong') DEFAULT 'hoat_dong',
    `ngay_tao` TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB COMMENT='Quản lý vai trò người dùng';

-- Bảng người dùng
CREATE TABLE `nguoi_dung` (
    `id_nguoi_dung` INT AUTO_INCREMENT PRIMARY KEY,
    `ma_nguoi_dung` VARCHAR(20) NOT NULL UNIQUE COMMENT 'Mã sinh viên/giảng viên',
    `ho_ten` VARCHAR(100) NOT NULL,
    `email` VARCHAR(100) NOT NULL UNIQUE,
    `mat_khau` VARCHAR(255) NOT NULL COMMENT 'Mã hóa bằng password_hash',
    `so_dien_thoai` VARCHAR(15),
    `dia_chi` TEXT,
    `anh_dai_dien` VARCHAR(255) DEFAULT 'avatar_default.jpg',
    `id_vai_tro` INT NOT NULL,
    `trang_thai` ENUM('hoat_dong', 'tam_khoa', 'da_xoa') DEFAULT 'hoat_dong',
    `lan_dang_nhap_cuoi` TIMESTAMP NULL,
    `ngay_tao` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    `ngay_cap_nhat` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (`id_vai_tro`) REFERENCES `vai_tro`(`id_vai_tro`),
    INDEX `idx_email` (`email`),
    INDEX `idx_ma_nguoi_dung` (`ma_nguoi_dung`),
    INDEX `idx_vai_tro` (`id_vai_tro`)
) ENGINE=InnoDB COMMENT='Thông tin người dùng';

-- Bảng môn học
CREATE TABLE `mon_hoc` (
    `id_mon_hoc` INT AUTO_INCREMENT PRIMARY KEY,
    `ma_mon_hoc` VARCHAR(20) NOT NULL UNIQUE COMMENT 'Mã môn học (VD: CNPM01)',
    `ten_mon_hoc` VARCHAR(200) NOT NULL,
    `mo_ta` TEXT,
    `so_tin_chi` INT DEFAULT 3,
    `trang_thai` ENUM('hoat_dong', 'ngung_day') DEFAULT 'hoat_dong',
    `ngay_tao` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    `ngay_cap_nhat` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX `idx_ma_mon_hoc` (`ma_mon_hoc`)
) ENGINE=InnoDB COMMENT='Danh sách môn học';

-- Bảng lớp học
CREATE TABLE `lop_hoc` (
    `id_lop_hoc` INT AUTO_INCREMENT PRIMARY KEY,
    `ma_lop_hoc` VARCHAR(20) NOT NULL UNIQUE COMMENT 'Mã lớp (VD: CNPM01_2024_01)',
    `ten_lop_hoc` VARCHAR(200) NOT NULL,
    `id_mon_hoc` INT NOT NULL,
    `id_giang_vien` INT NOT NULL COMMENT 'Giảng viên phụ trách',
    `so_luong_toi_da` INT DEFAULT 30,
    `mo_ta` TEXT,
    `ngay_bat_dau` DATE NOT NULL,
    `ngay_ket_thuc` DATE NOT NULL,
    `trang_thai` ENUM('chua_bat_dau', 'dang_hoc', 'da_ket_thuc', 'tam_dung') DEFAULT 'chua_bat_dau',
    `ngay_tao` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    `ngay_cap_nhat` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (`id_mon_hoc`) REFERENCES `mon_hoc`(`id_mon_hoc`),
    FOREIGN KEY (`id_giang_vien`) REFERENCES `nguoi_dung`(`id_nguoi_dung`),
    INDEX `idx_ma_lop_hoc` (`ma_lop_hoc`),
    INDEX `idx_giang_vien` (`id_giang_vien`),
    INDEX `idx_mon_hoc` (`id_mon_hoc`)
) ENGINE=InnoDB COMMENT='Lớp học cụ thể';

-- Bảng đăng ký lớp học (quan hệ nhiều-nhiều giữa sinh viên và lớp)
CREATE TABLE `dang_ky_lop` (
    `id_dang_ky` INT AUTO_INCREMENT PRIMARY KEY,
    `id_sinh_vien` INT NOT NULL,
    `id_lop_hoc` INT NOT NULL,
    `ngay_dang_ky` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    `trang_thai` ENUM('dang_hoc', 'da_hoan_thanh', 'da_bo', 'bi_loai') DEFAULT 'dang_hoc',
    `diem_tong_ket` DECIMAL(4,2) NULL COMMENT 'Điểm từ 0-10',
    `ghi_chu` TEXT,
    FOREIGN KEY (`id_sinh_vien`) REFERENCES `nguoi_dung`(`id_nguoi_dung`),
    FOREIGN KEY (`id_lop_hoc`) REFERENCES `lop_hoc`(`id_lop_hoc`),
    UNIQUE KEY `unique_sinh_vien_lop` (`id_sinh_vien`, `id_lop_hoc`),
    INDEX `idx_sinh_vien` (`id_sinh_vien`),
    INDEX `idx_lop_hoc` (`id_lop_hoc`)
) ENGINE=InnoDB COMMENT='Đăng ký tham gia lớp học';

-- Insert dữ liệu mẫu cho bảng vai trò
INSERT INTO `vai_tro` (`ten_vai_tro`, `mo_ta`) VALUES 
('giang_vien', 'Giảng viên - có quyền tạo lớp, bài giảng, bài tập'),
('sinh_vien', 'Sinh viên - tham gia học và làm bài tập');

-- =============================================
-- BƯỚC 2: QUẢN LÝ BÀI GIẢNG VÀ CHƯƠNG HỌC
-- =============================================

-- Bảng chương học
CREATE TABLE `chuong_hoc` (
    `id_chuong` INT AUTO_INCREMENT PRIMARY KEY,
    `id_lop_hoc` INT NOT NULL,
    `so_chuong` INT NOT NULL COMMENT 'Số thứ tự chương',
    `ten_chuong` VARCHAR(200) NOT NULL,
    `mo_ta` TEXT,
    `thu_tu_hien_thi` INT DEFAULT 1,
    `trang_thai` ENUM('hoat_dong', 'an', 'tam_khoa') DEFAULT 'hoat_dong',
    `ngay_tao` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    `ngay_cap_nhat` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (`id_lop_hoc`) REFERENCES `lop_hoc`(`id_lop_hoc`) ON DELETE CASCADE,
    UNIQUE KEY `unique_chuong_lop` (`id_lop_hoc`, `so_chuong`),
    INDEX `idx_lop_chuong` (`id_lop_hoc`, `thu_tu_hien_thi`)
) ENGINE=InnoDB COMMENT='Chương học trong từng lớp';

-- Bảng bài giảng
CREATE TABLE `bai_giang` (
    `id_bai_giang` INT AUTO_INCREMENT PRIMARY KEY,
    `id_chuong` INT NOT NULL,
    `tieu_de` VARCHAR(300) NOT NULL,
    `mo_ta` TEXT,
    `loai_bai_giang` ENUM('video', 'document', 'link') NOT NULL DEFAULT 'video',
    `duong_dan_file` VARCHAR(500) COMMENT 'Đường dẫn video/file hoặc URL link',
    `thoi_luong_video` INT NULL COMMENT 'Thời lượng video tính bằng giây',
    `kich_thuoc_file` BIGINT NULL COMMENT 'Kích thước file tính bằng byte',
    `thu_tu_hien_thi` INT DEFAULT 1,
    `ngay_mo` TIMESTAMP NULL COMMENT 'Thời gian mở bài giảng',
    `ngay_dong` TIMESTAMP NULL COMMENT 'Thời gian đóng bài giảng',
    `co_bat_buoc` BOOLEAN DEFAULT FALSE COMMENT 'Bài giảng bắt buộc phải xem',
    `trang_thai` ENUM('hoat_dong', 'an', 'tam_khoa') DEFAULT 'hoat_dong',
    `luot_xem` INT DEFAULT 0,
    `ngay_tao` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    `ngay_cap_nhat` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (`id_chuong`) REFERENCES `chuong_hoc`(`id_chuong`) ON DELETE CASCADE,
    INDEX `idx_chuong_thu_tu` (`id_chuong`, `thu_tu_hien_thi`),
    INDEX `idx_trang_thai` (`trang_thai`)
) ENGINE=InnoDB COMMENT='Bài giảng (video, tài liệu, link)';

-- Bảng tiến độ xem bài giảng
CREATE TABLE `tien_do_xem` (
    `id_tien_do` INT AUTO_INCREMENT PRIMARY KEY,
    `id_sinh_vien` INT NOT NULL,
    `id_bai_giang` INT NOT NULL,
    `thoi_gian_xem` INT DEFAULT 0 COMMENT 'Thời gian đã xem (giây)',
    `ty_le_hoan_thanh` DECIMAL(5,2) DEFAULT 0.00 COMMENT 'Tỷ lệ % hoàn thành',
    `da_hoan_thanh` BOOLEAN DEFAULT FALSE COMMENT 'Đã xem >= 80%',
    `lan_xem_dau` TIMESTAMP NULL COMMENT 'Lần đầu tiên xem',
    `lan_xem_cuoi` TIMESTAMP NULL COMMENT 'Lần cuối xem',
    `so_lan_xem` INT DEFAULT 0,
    `ngay_cap_nhat` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (`id_sinh_vien`) REFERENCES `nguoi_dung`(`id_nguoi_dung`) ON DELETE CASCADE,
    FOREIGN KEY (`id_bai_giang`) REFERENCES `bai_giang`(`id_bai_giang`) ON DELETE CASCADE,
    UNIQUE KEY `unique_sinh_vien_bai_giang` (`id_sinh_vien`, `id_bai_giang`),
    INDEX `idx_hoan_thanh` (`da_hoan_thanh`),
    INDEX `idx_ty_le` (`ty_le_hoan_thanh`)
) ENGINE=InnoDB COMMENT='Theo dõi tiến độ xem bài giảng';

-- =============================================
-- BƯỚC 3: QUẢN LÝ BÀI TẬP
-- =============================================

-- Bảng bài tập
CREATE TABLE `bai_tap` (
    `id_bai_tap` INT AUTO_INCREMENT PRIMARY KEY,
    `id_lop_hoc` INT NOT NULL,
    `id_chuong` INT NULL COMMENT 'Thuộc chương nào (có thể null)',
    `tieu_de` VARCHAR(300) NOT NULL,
    `mo_ta` TEXT,
    `huong_dan` TEXT COMMENT 'Hướng dẫn làm bài',
    `loai_nop_bai` ENUM('text', 'file', 'text_va_file') DEFAULT 'text',
    `dinh_dang_file_cho_phep` VARCHAR(200) COMMENT 'pdf,doc,docx,txt (cách nhau bởi dấu phẩy)',
    `kich_thuoc_file_toi_da` INT DEFAULT 10 COMMENT 'MB',
    `diem_toi_da` DECIMAL(4,2) DEFAULT 10.00,
    `trong_so` DECIMAL(3,2) DEFAULT 1.00 COMMENT 'Trọng số trong tổng điểm môn',
    `han_nop` TIMESTAMP NOT NULL,
    `cho_nop_tre` BOOLEAN DEFAULT FALSE,
    `giam_diem_nop_tre` DECIMAL(3,2) DEFAULT 0.50 COMMENT 'Điểm trừ mỗi ngày nộp trễ',
    `hien_thi_dap_an` BOOLEAN DEFAULT FALSE,
    `thoi_gian_hien_thi_dap_an` TIMESTAMP NULL,
    `dap_an` TEXT COMMENT 'Đáp án hoặc lời giải',
    `trang_thai` ENUM('nhap', 'da_giao', 'da_dong', 'huy') DEFAULT 'nhap',
    `ngay_tao` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    `ngay_cap_nhat` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (`id_lop_hoc`) REFERENCES `lop_hoc`(`id_lop_hoc`) ON DELETE CASCADE,
    FOREIGN KEY (`id_chuong`) REFERENCES `chuong_hoc`(`id_chuong`) ON DELETE SET NULL,
    INDEX `idx_lop_han_nop` (`id_lop_hoc`, `han_nop`),
    INDEX `idx_trang_thai` (`trang_thai`)
) ENGINE=InnoDB COMMENT='Bài tập từ giảng viên';

-- Bảng nộp bài tập
CREATE TABLE `nop_bai_tap` (
    `id_nop_bai` INT AUTO_INCREMENT PRIMARY KEY,
    `id_bai_tap` INT NOT NULL,
    `id_sinh_vien` INT NOT NULL,
    `noi_dung_text` TEXT COMMENT 'Nội dung bài làm dạng text',
    `duong_dan_file` VARCHAR(500) COMMENT 'Đường dẫn file nộp',
    `ten_file_goc` VARCHAR(255) COMMENT 'Tên file gốc khi upload',
    `kich_thuoc_file` BIGINT COMMENT 'Kích thước file (byte)',
    `link_tham_khao` TEXT COMMENT 'Link tham khảo nếu có',
    `ngay_nop` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    `nop_tre` BOOLEAN DEFAULT FALSE,
    `so_ngay_tre` INT DEFAULT 0,
    `diem` DECIMAL(4,2) NULL COMMENT 'Điểm được chấm',
    `nhan_xet` TEXT COMMENT 'Nhận xét từ giảng viên',
    `trang_thai` ENUM('da_nop', 'dang_cham', 'da_cham', 'can_sua') DEFAULT 'da_nop',
    `ngay_cham` TIMESTAMP NULL,
    `id_giang_vien_cham` INT NULL COMMENT 'Giảng viên chấm bài',
    FOREIGN KEY (`id_bai_tap`) REFERENCES `bai_tap`(`id_bai_tap`) ON DELETE CASCADE,
    FOREIGN KEY (`id_sinh_vien`) REFERENCES `nguoi_dung`(`id_nguoi_dung`) ON DELETE CASCADE,
    FOREIGN KEY (`id_giang_vien_cham`) REFERENCES `nguoi_dung`(`id_nguoi_dung`) ON DELETE SET NULL,
    UNIQUE KEY `unique_bai_tap_sinh_vien` (`id_bai_tap`, `id_sinh_vien`),
    INDEX `idx_trang_thai_cham` (`trang_thai`),
    INDEX `idx_ngay_nop` (`ngay_nop`)
) ENGINE=InnoDB COMMENT='Bài nộp của sinh viên';

-- =============================================
-- BƯỚC 4: QUẢN LÝ BÀI KIỂM TRA
-- =============================================

-- Bảng bài kiểm tra
CREATE TABLE `bai_kiem_tra` (
    `id_bai_kiem_tra` INT AUTO_INCREMENT PRIMARY KEY,
    `id_lop_hoc` INT NOT NULL,
    `tieu_de` VARCHAR(300) NOT NULL,
    `mo_ta` TEXT,
    `huong_dan` TEXT,
    `thoi_gian_lam_bai` INT NOT NULL COMMENT 'Thời gian làm bài (phút)',
    `so_lan_lam_toi_da` INT DEFAULT 1,
    `diem_toi_da` DECIMAL(4,2) DEFAULT 10.00,
    `trong_so` DECIMAL(3,2) DEFAULT 1.00 COMMENT 'Trọng số trong tổng điểm môn',
    `thoi_gian_bat_dau` TIMESTAMP NULL,
    `thoi_gian_ket_thuc` TIMESTAMP NULL,
    `tron_cau_hoi` BOOLEAN DEFAULT TRUE COMMENT 'Trộn thứ tự câu hỏi',
    `tron_dap_an` BOOLEAN DEFAULT TRUE COMMENT 'Trộn thứ tự đáp án',
    `khoa_tab` BOOLEAN DEFAULT TRUE COMMENT 'Chống gian lận bằng cách khóa tab',
    `canh_bao_thoat_tab` BOOLEAN DEFAULT TRUE,
    `hien_thi_diem_ngay` BOOLEAN DEFAULT TRUE,
    `hien_thi_dap_an` BOOLEAN DEFAULT FALSE,
    `thoi_gian_hien_thi_dap_an` TIMESTAMP NULL,
    `mat_khau_bai_thi` VARCHAR(50) NULL COMMENT 'Mật khẩu để vào thi (nếu có)',
    `trang_thai` ENUM('nhap', 'da_mo', 'da_dong', 'huy') DEFAULT 'nhap',
    `ngay_tao` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    `ngay_cap_nhat` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (`id_lop_hoc`) REFERENCES `lop_hoc`(`id_lop_hoc`) ON DELETE CASCADE,
    INDEX `idx_lop_thoi_gian` (`id_lop_hoc`, `thoi_gian_bat_dau`),
    INDEX `idx_trang_thai` (`trang_thai`)
) ENGINE=InnoDB COMMENT='Bài kiểm tra từ giảng viên';

-- Bảng câu hỏi
CREATE TABLE `cau_hoi` (
    `id_cau_hoi` INT AUTO_INCREMENT PRIMARY KEY,
    `id_bai_kiem_tra` INT NOT NULL,
    `loai_cau_hoi` ENUM('trac_nghiem', 'tu_luan', 'dien_khuyet', 'ghep_doi', 'keo_tha') NOT NULL,
    `noi_dung_cau_hoi` TEXT NOT NULL,
    `hinh_anh` VARCHAR(500) NULL COMMENT 'Đường dẫn hình ảnh đính kèm',
    `diem_cau_hoi` DECIMAL(4,2) DEFAULT 1.00,
    `thu_tu_hien_thi` INT DEFAULT 1,
    `bat_buoc` BOOLEAN DEFAULT TRUE,
    `giai_thich` TEXT COMMENT 'Giải thích đáp án',
    `trang_thai` ENUM('hoat_dong', 'an') DEFAULT 'hoat_dong',
    `ngay_tao` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    `ngay_cap_nhat` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (`id_bai_kiem_tra`) REFERENCES `bai_kiem_tra`(`id_bai_kiem_tra`) ON DELETE CASCADE,
    INDEX `idx_bai_kiem_tra_thu_tu` (`id_bai_kiem_tra`, `thu_tu_hien_thi`),
    INDEX `idx_loai_cau_hoi` (`loai_cau_hoi`)
) ENGINE=InnoDB COMMENT='Câu hỏi trong bài kiểm tra';

-- Bảng đáp án (cho trắc nghiệm, ghép đôi, etc.)
CREATE TABLE `dap_an` (
    `id_dap_an` INT AUTO_INCREMENT PRIMARY KEY,
    `id_cau_hoi` INT NOT NULL,
    `noi_dung_dap_an` TEXT NOT NULL,
    `hinh_anh` VARCHAR(500) NULL,
    `la_dap_an_dung` BOOLEAN DEFAULT FALSE,
    `thu_tu_hien_thi` INT DEFAULT 1,
    `diem_dap_an` DECIMAL(4,2) DEFAULT 0.00 COMMENT 'Điểm của đáp án này (cho câu nhiều đáp án)',
    `ngay_tao` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (`id_cau_hoi`) REFERENCES `cau_hoi`(`id_cau_hoi`) ON DELETE CASCADE,
    INDEX `idx_cau_hoi` (`id_cau_hoi`),
    INDEX `idx_dap_an_dung` (`la_dap_an_dung`)
) ENGINE=InnoDB COMMENT='Đáp án cho các câu hỏi';

-- Bảng lịch sử làm bài
CREATE TABLE `lich_su_lam_bai` (
    `id_lich_su` INT AUTO_INCREMENT PRIMARY KEY,
    `id_bai_kiem_tra` INT NOT NULL,
    `id_sinh_vien` INT NOT NULL,
    `lan_lam_thu` INT NOT NULL DEFAULT 1,
    `thoi_gian_bat_dau` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    `thoi_gian_ket_thuc` TIMESTAMP NULL,
    `thoi_gian_lam_bai` INT NULL COMMENT 'Thời gian thực tế làm bài (giây)',
    `diem_dat_duoc` DECIMAL(4,2) NULL,
    `tong_cau_hoi` INT NOT NULL,
    `so_cau_dung` INT DEFAULT 0,
    `so_cau_sai` INT DEFAULT 0,
    `so_cau_chua_lam` INT DEFAULT 0,
    `trang_thai` ENUM('dang_lam', 'da_nop', 'qua_han', 'bi_huy') DEFAULT 'dang_lam',
    `so_lan_thoat_tab` INT DEFAULT 0 COMMENT 'Số lần thoát tab (chống gian lận)',
    `dia_chi_ip` VARCHAR(45) COMMENT 'IP address khi làm bài',
    `thong_tin_trinh_duyet` TEXT COMMENT 'User agent string',
    `ngay_cham` TIMESTAMP NULL,
    FOREIGN KEY (`id_bai_kiem_tra`) REFERENCES `bai_kiem_tra`(`id_bai_kiem_tra`) ON DELETE CASCADE,
    FOREIGN KEY (`id_sinh_vien`) REFERENCES `nguoi_dung`(`id_nguoi_dung`) ON DELETE CASCADE,
    INDEX `idx_bai_kiem_tra_sinh_vien` (`id_bai_kiem_tra`, `id_sinh_vien`),
    INDEX `idx_trang_thai` (`trang_thai`)
) ENGINE=InnoDB COMMENT='Lịch sử các lần làm bài kiểm tra';

-- Bảng chi tiết câu trả lời
CREATE TABLE `chi_tiet_tra_loi` (
    `id_tra_loi` INT AUTO_INCREMENT PRIMARY KEY,
    `id_lich_su` INT NOT NULL,
    `id_cau_hoi` INT NOT NULL,
    `id_dap_an` INT NULL COMMENT 'Dành cho trắc nghiệm, ghép đôi',
    `noi_dung_tra_loi` TEXT NULL COMMENT 'Dành cho tự luận, điền khuyết',
    `diem_dat_duoc` DECIMAL(4,2) DEFAULT 0.00,
    `la_dap_an_dung` BOOLEAN DEFAULT FALSE,
    `thoi_gian_tra_loi` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    `nhan_xet_giang_vien` TEXT COMMENT 'Nhận xét cho câu tự luận',
    FOREIGN KEY (`id_lich_su`) REFERENCES `lich_su_lam_bai`(`id_lich_su`) ON DELETE CASCADE,
    FOREIGN KEY (`id_cau_hoi`) REFERENCES `cau_hoi`(`id_cau_hoi`) ON DELETE CASCADE,
    FOREIGN KEY (`id_dap_an`) REFERENCES `dap_an`(`id_dap_an`) ON DELETE SET NULL,
    UNIQUE KEY `unique_lich_su_cau_hoi` (`id_lich_su`, `id_cau_hoi`),
    INDEX `idx_dap_an_dung` (`la_dap_an_dung`)
) ENGINE=InnoDB COMMENT='Chi tiết trả lời từng câu hỏi';

-- =============================================
-- BƯỚC 5: QUẢN LÝ THÔNG BÁO VÀ TÀI LIỆU
-- =============================================

-- Bảng thông báo
CREATE TABLE `thong_bao` (
    `id_thong_bao` INT AUTO_INCREMENT PRIMARY KEY,
    `id_nguoi_gui` INT NOT NULL COMMENT 'Người gửi (giảng viên hoặc hệ thống)',
    `id_lop_hoc` INT NULL COMMENT 'Gửi cho lớp cụ thể (null = thông báo hệ thống)',
    `loai_thong_bao` ENUM('he_thong', 'giang_vien', 'nhac_lich', 'ket_qua') NOT NULL,
    `tieu_de` VARCHAR(300) NOT NULL,
    `noi_dung` TEXT NOT NULL,
    `muc_do_uu_tien` ENUM('thap', 'trung_binh', 'cao', 'khan_cap') DEFAULT 'trung_binh',
    `co_gui_email` BOOLEAN DEFAULT FALSE,
    `thoi_gian_gui` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    `trang_thai` ENUM('nhap', 'da_gui', 'da_huy') DEFAULT 'da_gui',
    `ngay_het_han` TIMESTAMP NULL COMMENT 'Thông báo tự động xóa sau 6 tháng',
    FOREIGN KEY (`id_nguoi_gui`) REFERENCES `nguoi_dung`(`id_nguoi_dung`) ON DELETE CASCADE,
    FOREIGN KEY (`id_lop_hoc`) REFERENCES `lop_hoc`(`id_lop_hoc`) ON DELETE CASCADE,
    INDEX `idx_lop_thoi_gian` (`id_lop_hoc`, `thoi_gian_gui`),
    INDEX `idx_loai_uu_tien` (`loai_thong_bao`, `muc_do_uu_tien`),
    INDEX `idx_het_han` (`ngay_het_han`)
) ENGINE=InnoDB COMMENT='Thông báo từ giảng viên và hệ thống';

-- Bảng trạng thái đọc thông báo
CREATE TABLE `trang_thai_doc_thong_bao` (
    `id_trang_thai` INT AUTO_INCREMENT PRIMARY KEY,
    `id_thong_bao` INT NOT NULL,
    `id_nguoi_nhan` INT NOT NULL,
    `da_doc` BOOLEAN DEFAULT FALSE,
    `thoi_gian_doc` TIMESTAMP NULL,
    `da_xem_chi_tiet` BOOLEAN DEFAULT FALSE,
    `ngay_tao` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (`id_thong_bao`) REFERENCES `thong_bao`(`id_thong_bao`) ON DELETE CASCADE,
    FOREIGN KEY (`id_nguoi_nhan`) REFERENCES `nguoi_dung`(`id_nguoi_dung`) ON DELETE CASCADE,
    UNIQUE KEY `unique_thong_bao_nguoi_nhan` (`id_thong_bao`, `id_nguoi_nhan`),
    INDEX `idx_da_doc` (`da_doc`),
    INDEX `idx_nguoi_nhan` (`id_nguoi_nhan`)
) ENGINE=InnoDB COMMENT='Trạng thái đọc thông báo của từng người';

-- Bảng tài liệu học tập
CREATE TABLE `tai_lieu` (
    `id_tai_lieu` INT AUTO_INCREMENT PRIMARY KEY,
    `id_lop_hoc` INT NOT NULL,
    `id_chuong` INT NULL COMMENT 'Thuộc chương cụ thể (có thể null)',
    `loai_tai_lieu` ENUM('slide_giang_day', 'tai_lieu_tham_khao', 'tai_lieu_on_tap', 'de_cuong', 'khac') NOT NULL,
    `tieu_de` VARCHAR(300) NOT NULL,
    `mo_ta` TEXT,
    `duong_dan_file` VARCHAR(500) COMMENT 'Đường dẫn file hoặc URL',
    `ten_file_goc` VARCHAR(255),
    `kich_thuoc_file` BIGINT COMMENT 'Kích thước file (byte)',
    `dinh_dang_file` VARCHAR(10) COMMENT 'pdf, doc, docx, ppt, etc.',
    `tac_gia` VARCHAR(200) NULL,
    `nam_xuat_ban` YEAR NULL,
    `tu_khoa` TEXT COMMENT 'Từ khóa tìm kiếm, cách nhau bởi dấu phẩy',
    `luot_tai` INT DEFAULT 0,
    `thu_tu_hien_thi` INT DEFAULT 1,
    `trang_thai` ENUM('hoat_dong', 'an', 'tam_khoa') DEFAULT 'hoat_dong',
    `ngay_tao` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    `ngay_cap_nhat` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (`id_lop_hoc`) REFERENCES `lop_hoc`(`id_lop_hoc`) ON DELETE CASCADE,
    FOREIGN KEY (`id_chuong`) REFERENCES `chuong_hoc`(`id_chuong`) ON DELETE SET NULL,
    INDEX `idx_lop_loai` (`id_lop_hoc`, `loai_tai_lieu`),
    INDEX `idx_chuong` (`id_chuong`),
    FULLTEXT(`tieu_de`, `mo_ta`, `tu_khoa`)
) ENGINE=InnoDB COMMENT='Tài liệu học tập';

-- Bảng nhật ký hoạt động
CREATE TABLE `nhat_ky_hoat_dong` (
    `id_nhat_ky` INT AUTO_INCREMENT PRIMARY KEY,
    `id_nguoi_dung` INT NOT NULL,
    `loai_hoat_dong` ENUM('dang_nhap', 'dang_xuat', 'xem_bai_giang', 'nop_bai_tap', 'lam_kiem_tra', 'tai_tai_lieu', 'gui_thong_bao') NOT NULL,
    `mo_ta_hoat_dong` TEXT,
    `id_doi_tuong` INT NULL COMMENT 'ID của đối tượng liên quan (bài giảng, bài tập, etc.)',
    `loai_doi_tuong` VARCHAR(50) NULL COMMENT 'Loại đối tượng (bai_giang, bai_tap, bai_kiem_tra, etc.)',
    `dia_chi_ip` VARCHAR(45),
    `thong_tin_trinh_duyet` TEXT,
    `thoi_gian` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (`id_nguoi_dung`) REFERENCES `nguoi_dung`(`id_nguoi_dung`) ON DELETE CASCADE,
    INDEX `idx_nguoi_dung_thoi_gian` (`id_nguoi_dung`, `thoi_gian`),
    INDEX `idx_loai_hoat_dong` (`loai_hoat_dong`),
    INDEX `idx_thoi_gian` (`thoi_gian`)
) ENGINE=InnoDB COMMENT='Nhật ký hoạt động của người dùng';

-- =============================================
-- BẢO MẬT VÀ PHỤC HỒI MẬT KHẨU
-- =============================================

-- Bảng token đặt lại mật khẩu
CREATE TABLE `token_dat_lai_mat_khau` (
    `id_token` INT AUTO_INCREMENT PRIMARY KEY,
    `id_nguoi_dung` INT NOT NULL,
    `token` VARCHAR(255) NOT NULL UNIQUE,
    `ngay_tao` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    `ngay_het_han` TIMESTAMP NULL,
    `da_su_dung` BOOLEAN DEFAULT FALSE,
    FOREIGN KEY (`id_nguoi_dung`) REFERENCES `nguoi_dung`(`id_nguoi_dung`) ON DELETE CASCADE,
    INDEX `idx_token` (`token`),
    INDEX `idx_het_han` (`ngay_het_han`)
) ENGINE=InnoDB COMMENT='Token để đặt lại mật khẩu';

-- =============================================
-- CẤU HÌNH HỆ THỐNG
-- =============================================

-- Bảng cấu hình hệ thống
CREATE TABLE `cau_hinh_he_thong` (
    `id_cau_hinh` INT AUTO_INCREMENT PRIMARY KEY,
    `ten_cau_hinh` VARCHAR(100) NOT NULL UNIQUE,
    `gia_tri` TEXT NOT NULL,
    `mo_ta` TEXT,
    `loai_du_lieu` ENUM('string', 'number', 'boolean', 'json') DEFAULT 'string',
    `ngay_cap_nhat` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB COMMENT='Cấu hình toàn hệ thống';

-- Insert dữ liệu cấu hình mặc định
INSERT INTO `cau_hinh_he_thong` (`ten_cau_hinh`, `gia_tri`, `mo_ta`, `loai_du_lieu`) VALUES
('ten_he_thong', 'Hệ thống Quản lý Học tập', 'Tên hiển thị của hệ thống', 'string'),
('email_he_thong', 'admin@hethong.edu.vn', 'Email gửi thông báo tự động', 'string'),
('kich_thuoc_file_toi_da', '31457280', 'Kích thước file upload tối đa (30MB)', 'number'),
('thoi_gian_luu_thong_bao', '180', 'Số ngày lưu thông báo (6 tháng)', 'number'),
('ty_le_hoan_thanh_bai_giang', '80', 'Tỷ lệ % coi như đã hoàn thành bài giảng', 'number');

-- =============================================
-- CÁC VIEW HỮU ÍCH CHO BÁO CÁO VÀ THỐNG KÊ
-- =============================================

-- View: Thống kê tiến độ học tập theo lớp
CREATE VIEW `view_thong_ke_lop_hoc` AS
SELECT 
    lh.id_lop_hoc,
    lh.ten_lop_hoc,
    mh.ten_mon_hoc,
    nd_gv.ho_ten AS ten_giang_vien,
    COUNT(DISTINCT dkl.id_sinh_vien) AS so_sinh_vien,
    COUNT(DISTINCT bg.id_bai_giang) AS tong_bai_giang,
    COUNT(DISTINCT bt.id_bai_tap) AS tong_bai_tap,
    COUNT(DISTINCT bkt.id_bai_kiem_tra) AS tong_bai_kiem_tra,
    lh.trang_thai AS trang_thai_lop
FROM lop_hoc lh
JOIN mon_hoc mh ON lh.id_mon_hoc = mh.id_mon_hoc
JOIN nguoi_dung nd_gv ON lh.id_giang_vien = nd_gv.id_nguoi_dung
LEFT JOIN dang_ky_lop dkl ON lh.id_lop_hoc = dkl.id_lop_hoc
LEFT JOIN chuong_hoc ch ON lh.id_lop_hoc = ch.id_lop_hoc
LEFT JOIN bai_giang bg ON ch.id_chuong = bg.id_chuong
LEFT JOIN bai_tap bt ON lh.id_lop_hoc = bt.id_lop_hoc
LEFT JOIN bai_kiem_tra bkt ON lh.id_lop_hoc = bkt.id_lop_hoc
GROUP BY lh.id_lop_hoc;

-- View: Tiến độ cá nhân sinh viên
CREATE VIEW `view_tien_do_sinh_vien` AS
SELECT 
    nd.id_nguoi_dung,
    nd.ho_ten,
    lh.id_lop_hoc,
    lh.ten_lop_hoc,
    COUNT(DISTINCT bg.id_bai_giang) AS tong_bai_giang,
    COUNT(DISTINCT CASE WHEN tdx.da_hoan_thanh = TRUE THEN bg.id_bai_giang END) AS bai_giang_da_xem,
    ROUND(COUNT(DISTINCT CASE WHEN tdx.da_hoan_thanh = TRUE THEN bg.id_bai_giang END) * 100.0 / NULLIF(COUNT(DISTINCT bg.id_bai_giang), 0), 2) AS ty_le_hoan_thanh_bai_giang,
    COUNT(DISTINCT bt.id_bai_tap) AS tong_bai_tap,
    COUNT(DISTINCT nbt.id_bai_tap) AS bai_tap_da_nop,
    AVG(nbt.diem) AS diem_trung_binh_bai_tap,
    COUNT(DISTINCT bkt.id_bai_kiem_tra) AS tong_bai_kiem_tra,
    COUNT(DISTINCT lslb.id_bai_kiem_tra) AS bai_kiem_tra_da_lam,
    AVG(lslb.diem_dat_duoc) AS diem_trung_binh_kiem_tra
FROM nguoi_dung nd
JOIN dang_ky_lop dkl ON nd.id_nguoi_dung = dkl.id_sinh_vien
JOIN lop_hoc lh ON dkl.id_lop_hoc = lh.id_lop_hoc
LEFT JOIN chuong_hoc ch ON lh.id_lop_hoc = ch.id_lop_hoc
LEFT JOIN bai_giang bg ON ch.id_chuong = bg.id_chuong
LEFT JOIN tien_do_xem tdx ON nd.id_nguoi_dung = tdx.id_sinh_vien AND bg.id_bai_giang = tdx.id_bai_giang
LEFT JOIN bai_tap bt ON lh.id_lop_hoc = bt.id_lop_hoc
LEFT JOIN nop_bai_tap nbt ON bt.id_bai_tap = nbt.id_bai_tap AND nd.id_nguoi_dung = nbt.id_sinh_vien
LEFT JOIN bai_kiem_tra bkt ON lh.id_lop_hoc = bkt.id_lop_hoc
LEFT JOIN lich_su_lam_bai lslb ON bkt.id_bai_kiem_tra = lslb.id_bai_kiem_tra AND nd.id_nguoi_dung = lslb.id_sinh_vien AND lslb.trang_thai = 'da_nop'
WHERE nd.id_vai_tro = (SELECT id_vai_tro FROM vai_tro WHERE ten_vai_tro = 'sinh_vien')
GROUP BY nd.id_nguoi_dung, lh.id_lop_hoc;

-- =============================================
-- CÁC TRIGGER TỰ ĐỘNG HÓA
-- =============================================

DELIMITER $$

-- Trigger: Tự động cập nhật số lượt xem bài giảng
CREATE TRIGGER `trigger_cap_nhat_luot_xem` 
AFTER INSERT ON `tien_do_xem`
FOR EACH ROW
BEGIN
    UPDATE bai_giang 
    SET luot_xem = luot_xem + 1
    WHERE id_bai_giang = NEW.id_bai_giang;
END$$

-- Trigger: Tự động cập nhật trạng thái hoàn thành bài giảng
CREATE TRIGGER `trigger_cap_nhat_hoan_thanh_bai_giang`
BEFORE UPDATE ON `tien_do_xem`
FOR EACH ROW
BEGIN
    DECLARE ty_le_toi_thieu DECIMAL(5,2);
    
    -- Lấy tỷ lệ hoàn thành từ cấu hình
    SELECT CAST(gia_tri AS DECIMAL(5,2)) INTO ty_le_toi_thieu 
    FROM cau_hinh_he_thong 
    WHERE ten_cau_hinh = 'ty_le_hoan_thanh_bai_giang';
    
    -- Cập nhật trạng thái hoàn thành
    IF NEW.ty_le_hoan_thanh >= ty_le_toi_thieu THEN
        SET NEW.da_hoan_thanh = TRUE;
    ELSE
        SET NEW.da_hoan_thanh = FALSE;
    END IF;
END$$

-- Trigger: Tự động tạo thông báo trạng thái đọc khi có thông báo mới
CREATE TRIGGER `trigger_tao_trang_thai_doc_thong_bao`
AFTER INSERT ON `thong_bao`
FOR EACH ROW
BEGIN
    -- Nếu là thông báo cho lớp cụ thể
    IF NEW.id_lop_hoc IS NOT NULL THEN
        INSERT INTO trang_thai_doc_thong_bao (id_thong_bao, id_nguoi_nhan)
        SELECT NEW.id_thong_bao, dkl.id_sinh_vien
        FROM dang_ky_lop dkl
        WHERE dkl.id_lop_hoc = NEW.id_lop_hoc 
        AND dkl.trang_thai = 'dang_hoc';
    END IF;
END$$

-- Trigger: Tự động tính điểm và số câu đúng/sai khi hoàn thành bài kiểm tra
CREATE TRIGGER `trigger_tinh_diem_kiem_tra`
BEFORE UPDATE ON `lich_su_lam_bai`
FOR EACH ROW
BEGIN
    DECLARE tong_diem DECIMAL(4,2) DEFAULT 0;
    DECLARE so_dung INT DEFAULT 0;
    DECLARE so_sai INT DEFAULT 0;
    DECLARE tong_cau INT DEFAULT 0;
    
    -- Chỉ tính khi chuyển trạng thái sang 'da_nop'
    IF NEW.trang_thai = 'da_nop' AND OLD.trang_thai != 'da_nop' THEN
        -- Tính tổng số câu hỏi
        SELECT COUNT(*) INTO tong_cau
        FROM cau_hoi
        WHERE id_bai_kiem_tra = NEW.id_bai_kiem_tra;
        
        -- Tính điểm và số câu đúng/sai
        SELECT 
            COALESCE(SUM(ctl.diem_dat_duoc), 0),
            COUNT(CASE WHEN ctl.la_dap_an_dung = TRUE THEN 1 END),
            COUNT(CASE WHEN ctl.la_dap_an_dung = FALSE THEN 1 END)
        INTO tong_diem, so_dung, so_sai
        FROM chi_tiet_tra_loi ctl
        WHERE ctl.id_lich_su = NEW.id_lich_su;
        
        -- Cập nhật kết quả
        SET NEW.diem_dat_duoc = tong_diem;
        SET NEW.so_cau_dung = so_dung;
        SET NEW.so_cau_sai = so_sai;
        SET NEW.so_cau_chua_lam = tong_cau - so_dung - so_sai;
        SET NEW.tong_cau_hoi = tong_cau;
        SET NEW.thoi_gian_ket_thuc = CURRENT_TIMESTAMP;
        
        -- Tính thời gian làm bài thực tế
        SET NEW.thoi_gian_lam_bai = TIMESTAMPDIFF(SECOND, NEW.thoi_gian_bat_dau, NEW.thoi_gian_ket_thuc);
    END IF;
END$$

-- Trigger: Tự động xóa thông báo cũ hơn 6 tháng
CREATE EVENT IF NOT EXISTS `event_xoa_thong_bao_cu`
ON SCHEDULE EVERY 1 DAY
DO
BEGIN
    DELETE FROM thong_bao 
    WHERE ngay_het_han < NOW() 
    AND ngay_het_han IS NOT NULL;
END$$

DELIMITER ;

-- =============================================
-- HOÀN TẤT THIẾT KẾ DATABASE
-- =============================================

-- Bật event scheduler
SET GLOBAL event_scheduler = ON;

-- Thông báo hoàn tất
SELECT 'Database đã được tạo thành công!' AS thong_bao,
       'Gồm 20+ bảng với đầy đủ chức năng quản lý học tập' AS mo_ta,
       'Sử dụng charset utf8mb4 hỗ trợ tiếng Việt hoàn hảo' AS luu_y;