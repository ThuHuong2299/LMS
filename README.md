# Hệ Thống Quản Lý Học Tập (Learning Management System)

## Mô tả dự án
Hệ thống quản lý học tập web cho phép giảng viên tải lên bài giảng và giao bài tập cho sinh viên. Dự án được xây dựng bằng HTML, CSS, JavaScript, PHP và hỗ trợ cả MySQL và SQL Server.

## Tính năng chính
- 👨‍🏫 **Quản lý giảng viên**: Tạo lớp học, tải lên bài giảng, giao bài tập
- 👨‍🎓 **Quản lý sinh viên**: Xem bài giảng, nộp bài tập, làm bài kiểm tra
- 📚 **Quản lý nội dung**: Bài giảng, bài tập, bài kiểm tra, tài liệu
- 🔔 **Thông báo**: Hệ thống thông báo tự động
- 📊 **Báo cáo**: Theo dõi tiến độ học tập
- 🔐 **Bảo mật**: Phân quyền người dùng, đặt lại mật khẩu

## Công nghệ sử dụng
- **Frontend**: HTML5, CSS3, JavaScript
- **Backend**: PHP
- **Database**: MySQL (phpMyAdmin) / SQL Server
- **Charset**: UTF-8 hỗ trợ tiếng Việt

## Cấu trúc database
### MySQL Version (phpMyAdmin)
- File: `database/learning_management_system.sql`
- Charset: utf8mb4_unicode_ci
- Engine: InnoDB

### SQL Server Version
- Chia thành 6 bước để dễ kiểm soát lỗi:
  1. `sqlserver_step1_basic_tables.sql` - Bảng cơ bản
  2. `sqlserver_step2_lectures.sql` - Quản lý bài giảng  
  3. `sqlserver_step3_assignments.sql` - Quản lý bài tập
  4. `sqlserver_step4_exams.sql` - Quản lý bài kiểm tra
  5. `sqlserver_step5_notifications_documents.sql` - Thông báo và tài liệu
  6. `sqlserver_step6_final_config.sql` - Cấu hình cuối cùng

## Cài đặt
1. Clone repository này
2. Cấu hình database:
   - **MySQL**: Import file `database/learning_management_system.sql`
   - **SQL Server**: Chạy từng file step theo thứ tự 1-6
3. Cấu hình kết nối database trong `includes/database.php`
4. Chạy trên web server (Apache/Nginx + PHP)

## Yêu cầu hệ thống
- PHP 7.4+
- MySQL 5.7+ hoặc SQL Server 2016+
- Apache/Nginx
- Dung lượng: Tối ưu cho demo dưới 30 người dùng

## Tính năng database
- 20+ bảng với quan hệ hoàn chỉnh
- 10+ trigger tự động
- View và stored procedure tối ưu
- Index đầy đủ cho hiệu năng
- Ràng buộc dữ liệu chặt chẽ

## Tác giả
Dự án học tập - Hệ thống quản lý học tập web

## Giấy phép
MIT License - Sử dụng tự do cho mục đích học tập