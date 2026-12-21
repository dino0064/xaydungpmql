
IF DB_ID(N'QuanLyPhongTro15') IS NULL
    CREATE DATABASE QuanLyPhongTro15;
GO
USE QuanLyPhongTro15;
GO

-- Xóa bảng cũ 
DROP TABLE IF EXISTS NhatKy;
DROP TABLE IF EXISTS ChiPhi;
DROP TABLE IF EXISTS SuCo;
DROP TABLE IF EXISTS ThanhToan;
DROP TABLE IF EXISTS ChiTietDichVuHoaDon;
DROP TABLE IF EXISTS HoaDon;
DROP TABLE IF EXISTS DichVu;
DROP TABLE IF EXISTS ChiSoDienNuoc;
DROP TABLE IF EXISTS BangGia;
DROP TABLE IF EXISTS NguoiO;
DROP TABLE IF EXISTS HopDong;
DROP TABLE IF EXISTS KhachThue;
DROP TABLE IF EXISTS Phong;
DROP TABLE IF EXISTS TaiKhoan;
GO

--1. Bảng Tài khoản
CREATE TABLE TaiKhoan (
    MaTK INT IDENTITY(1,1) PRIMARY KEY,
    TenDangNhap VARCHAR(50) NOT NULL UNIQUE,
    MatKhauMaHoa VARCHAR(255) NOT NULL,
    VaiTro NVARCHAR(30) NOT NULL CHECK (VaiTro IN (N'Admin', N'QuanLy', N'NhanVien', N'KhachThue')),
    TrangThai NVARCHAR(20) NOT NULL DEFAULT N'HoatDong' CHECK (TrangThai IN (N'HoatDong', N'Khoa')),
    NgayTao DATETIME NOT NULL DEFAULT GETDATE()
);

--2. Bảng Phòng
CREATE TABLE Phong (
    MaPhong VARCHAR(10) PRIMARY KEY,
    TenPhong NVARCHAR(50) NOT NULL,
    LoaiPhong NVARCHAR(50) NOT NULL,
    DienTich DECIMAL(5,2) NOT NULL CHECK (DienTich > 0),
    GiaNiemYet DECIMAL(12,0) NOT NULL CHECK (GiaNiemYet > 0),
    TrangThai NVARCHAR(30) NOT NULL DEFAULT N'Trống'
        CHECK (TrangThai IN (N'Trống', N'Đã đặt', N'Đang thuê', N'Bảo trì', N'Ngừng sử dụng')),
    TienNghi NVARCHAR(255),
    MoTa NVARCHAR(255)
);

--3. Bảng Khách thuê
CREATE TABLE KhachThue (
    MaKhach INT IDENTITY(1,1) PRIMARY KEY,
    HoTen NVARCHAR(100) NOT NULL,
    CCCD VARCHAR(20) NOT NULL UNIQUE,
    DienThoai VARCHAR(15) NOT NULL,
    NgaySinh DATE,
    QueQuan NVARCHAR(150),
    DiaChi NVARCHAR(255),
    ThongTinLienHe NVARCHAR(255),
    MaTK INT NULL FOREIGN KEY REFERENCES TaiKhoan(MaTK)
);

--4. Bảng Hợp đồng
CREATE TABLE HopDong (
    MaHD VARCHAR(20) PRIMARY KEY,
    MaPhong VARCHAR(10) NOT NULL FOREIGN KEY REFERENCES Phong(MaPhong),
    MaKhach INT NOT NULL FOREIGN KEY REFERENCES KhachThue(MaKhach),
    NgayBatDau DATE NOT NULL,
    NgayKetThuc DATE NOT NULL,
    GiaThue DECIMAL(12,0) NOT NULL CHECK (GiaThue > 0),
    TienCoc DECIMAL(12,0) NOT NULL CHECK (TienCoc >= 0),
    DieuKhoan NVARCHAR(MAX),
    TrangThai NVARCHAR(30) NOT NULL DEFAULT N'Đang hiệu lực'
        CHECK (TrangThai IN (N'Đang hiệu lực', N'Đã kết thúc', N'Đã hủy')),
    CONSTRAINT CHK_HD_Ngay CHECK (NgayKetThuc > NgayBatDau)
);

