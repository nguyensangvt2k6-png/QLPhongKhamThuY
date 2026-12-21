using System;
using System.Configuration;
using System.Data.SqlClient;
using System.Web.UI;

namespace QLPhongKhamThuY
{
    public partial class DangKy : System.Web.UI.Page
    {
        string strConn = ConfigurationManager.ConnectionStrings["QLPhongKhamThuYConnectionString"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            ValidationSettings.UnobtrusiveValidationMode = UnobtrusiveValidationMode.None;
        }

        protected void btnDangKy_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;

            using (SqlConnection conn = new SqlConnection(strConn))
            {
                conn.Open();
                // 1. Kiểm tra trùng tên đăng nhập
                string checkSql = "SELECT COUNT(*) FROM TaiKhoan WHERE TenDangNhap = @User";
                SqlCommand checkCmd = new SqlCommand(checkSql, conn);
                checkCmd.Parameters.AddWithValue("@User", txtTenDangNhap.Text.Trim());
                int count = (int)checkCmd.ExecuteScalar();

                if (count > 0)
                {
                    lblThongBao.Text = "Tên đăng nhập này đã tồn tại, vui lòng chọn tên khác!";
                    lblThongBao.CssClass = "text-danger fw-semibold d-block text-center";
                    return;
                }

                // 2. Thêm tài khoản mới với quyền KhachHang
                string insertSql = "INSERT INTO TaiKhoan (TenDangNhap, MatKhau, HoTen, SDT, Quyen) VALUES (@User, @Pass, @HoTen, @SDT, N'KhachHang')";
                SqlCommand cmd = new SqlCommand(insertSql, conn);
                cmd.Parameters.AddWithValue("@User", txtTenDangNhap.Text.Trim());
                cmd.Parameters.AddWithValue("@Pass", txtMatKhau.Text.Trim());
                cmd.Parameters.AddWithValue("@HoTen", txtHoTen.Text.Trim());
                cmd.Parameters.AddWithValue("@SDT", txtSDT.Text.Trim());

                cmd.ExecuteNonQuery();
                lblThongBao.Text = "Đăng ký thành công! Bạn có thể đăng nhập ngay bây giờ.";
                lblThongBao.CssClass = "text-success fw-semibold d-block text-center";

                txtHoTen.Text = "";
                txtSDT.Text = "";
                txtTenDangNhap.Text = "";
            }
        }
    }
}
