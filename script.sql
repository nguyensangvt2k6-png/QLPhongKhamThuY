-- SCRIPT KHỞI TẠO MỚI - QL PHÒNG KHÁM THÚ Y
-- Nguồn: thú cưng(1).docx; giữ nguyên 6 bảng và dữ liệu mẫu.
-- Bản an toàn: không DROP DATABASE. Nếu đã có bảng, dừng lại.
-- Chạy trên SQL Server, không dùng file này để khôi phục hoặc nâng cấp DB đang dùng.
USE master;
GO
IF DB_ID(N'QLPhongKhamThuY') IS NULL
    EXEC(N'CREATE DATABASE QLPhongKhamThuY');
GO
USE QLPhongKhamThuY;
GO
SET XACT_ABORT ON;
BEGIN TRY
    IF DB_NAME() <> N'QLPhongKhamThuY'
        THROW 50001, N'Sai cơ sở dữ liệu. Dừng khởi tạo.', 1;
    IF EXISTS (SELECT 1 FROM sys.tables WHERE is_ms_shipped = 0)
        THROW 50002, N'Cơ sở dữ liệu đã có bảng. Không khởi tạo lại để bảo vệ dữ liệu.', 1;
    BEGIN TRANSACTION;

-- 2. Bảng Tài Khoản (Dùng cho Đăng nhập / Đăng ký / Phân quyền)
CREATE TABLE TaiKhoan (
    MaTK INT IDENTITY(1,1) PRIMARY KEY,
    TenDangNhap VARCHAR(50) NOT NULL UNIQUE,
    MatKhau VARCHAR(100) NOT NULL,
    HoTen NVARCHAR(100) NOT NULL,
    SDT VARCHAR(15),
    Quyen NVARCHAR(20) NOT NULL DEFAULT N'KhachHang' -- 'Admin' hoặc 'KhachHang'
);

-- 3. Bảng Thú Cưng (Của khách hàng)
CREATE TABLE ThuCung (
    MaThuCung INT IDENTITY(1,1) PRIMARY KEY,
    MaTK INT NOT NULL,
    TenThuCung NVARCHAR(100) NOT NULL,
    Loai NVARCHAR(50) NOT NULL,        -- Chó, Mèo, Khác...
    Giong NVARCHAR(100),               -- Poodle, Mèo Anh lông ngắn...
    CanNang FLOAT,
    FOREIGN KEY (MaTK) REFERENCES TaiKhoan(MaTK) ON DELETE CASCADE
);

-- 4. Bảng Chuyên Khoa (Mới bổ sung để quản lý khoa phòng bài bản)
CREATE TABLE ChuyenKhoa (
    MaKhoa INT IDENTITY(1,1) PRIMARY KEY,
    TenKhoa NVARCHAR(100) NOT NULL,
    MoTa NVARCHAR(300)
);

-- 5. Bảng Bác Sĩ (Liên kết khóa ngoại tới bảng Chuyên Khoa)
CREATE TABLE BacSi (
    MaBS INT IDENTITY(1,1) PRIMARY KEY,
    MaKhoa INT NOT NULL,
    TenBS NVARCHAR(100) NOT NULL,
    ChuyenMon NVARCHAR(150),
    SDT VARCHAR(15),
    HinhAnh VARCHAR(255),              -- Lưu đường dẫn/tên file ảnh trong thư mục Images
    FOREIGN KEY (MaKhoa) REFERENCES ChuyenKhoa(MaKhoa)
);

-- 6. Bảng Dịch Vụ
CREATE TABLE DichVu (
    MaDV INT IDENTITY(1,1) PRIMARY KEY,
    TenDV NVARCHAR(150) NOT NULL,
    DonGia DECIMAL(18, 0) NOT NULL,
    MoTa NVARCHAR(500)
);