--5. Bảng Người ở cùng (thuộc 1 hợp đồng)
CREATE TABLE NguoiO (
    MaNguoiO INT IDENTITY(1,1) PRIMARY KEY,
    MaHD VARCHAR(20) NOT NULL FOREIGN KEY REFERENCES HopDong(MaHD),
    HoTen NVARCHAR(100) NOT NULL,
    QuanHe NVARCHAR(50),
    CCCD VARCHAR(20),
    DienThoai VARCHAR(15)
);

--6. Bảng Giá điện/nước áp dụng theo thời gian
CREATE TABLE BangGia (
    MaGia INT IDENTITY(1,1) PRIMARY KEY,
    Loai NVARCHAR(20) NOT NULL CHECK (Loai IN (N'Điện', N'Nước')),
    DonGia DECIMAL(10,0) NOT NULL CHECK (DonGia > 0),
    NgayHieuLuc DATE NOT NULL,
    TrangThai NVARCHAR(20) NOT NULL DEFAULT N'Áp dụng'
);

--7. Bảng Chỉ số điện/nước
CREATE TABLE ChiSoDienNuoc (
    MaChiSo INT IDENTITY(1,1) PRIMARY KEY,
    MaPhong VARCHAR(10) NOT NULL FOREIGN KEY REFERENCES Phong(MaPhong),
    KyThanhToan CHAR(7) NOT NULL, -- Định dạng 'YYYY-MM'
    ChiSoDienCu INT NOT NULL CHECK (ChiSoDienCu >= 0),
    ChiSoDienMoi INT NOT NULL,
    ChiSoNuocCu INT NOT NULL CHECK (ChiSoNuocCu >= 0),
    ChiSoNuocMoi INT NOT NULL,
    NgayGhi DATE NOT NULL DEFAULT GETDATE(),
    NguoiGhi INT NULL FOREIGN KEY REFERENCES TaiKhoan(MaTK),
    CONSTRAINT CHK_Dien CHECK (ChiSoDienMoi >= ChiSoDienCu),
    CONSTRAINT CHK_Nuoc CHECK (ChiSoNuocMoi >= ChiSoNuocCu),
    CONSTRAINT UQ_Phong_Ky UNIQUE (MaPhong, KyThanhToan)
);

--8. Bảng Dịch vụ
CREATE TABLE DichVu (
    MaDV INT IDENTITY(1,1) PRIMARY KEY,
    TenDV NVARCHAR(100) NOT NULL,
    DonViTinh NVARCHAR(30) NOT NULL,
    DonGia DECIMAL(12,0) NOT NULL CHECK (DonGia >= 0)
);

--9. Bảng Hóa đơn
CREATE TABLE HoaDon (
    MaHoaDon VARCHAR(20) PRIMARY KEY,
    MaHD VARCHAR(20) NOT NULL FOREIGN KEY REFERENCES HopDong(MaHD),
    KyThanhToan CHAR(7) NOT NULL, -- Định dạng 'YYYY-MM'
    TienPhong DECIMAL(12,0) NOT NULL DEFAULT 0,
    TienDien DECIMAL(12,0) NOT NULL DEFAULT 0,
    TienNuoc DECIMAL(12,0) NOT NULL DEFAULT 0,
    TienDichVu DECIMAL(12,0) NOT NULL DEFAULT 0,
    PhatSinh DECIMAL(12,0) NOT NULL DEFAULT 0,
    GiamTru DECIMAL(12,0) NOT NULL DEFAULT 0,
    TongPhaiThu AS (TienPhong + TienDien + TienNuoc + TienDichVu + PhatSinh - GiamTru) PERSISTED,
    HanThanhToan DATE NOT NULL,
    TrangThai NVARCHAR(30) NOT NULL DEFAULT N'Chưa thanh toán'
        CHECK (TrangThai IN (N'Chưa thanh toán', N'Thanh toán một phần', N'Đã thanh toán')),
    CONSTRAINT UQ_HD_Ky UNIQUE (MaHD, KyThanhToan)
);

