using System;
using System.Configuration;
using System.Data.SqlClient;
using System.Web.UI;

namespace QLPhongKhamThuY
{
    public partial class DangNhap : System.Web.UI.Page
    {
        string strConn = ConfigurationManager.ConnectionStrings["QLPhongKhamThuYConnectionString"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            ValidationSettings.UnobtrusiveValidationMode = UnobtrusiveValidationMode.None;
        }

        protected void btnDangNhap_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;

            using (SqlConnection conn = new SqlConnection(strConn))
            {
                string sql = "SELECT MaTK, HoTen, Quyen FROM TaiKhoan WHERE TenDangNhap = @User AND MatKhau = @Pass";
                SqlCommand cmd = new SqlCommand(sql, conn);
                cmd.Parameters.AddWithValue("@User", txtTenDangNhap.Text.Trim());
                cmd.Parameters.AddWithValue("@Pass", txtMatKhau.Text.Trim());

                conn.Open();
                SqlDataReader dr = cmd.ExecuteReader();
                if (dr.Read())
                {
                    Session["MaTK"] = dr["MaTK"].ToString();
                    Session["HoTen"] = dr["HoTen"].ToString();
                    Session["Quyen"] = dr["Quyen"].ToString();

                    if (Session["Quyen"].ToString() == "Admin")
                        Response.Redirect("Default.aspx");
                    else
                        Response.Redirect("ThuCung.aspx");
                }
                else
                {
                    lblThongBao.Text = "Sai tên đăng nhập hoặc mật khẩu!";
                    lblThongBao.CssClass = "text-danger fw-semibold d-block text-center";
                }
            }
        }
    }
}