-- 7. Bảng Lịch Hẹn (Bảng trung tâm nối các bảng trên)
CREATE TABLE LichHen (
    MaLichHen INT IDENTITY(1,1) PRIMARY KEY,
    MaTK INT NOT NULL,
    MaThuCung INT NOT NULL,
    MaBS INT NOT NULL,
    MaDV INT NOT NULL,
    NgayKham DATE NOT NULL,
    GioKham NVARCHAR(20) NOT NULL,     -- Ví dụ: '09:00', '14:30'
    TrangThai NVARCHAR(50) NOT NULL DEFAULT N'Chờ duyệt', -- 'Chờ duyệt', 'Đã xác nhận', 'Hoàn thành', 'Đã hủy'
    FOREIGN KEY (MaTK) REFERENCES TaiKhoan(MaTK),
    FOREIGN KEY (MaThuCung) REFERENCES ThuCung(MaThuCung),
    FOREIGN KEY (MaBS) REFERENCES BacSi(MaBS),
    FOREIGN KEY (MaDV) REFERENCES DichVu(MaDV)
);

-- =========================================================================
-- DỮ LIỆU MẪU (INSERT DATA)
-- =========================================================================

-- 1. Thêm Tài khoản (5 tài khoản: 1 Admin, 4 Khách hàng - Mật khẩu: 123456)
INSERT INTO TaiKhoan (TenDangNhap, MatKhau, HoTen, SDT, Quyen) VALUES
('admin', '123456', N'Quản Trị Viên', '0901234567', N'Admin'),
('khach1', '123456', N'Nguyễn Văn An', '0912345678', N'KhachHang'),
('khach2', '123456', N'Trần Thị Bình', '0987654321', N'KhachHang'),
('khach3', '123456', N'Lê Hoàng Phúc', '0909112233', N'KhachHang'),
('khach4', '123456', N'Phạm Ngọc Hân', '0918445566', N'KhachHang');

-- 2. Thêm Thú cưng (12 bé Chó & Mèo đa dạng giống loài)
INSERT INTO ThuCung (MaTK, TenThuCung, Loai, Giong, CanNang) VALUES
(2, N'Milo', N'Chó', N'Poodle', 4.5),
(2, N'Bơ', N'Mèo', N'Mèo Anh lông ngắn', 3.2),
(2, N'Mimi', N'Mèo', N'Mèo Munchkin chân ngắn', 2.8),
(3, N'Lucky', N'Chó', N'Corgi', 8.0),
(3, N'Bông', N'Chó', N'Phốc Sóc (Pomeranian)', 3.1),
(3, N'Mướp', N'Mèo', N'Mèo Mướp Việt Nam', 4.0),
(4, N'Gấu', N'Chó', N'Golden Retriever', 24.5),
(4, N'Na', N'Mèo', N'Mèo Ba Tư (Persian)', 3.9),
(4, N'Cà Phê', N'Chó', N'Pug mặt xệ', 7.2),
(5, N'Bánh Bao', N'Mèo', N'Mèo Scottish Tai Cụp', 3.6),
(5, N'Simba', N'Chó', N'Husky Sibir', 21.0),
(5, N'Xám', N'Mèo', N'Mèo Nga mắt xanh', 4.2);

-- 3. Thêm Chuyên Khoa (6 Khoa chuyên sâu)
INSERT INTO ChuyenKhoa (TenKhoa, MoTa) VALUES
(N'Khoa Nội & Khám Tổng Quát', N'Khám sức khỏe định kỳ, điều trị các bệnh lý nội khoa và tiêu hóa.'),
(N'Khoa Ngoại & Phẫu Thuật', N'Phẫu thuật mô mềm, chỉnh hình xương khớp và triệt sản an toàn.'),
(N'Khoa Da Liễu & Tiêm Phòng', N'Tư vấn phác đồ tiêm vắc-xin, điều trị nấm da và ký sinh trùng.'),
(N'Khoa Chẩn Đoán Hình Ảnh', N'Siêu âm màu, chụp X-quang và xét nghiệm sinh hóa chuyên sâu.'),
(N'Khoa Cấp Cứu & Hồi Sức', N'Tiếp nhận cấp cứu 24/7, chăm sóc tích cực thú cưng hậu phẫu.'),
(N'Khoa Nha Khoa & Spa Thẩm Mỹ', N'Chăm sóc răng miệng, cạo vôi răng, cắt tỉa lông và làm đẹp.');

