using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Text.RegularExpressions;
using System.Web.UI;

namespace QLPhongKhamThuY
{
    public partial class DangKy : Page
    {
        private readonly string strConn = ConfigurationManager.ConnectionStrings["QLPhongKhamThuYConnectionString"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            ValidationSettings.UnobtrusiveValidationMode = UnobtrusiveValidationMode.None;
        }

        protected void btnDangKy_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;
            string hoTen = txtHoTen.Text.Trim();
            string sdt = txtSDT.Text.Trim();
            string user = txtTenDangNhap.Text.Trim();
            string password = txtMatKhau.Text;

            if (hoTen.Length == 0 || hoTen.Length > 100)
            {
                BaoLoi("Họ tên phải có từ 1 đến 100 ký tự.");
                return;
            }
            if (!Regex.IsMatch(sdt, @"^[0-9]{9,15}$"))
            {
                BaoLoi("Số điện thoại phải gồm 9 đến 15 chữ số.");
                return;
            }
            if (!Regex.IsMatch(user, @"^[a-zA-Z0-9_]{3,50}$"))
            {
                BaoLoi("Tên đăng nhập từ 3 đến 50 ký tự, chỉ gồm chữ không dấu, số và dấu gạch dưới.");
                return;
            }
            if (password.Length < 8 || password.Length > 128)
            {
                BaoLoi("Mật khẩu phải có từ 8 đến 128 ký tự.");
                return;
            }
            if (!string.Equals(password, txtNhapLaiMK.Text, StringComparison.Ordinal))
            {
                BaoLoi("Mật khẩu nhập lại không khớp!");
                return;
            }

            try
            {
                using (SqlConnection conn = new SqlConnection(strConn))
                {
                    const string sql = @"INSERT INTO TaiKhoan (TenDangNhap, MatKhau, HoTen, SDT, Quyen)
                                         VALUES (@User, @Pass, @HoTen, @SDT, N'KhachHang')";
                    using (SqlCommand cmd = new SqlCommand(sql, conn))
                    {
                        cmd.Parameters.Add("@User", SqlDbType.VarChar, 50).Value = user;
                        cmd.Parameters.Add("@Pass", SqlDbType.VarChar, 100).Value = MatKhauSV3.Bam(password);
                        cmd.Parameters.Add("@HoTen", SqlDbType.NVarChar, 100).Value = hoTen;
                        cmd.Parameters.Add("@SDT", SqlDbType.VarChar, 15).Value = sdt;
                        conn.Open();
                        cmd.ExecuteNonQuery();
                    }
                }

                lblThongBao.Text = "Đăng ký thành công! Bạn có thể đăng nhập ngay bây giờ.";
                lblThongBao.CssClass = "text-success fw-semibold d-block text-center";
                txtHoTen.Text = txtSDT.Text = txtTenDangNhap.Text = "";
            }
            catch (SqlException ex)
            {
                if (ex.Number == 2627 || ex.Number == 2601)
                    BaoLoi("Tên đăng nhập này đã tồn tại, vui lòng chọn tên khác!");
                else
                    BaoLoi("Không thể đăng ký lúc này. Kiểm tra kết nối SQL Server hoặc thử lại.");
            }
        }

        private void BaoLoi(string noiDung)
        {
            lblThongBao.Text = noiDung;
            lblThongBao.CssClass = "text-danger fw-semibold d-block text-center";
        }
    }
}
