# Hệ Thống Quản Lý Học Tập (Learning Management System - LMS)

## 📋 Giới Thiệu
Hệ thống quản lý học tập được thiết kế để hỗ trợ giảng viên có thể upload bài giảng và giao bài tập cho sinh viên. Dự án sử dụng công nghệ web truyền thống với PHP và database để tạo ra một platform học tập hiệu quả.

## 🛠️ Công Nghệ Sử Dụng
- **Frontend**: HTML, CSS, JavaScript
- **Backend**: PHP
- **Database**: MySQL (phpMyAdmin) / SQL Server
- **Mô hình**: MVC Pattern
- **Charset**: UTF-8 (hỗ trợ tiếng Việt đầy đủ)

## 📊 Quy Mô Dự Án
- Thiết kế cho demo với quy mô dưới 30 người dùng
- Bao gồm đầy đủ tính năng quản lý học tập cơ bản
- Tối ưu hóa hiệu suất cho môi trường giáo dục nhỏ

## 🗄️ Cơ Sở Dữ Liệu

### Cấu Trúc Database
Dự án bao gồm 2 phiên bản database:

#### 📁 MySQL Version (phpMyAdmin)
- **File**: `database/learning_management_system.sql`
- Engine: InnoDB
- Charset: utf8mb4_unicode_ci
- Bao gồm đầy đủ: 20+ bảng, triggers, views, stored procedures

#### 📁 SQL Server Version (6 bước riêng biệt)
1. **Step 1**: `sqlserver_step1_basic_tables.sql` - Các bảng cơ bản
2. **Step 2**: `sqlserver_step2_lectures.sql` - Quản lý bài giảng  
3. **Step 3**: `sqlserver_step3_assignments.sql` - Quản lý bài tập
4. **Step 4**: `sqlserver_step4_exams.sql` - Quản lý bài kiểm tra
5. **Step 5**: `sqlserver_step5_notifications_documents.sql` - Thông báo & tài liệu
6. **Step 6**: `sqlserver_step6_final_config.sql` - Cấu hình hệ thống

### Các Bảng Chính
- **Quản lý người dùng**: `nguoi_dung`, `vai_tro`, `dang_ky_lop`
- **Quản lý môn học**: `mon_hoc`, `lop_hoc`, `chuong_hoc`
- **Quản lý bài giảng**: `bai_giang`, `tien_do_xem`
- **Quản lý bài tập**: `bai_tap`, `nop_bai_tap`
- **Quản lý kiểm tra**: `bai_kiem_tra`, `cau_hoi`, `dap_an`, `lich_su_lam_bai`
- **Thông báo**: `thong_bao`, `trang_thai_doc_thong_bao`
- **Tài liệu**: `tai_lieu`, `nhat_ky_hoat_dong`

## ✨ Tính Năng Chính

### 👨‍🏫 Dành cho Giảng Viên
- Upload và quản lý bài giảng (video, slide, tài liệu)
- Tạo và phân bổ bài tập cho sinh viên
- Tạo bài kiểm tra trắc nghiệm và tự luận
- Theo dõi tiến độ học tập của sinh viên
- Gửi thông báo đến lớp học
- Chấm điểm và nhận xét bài tập

### 👨‍🎓 Dành cho Sinh Viên  
- Xem bài giảng và theo dõi tiến độ
- Nộp bài tập trực tuyến
- Làm bài kiểm tra và xem kết quả
- Nhận thông báo từ giảng viên
- Tải xuống tài liệu học tập
- Xem lịch sử hoạt động

### 🔧 Quản Trị Hệ Thống
- Quản lý người dùng và phân quyền
- Cấu hình hệ thống
- Thống kê và báo cáo
- Quản lý dung lượng file upload
- Tự động xóa thông báo cũ

## 🚀 Cài Đặt

### Yêu Cầu Hệ Thống
- PHP 7.4+ 
- MySQL 5.7+ hoặc SQL Server 2016+
- Apache/Nginx Web Server
- phpMyAdmin (nếu dùng MySQL)

### Các Bước Cài Đặt

1. **Clone repository**:
```bash
git clone https://github.com/ThuHuong2299/LMS.git
cd LMS
```

2. **Cài đặt Database**:
   
   **Với MySQL**:
   - Import file `database/learning_management_system.sql` vào phpMyAdmin
   
   **Với SQL Server**:
   - Chạy tuần tự từ step 1 đến step 6:
   ```sql
   -- Chạy lần lượt các file:
   sqlserver_step1_basic_tables.sql
   sqlserver_step2_lectures.sql  
   sqlserver_step3_assignments.sql
   sqlserver_step4_exams.sql
   sqlserver_step5_notifications_documents.sql
   sqlserver_step6_final_config.sql
   ```

3. **Cấu hình kết nối database**:
   - Chỉnh sửa file `includes/config.php` (sẽ tạo sau)
   - Thiết lập thông số kết nối database

4. **Phân quyền thư mục**:
```bash
chmod 755 uploads/
chmod 644 *.php
```

## 📁 Cấu Trúc Thư Mục
```
LMS/
├── css/                    # Stylesheet files
├── js/                     # JavaScript files  
├── includes/               # PHP include files
├── uploads/                # File upload directory
├── database/               # Database scripts
│   ├── learning_management_system.sql
│   ├── sqlserver_step1_basic_tables.sql
│   ├── sqlserver_step2_lectures.sql
│   ├── sqlserver_step3_assignments.sql
│   ├── sqlserver_step4_exams.sql
│   ├── sqlserver_step5_notifications_documents.sql
│   └── sqlserver_step6_final_config.sql
└── README.md
```

## 📈 Thống Kê Database
- **Tổng bảng**: 20+ bảng chính
- **Triggers**: 10+ trigger tự động
- **Views**: 2 view báo cáo
- **Stored Procedures**: 3 procedure hữu ích
- **Indexes**: Tối ưu hóa truy vấn
- **Constraints**: Đầy đủ ràng buộc dữ liệu

## 🔒 Bảo Mật
- Mã hóa mật khẩu người dùng
- Token reset mật khẩu có thời hạn
- Ràng buộc phân quyền chặt chẽ
- Validation đầu vào
- SQL injection protection

## 🤝 Đóng Góp
Dự án được phát triển nhằm mục đích giáo dục và demo. Mọi đóng góp và góp ý đều được hoan nghênh!

## 📞 Liên Hệ
- **Developer**: ThuHuong2299
- **Repository**: https://github.com/ThuHuong2299/LMS

---
*Phát triển với ❤️ cho cộng đồng giáo dục Việt Nam*