-- 4. Thêm Bác sĩ (8 Bác sĩ phân bổ đều vào 6 Khoa)
INSERT INTO BacSi (MaKhoa, TenBS, ChuyenMon, SDT, HinhAnh) VALUES
(1, N'BS. Lê Minh Tuấn', N'Khám tổng quát & Nội khoa', '0933111222', 'bs1.jpg'),
(2, N'BS. Phạm Thu Hà', N'Phẫu thuật & Triệt sản', '0933222333', 'bs2.jpg'),
(3, N'BS. Hoàng Gia Bảo', N'Tiêm phòng & Da liễu', '0933444555', 'bs3.jpg'),
(4, N'BS. Nguyễn Thanh Thảo', N'Chẩn đoán hình ảnh & Siêu âm', '0933555666', 'bs4.jpg'),
(2, N'BS. Trần Quốc Khánh', N'Ngoại khoa & Chỉnh hình', '0933666777', 'bs5.jpg'),
(1, N'BS. Đặng Ngọc Mai', N'Dinh dưỡng & Nội tiết thú nhỏ', '0933777888', 'bs6.jpg'),
(5, N'BS. Vũ Hoàng Nam', N'Cấp cứu & Hồi sức tích cực', '0933888999', 'bs7.jpg'),
(6, N'BS. Bùi Thị Lan Anh', N'Nha khoa & Thẩm mỹ thú cưng', '0933000111', 'bs8.jpg');

-- 5. Thêm Dịch vụ (6 Dịch vụ phổ biến)
INSERT INTO DichVu (TenDV, DonGia, MoTa) VALUES
(N'Khám tổng quát', 150000, N'Kiểm tra sức khỏe cơ bản, nghe tim phổi, đo nhiệt độ.'),
(N'Tiêm phòng dại', 120000, N'Tiêm vắc-xin phòng bệnh dại định kỳ cho chó mèo.'),
(N'Spa & Cắt tỉa lông', 250000, N'Tắm vệ sinh, sấy khô, cắt tỉa lông và vệ sinh tai.'),
(N'Siêu âm thai / ổ bụng', 300000, N'Chẩn đoán hình ảnh bằng máy siêu âm màu.'),
(N'Cạo vôi răng & Vệ sinh răng miệng', 200000, N'Làm sạch mảng bám, khử mùi hôi miệng cho thú cưng.'),
(N'Xét nghiệm máu & Ký sinh trùng', 350000, N'Kiểm tra công thức máu, tầm soát bệnh lý nội khoa.');

-- 6. Thêm Lịch hẹn mẫu (10 Lịch hẹn đủ 4 trạng thái)
INSERT INTO LichHen (MaTK, MaThuCung, MaBS, MaDV, NgayKham, GioKham, TrangThai) VALUES
(2, 1, 1, 1, '2026-12-20', N'09:00', N'Chờ duyệt'),
(2, 2, 3, 2, '2026-12-21', N'14:00', N'Đã xác nhận'),
(3, 4, 2, 3, '2026-12-22', N'10:30', N'Hoàn thành'),
(2, 3, 4, 4, '2026-12-23', N'08:30', N'Chờ duyệt'),
(3, 5, 8, 3, '2026-12-23', N'10:00', N'Đã xác nhận'),
(3, 6, 3, 2, '2026-12-24', N'15:00', N'Hoàn thành'),
(4, 7, 5, 1, '2026-12-24', N'09:30', N'Đã xác nhận'),
(4, 8, 6, 5, '2026-12-25', N'14:30', N'Chờ duyệt'),
(5, 10, 7, 6, '2026-12-25', N'16:00', N'Hoàn thành'),
(5, 11, 1, 1, '2026-12-26', N'08:00', N'Đã hủy');

    COMMIT TRANSACTION;
-- =========================================================================
-- KIỂM TRA NHANH TOÀN BỘ DỮ LIỆU SAU KHI TẠO
-- =========================================================================
SELECT * FROM TaiKhoan;
SELECT * FROM ThuCung;
SELECT * FROM ChuyenKhoa;
SELECT * FROM BacSi;
SELECT * FROM DichVu;
SELECT * FROM LichHen;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO
