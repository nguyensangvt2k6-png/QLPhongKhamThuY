using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Security.Cryptography;
using System.Web.UI;

namespace QLPhongKhamThuY
{
    public partial class DangNhap : Page
    {
        private readonly string strConn = ConfigurationManager.ConnectionStrings["QLPhongKhamThuYConnectionString"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            ValidationSettings.UnobtrusiveValidationMode = UnobtrusiveValidationMode.None;
        }

        protected void btnDangNhap_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;
            string user = txtTenDangNhap.Text.Trim();
            string password = txtMatKhau.Text;
            if (user.Length == 0 || user.Length > 50 || password.Length == 0 || password.Length > 128)
            {
                BaoLoi("Tên đăng nhập hoặc mật khẩu không hợp lệ.");
                return;
            }

            try
            {
                int maTK;
                string hoTen, quyen, stored;
                using (SqlConnection conn = new SqlConnection(strConn))
                {
                    conn.Open();
                    using (SqlCommand cmd = new SqlCommand(
                        "SELECT MaTK, HoTen, Quyen, MatKhau FROM TaiKhoan WHERE TenDangNhap = @User", conn))
                    {
                        cmd.Parameters.Add("@User", SqlDbType.VarChar, 50).Value = user;
                        using (SqlDataReader dr = cmd.ExecuteReader())
                        {
                            if (!dr.Read())
                            {
                                BaoLoi("Sai tên đăng nhập hoặc mật khẩu!");
                                return;
                            }
                            maTK = dr.GetInt32(0);
                            hoTen = dr.GetString(1);
                            quyen = dr.GetString(2);
                            stored = dr.GetString(3);
                        }
                    }

                    bool canUpgrade;
                    if (!MatKhauSV3.XacThuc(password, stored, out canUpgrade) ||
                        (quyen != "Admin" && quyen != "KhachHang"))
                    {
                        BaoLoi("Sai tên đăng nhập hoặc mật khẩu!");
                        return;
                    }

                    // Nâng cấp mật khẩu cũ của dữ liệu đồ án ngay sau lần đăng nhập đúng.
                    if (canUpgrade)
                    {
                        using (SqlCommand update = new SqlCommand(
                            "UPDATE TaiKhoan SET MatKhau = @Hash WHERE MaTK = @MaTK AND MatKhau COLLATE Latin1_General_100_BIN2 = @Old", conn))
                        {
                            update.Parameters.Add("@Hash", SqlDbType.VarChar, 100).Value = MatKhauSV3.Bam(password);
                            update.Parameters.Add("@MaTK", SqlDbType.Int).Value = maTK;
                            update.Parameters.Add("@Old", SqlDbType.VarChar, 100).Value = stored;
                            if (update.ExecuteNonQuery() != 1)
                            {
                                BaoLoi("Tài khoản vừa thay đổi. Vui lòng đăng nhập lại.");
                                return;
                            }
                        }
                    }
                }
                Session.Clear();
                // Giữ đúng kiểu chuỗi đang được SV1, SV2 và SV4 sử dụng.
                Session["MaTK"] = maTK.ToString();
                Session["HoTen"] = hoTen;
                Session["Quyen"] = quyen;
                Response.Redirect(quyen == "Admin" ? "Default.aspx" : "ThuCung.aspx");
            }
            catch (SqlException)
            {
                BaoLoi("Không thể đăng nhập lúc này. Kiểm tra kết nối SQL Server hoặc thử lại.");
            }
        }

        private void BaoLoi(string noiDung)
        {
            lblThongBao.Text = noiDung;
            lblThongBao.CssClass = "text-danger fw-semibold d-block text-center";
        }
    }

    // Đặt chung trong file đã thuộc project để không phải sửa .csproj.
    // Định dạng gồm mã phiên bản, salt và hash: 78 ký tự, vừa VARCHAR(100).
    internal static class MatKhauSV3
    {
        private const string Prefix = "pbkdf2v1$";
        private const int Iterations = 600000;

        internal static string Bam(string password)
        {
            byte[] salt = new byte[16];
            using (RandomNumberGenerator rng = RandomNumberGenerator.Create())
                rng.GetBytes(salt);
            using (var pbkdf2 = new Rfc2898DeriveBytes(password, salt, Iterations, HashAlgorithmName.SHA256))
                return Prefix + Convert.ToBase64String(salt) + "$" + Convert.ToBase64String(pbkdf2.GetBytes(32));
        }

        internal static bool XacThuc(string password, string stored, out bool canUpgrade)
        {
            canUpgrade = false;
            if (!stored.StartsWith(Prefix, StringComparison.Ordinal))
            {
                // Chỉ để tương thích dữ liệu cũ của đồ án. Bỏ nhánh này sau khi
                // mọi mật khẩu thuần đã được nâng cấp hoặc reset.
                bool dung = string.Equals(password, stored, StringComparison.Ordinal);
                canUpgrade = dung;
                return dung;
            }

            string[] parts = stored.Split('$');
            if (parts.Length != 3) return false;
            try
            {
                byte[] salt = Convert.FromBase64String(parts[1]);
                byte[] expected = Convert.FromBase64String(parts[2]);
                if (salt.Length != 16 || expected.Length != 32) return false;
                using (var pbkdf2 = new Rfc2898DeriveBytes(password, salt, Iterations, HashAlgorithmName.SHA256))
                {
                    byte[] actual = pbkdf2.GetBytes(32);
                    int diff = 0;
                    for (int i = 0; i < expected.Length; i++)
                        diff |= expected[i] ^ actual[i];
                    return diff == 0;
                }
            }
            catch (FormatException)
            {
                return false;
            }
        }
    }
}
