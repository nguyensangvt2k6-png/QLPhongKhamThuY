-- Chỉ đọc, không thay đổi dữ liệu.
USE QLPhongKhamThuY;
GO
SELECT N'TaiKhoan' AS TenBang, COUNT(*) AS SoDong FROM TaiKhoan
UNION ALL SELECT N'ThuCung',COUNT(*) FROM ThuCung
UNION ALL SELECT N'ChuyenKhoa',COUNT(*) FROM ChuyenKhoa
UNION ALL SELECT N'BacSi',COUNT(*) FROM BacSi
UNION ALL SELECT N'DichVu',COUNT(*) FROM DichVu
UNION ALL SELECT N'LichHen',COUNT(*) FROM LichHen;
SELECT b.MaBS, b.TenBS, k.TenKhoa, b.ChuyenMon, b.SDT, b.HinhAnh,
    (SELECT COUNT(*) FROM LichHen l WHERE l.MaBS=b.MaBS) AS SoLichHen
FROM BacSi b INNER JOIN ChuyenKhoa k ON b.MaKhoa=k.MaKhoa
ORDER BY b.MaBS;