--10. Bảng Chi tiết dịch vụ trên hóa đơn
CREATE TABLE ChiTietDichVuHoaDon (
    MaCT INT IDENTITY(1,1) PRIMARY KEY,
    MaHoaDon VARCHAR(20) NOT NULL FOREIGN KEY REFERENCES HoaDon(MaHoaDon),
    MaDV INT NOT NULL FOREIGN KEY REFERENCES DichVu(MaDV),
    SoLuong INT NOT NULL CHECK (SoLuong > 0),
    DonGiaApDung DECIMAL(12,0) NOT NULL CHECK (DonGiaApDung >= 0),
    ThanhTien AS (SoLuong * DonGiaApDung) PERSISTED
);

--11. Bảng Thanh toán
CREATE TABLE ThanhToan (
    MaThanhToan INT IDENTITY(1,1) PRIMARY KEY,
    MaHoaDon VARCHAR(20) NOT NULL FOREIGN KEY REFERENCES HoaDon(MaHoaDon),
    SoTien DECIMAL(12,0) NOT NULL CHECK (SoTien > 0),
    NgayThanhToan DATETIME NOT NULL DEFAULT GETDATE(),
    PhuongThuc NVARCHAR(50) NOT NULL CHECK (PhuongThuc IN (N'Tiền mặt', N'Chuyển khoản')),
    GhiChu NVARCHAR(255)
);

--12. Bảng Sự cố / Bảo trì
CREATE TABLE SuCo (
    MaSuCo INT IDENTITY(1,1) PRIMARY KEY,
    MaPhong VARCHAR(10) NOT NULL FOREIGN KEY REFERENCES Phong(MaPhong),
    NoiDung NVARCHAR(255) NOT NULL,
    NgayBao DATE NOT NULL DEFAULT GETDATE(),
    MucDo NVARCHAR(20) NOT NULL CHECK (MucDo IN (N'Thấp', N'Trung bình', N'Cao', N'Khẩn cấp')),
    TrangThai NVARCHAR(30) NOT NULL DEFAULT N'Mới báo'
        CHECK (TrangThai IN (N'Mới báo', N'Đang xử lý', N'Hoàn thành', N'Hủy')),
    ChiPhi DECIMAL(12,0) NOT NULL DEFAULT 0 CHECK (ChiPhi >= 0)
);

--13. Bảng Chi phí vận hành
CREATE TABLE ChiPhi (
    MaChiPhi INT IDENTITY(1,1) PRIMARY KEY,
    LoaiChiPhi NVARCHAR(100) NOT NULL,
    SoTien DECIMAL(12,0) NOT NULL CHECK (SoTien > 0),
    NgayPhatSinh DATE NOT NULL DEFAULT GETDATE(),
    NoiDung NVARCHAR(255),
    ChungTu NVARCHAR(100),
    MaSuCo INT NULL FOREIGN KEY REFERENCES SuCo(MaSuCo)
);

--14. Bảng Nhật ký hệ thống
CREATE TABLE NhatKy (
    MaNhatKy INT IDENTITY(1,1) PRIMARY KEY,
    NguoiThaoTac NVARCHAR(100) NOT NULL DEFAULT SYSTEM_USER,
    HanhDong NVARCHAR(50) NOT NULL,
    DoiTuong NVARCHAR(50) NOT NULL,
    KhoaChinh NVARCHAR(50),
    ChiTiet NVARCHAR(MAX),
    ThoiDiem DATETIME NOT NULL DEFAULT GETDATE()
);
GO

-- =====================================================
-- Chỉ mục hỗ trợ truy vấn
-- =====================================================
CREATE INDEX IX_HopDong_MaPhong ON HopDong(MaPhong);
CREATE INDEX IX_HopDong_MaKhach ON HopDong(MaKhach);
CREATE INDEX IX_HoaDon_MaHD ON HoaDon(MaHD);
CREATE INDEX IX_ThanhToan_MaHoaDon ON ThanhToan(MaHoaDon);
CREATE INDEX IX_SuCo_MaPhong ON SuCo(MaPhong);
GO

-- =====================================================
-- Dữ liệu mẫu
-- =====================================================
INSERT INTO TaiKhoan (TenDangNhap, MatKhauMaHoa, VaiTro) VALUES
('admin',   'HASH_ADMIN_123',   N'Admin'),
('quanly1', 'HASH_QUANLY_123',  N'QuanLy'),
('khach1',  'HASH_KHACH_123',   N'KhachThue');

INSERT INTO Phong (MaPhong, TenPhong, LoaiPhong, DienTich, GiaNiemYet, TrangThai, TienNghi, MoTa) VALUES
('P101', N'Phòng 101', N'Phòng đơn',  20.00, 3000000, N'Đang thuê', N'Điều hòa, nóng lạnh, giường', N'Tầng 1, có cửa sổ'),
('P102', N'Phòng 102', N'Phòng đôi',  28.50, 4200000, N'Trống',     N'Điều hòa, tủ lạnh, ban công', N'Tầng 1, ban công rộng'),
('P201', N'Phòng 201', N'Phòng đơn',  22.00, 3300000, N'Bảo trì',   N'Điều hòa, nóng lạnh',         N'Tầng 2');

INSERT INTO KhachThue (HoTen, CCCD, DienThoai, NgaySinh, QueQuan, DiaChi, ThongTinLienHe, MaTK) VALUES
(N'Nguyễn Văn An', '001099000001', '0901234567', '1999-05-12', N'Hà Nội',  N'Hà Nội',  N'Bố: 0912345678', 3),
(N'Trần Thị Bình', '001099000002', '0987654321', '2000-09-20', N'Nam Định', N'Nam Định', N'Mẹ: 0976543210', NULL);

INSERT INTO HopDong (MaHD, MaPhong, MaKhach, NgayBatDau, NgayKetThuc, GiaThue, TienCoc, DieuKhoan, TrangThai) VALUES
('HD001', 'P101', 1, '2026-01-01', '2026-12-31', 3000000, 3000000, N'Thanh toán trước ngày 05 hàng tháng.', N'Đang hiệu lực');

INSERT INTO NguoiO (MaHD, HoTen, QuanHe, CCCD, DienThoai) VALUES
('HD001', N'Lê Văn Cường', N'Bạn cùng phòng', '001099000003', '0933445566');

INSERT INTO BangGia (Loai, DonGia, NgayHieuLuc) VALUES
(N'Điện', 3500,  '2026-01-01'),
(N'Nước', 15000, '2026-01-01');

INSERT INTO ChiSoDienNuoc (MaPhong, KyThanhToan, ChiSoDienCu, ChiSoDienMoi, ChiSoNuocCu, ChiSoNuocMoi, NguoiGhi) VALUES
('P101', '2026-11', 1200, 1300, 50, 55, 2);

INSERT INTO DichVu (TenDV, DonViTinh, DonGia) VALUES
(N'Internet',  N'Tháng', 100000),
(N'Gửi xe',    N'Xe',    50000),
(N'Rác',       N'Tháng', 30000);

INSERT INTO HoaDon (MaHoaDon, MaHD, KyThanhToan, TienPhong, TienDien, TienNuoc, TienDichVu, HanThanhToan, TrangThai) VALUES
('HDN-2026-11-P101', 'HD001', '2026-11', 3000000, 350000, 75000, 150000, '2026-12-05', N'Thanh toán một phần');

INSERT INTO ChiTietDichVuHoaDon (MaHoaDon, MaDV, SoLuong, DonGiaApDung) VALUES
('HDN-2026-11-P101', 1, 1, 100000),
('HDN-2026-11-P101', 2, 1, 50000);

INSERT INTO ThanhToan (MaHoaDon, SoTien, PhuongThuc, GhiChu) VALUES
('HDN-2026-11-P101', 2000000, N'Chuyển khoản', N'Thanh toán đợt 1');

INSERT INTO SuCo (MaPhong, NoiDung, MucDo, TrangThai, ChiPhi) VALUES
('P201', N'Hỏng điều hòa', N'Cao', N'Đang xử lý', 1200000);

INSERT INTO ChiPhi (LoaiChiPhi, SoTien, NoiDung, ChungTu, MaSuCo) VALUES
(N'Sửa chữa', 1200000, N'Sửa điều hòa phòng 201', N'PC-001', 1);

INSERT INTO NhatKy (HanhDong, DoiTuong, KhoaChinh, ChiTiet) VALUES
(N'Thêm mới', N'HoaDon', 'HDN-2026-11-P101', N'Tạo hóa đơn kỳ 2026-11');
GO

-- Kiểm tra nhanh
SELECT * FROM HoaDon;
GO