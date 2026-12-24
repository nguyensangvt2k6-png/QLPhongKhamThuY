using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Text.RegularExpressions;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace QLPhongKhamThuY
{
    public partial class Admin_BacSi : Page
    {
        private readonly string strConn = ConfigurationManager.ConnectionStrings["QLPhongKhamThuY"].ConnectionString;

        protected override void OnInit(EventArgs e)
        {
            // Gắn ViewState với phiên để hạn chế postback giả mạo.
            ViewStateUserKey = Session.SessionID;
            base.OnInit(e);
            // Phân quyền phía máy chủ ở mọi request, kể cả postback.
            if (Session["MaTK"] == null || Convert.ToString(Session["Quyen"]) != "Admin")
                Response.Redirect("DangNhap.aspx", true);
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
                ddlKhoa.DataBind();
        }

        protected void btnTimKiem_Click(object sender, EventArgs e)
        {
            txtTimKiem.Text = txtTimKiem.Text.Trim();
            gvBacSi.PageIndex = 0;
            gvBacSi.DataBind();
        }

        protected void btnTatCa_Click(object sender, EventArgs e)
        {
            txtTimKiem.Text = "";
            gvBacSi.PageIndex = 0;
            gvBacSi.DataBind();
        }

        // Cùng một form dùng cho cả thêm và sửa.
        protected void btnLuu_Click(object sender, EventArgs e)
        {
            int maKhoa;
            string ten = txtTenBS.Text.Trim();
            string chuyenMon = txtChuyenMon.Text.Trim();
            string sdt = txtSDT.Text.Trim();
            string anh = txtHinhAnh.Text.Trim();

            if (ten.Length == 0 || ten.Length > 100 ||
                !int.TryParse(ddlKhoa.SelectedValue, out maKhoa) || maKhoa <= 0)
            {
                ThongBao("Vui lòng nhập tên bác sĩ (tối đa 100 ký tự) và chọn chuyên khoa.", false);
                return;
            }

            if (chuyenMon.Length > 150 || sdt.Length > 15 || anh.Length > 255)
            {
                ThongBao("Dữ liệu vượt quá độ dài cho phép.", false);
                return;
            }

            if (sdt != "" && !Regex.IsMatch(sdt, @"\A[0-9]{9,15}\z"))
            {
                ThongBao("Số điện thoại không hợp lệ.", false);
                return;
            }

            if (anh != "" && !Regex.IsMatch(anh, @"\A[A-Za-z0-9_-]+\.(jpg|jpeg|png|webp)\z", RegexOptions.IgnoreCase))
            {
                ThongBao("Chỉ nhập tên file ảnh, ví dụ bs1.jpg (không nhập đường dẫn).", false);
                return;
            }

            bool sua = ViewState["MaBSSua"] != null;
            string sql = sua
                ? "UPDATE BacSi SET MaKhoa=@MaKhoa, TenBS=@TenBS, ChuyenMon=@ChuyenMon, SDT=@SDT, HinhAnh=@HinhAnh WHERE MaBS=@MaBS"
                : "INSERT INTO BacSi (MaKhoa,TenBS,ChuyenMon,SDT,HinhAnh) VALUES (@MaKhoa,@TenBS,@ChuyenMon,@SDT,@HinhAnh)";
            try
            {
                using (SqlConnection conn = new SqlConnection(strConn))
                using (SqlCommand cmd = new SqlCommand(sql, conn))
                {
                    cmd.Parameters.Add("@MaKhoa", SqlDbType.Int).Value = maKhoa;
                    cmd.Parameters.Add("@TenBS", SqlDbType.NVarChar, 100).Value = ten;
                    cmd.Parameters.Add("@ChuyenMon", SqlDbType.NVarChar, 150).Value = NullNeuTrong(chuyenMon);
                    cmd.Parameters.Add("@SDT", SqlDbType.VarChar, 15).Value = NullNeuTrong(sdt);
                    cmd.Parameters.Add("@HinhAnh", SqlDbType.VarChar, 255).Value = NullNeuTrong(anh);
                    if (sua)
                        cmd.Parameters.Add("@MaBS", SqlDbType.Int).Value = Convert.ToInt32(ViewState["MaBSSua"]);

                    conn.Open();
                    if (cmd.ExecuteNonQuery() == 0)
                    {
                        ThongBao("Bác sĩ không còn tồn tại. Hãy tải lại danh sách.", false);
                        return;
                    }
                }
                XoaTrangForm();
                txtTimKiem.Text = "";
                gvBacSi.PageIndex = 0;
                gvBacSi.DataBind();
                ThongBao(sua ? "Đã cập nhật bác sĩ." : "Đã thêm bác sĩ mới.", true);
            }
            catch (SqlException ex)
            {
                Trace.Warn("BacSi", "Loi ghi du lieu", ex);
                ThongBao(ex.Number == 547 ? "Chuyên khoa không còn hợp lệ." : "Không thể lưu bác sĩ. Vui lòng kiểm tra kết nối và dữ liệu.", false);
            }
        }

        protected void gvBacSi_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName != "ChonSua" && e.CommandName != "ChonXoa") return;
            int maBS;
            if (!int.TryParse(Convert.ToString(e.CommandArgument), out maBS)) return;

            if (e.CommandName == "ChonSua")
                ChonSua(maBS);
            else
                XoaBacSi(maBS);
        }

        private void ChonSua(int maBS)
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(strConn))
                using (SqlCommand cmd = new SqlCommand("SELECT MaKhoa,TenBS,ChuyenMon,SDT,HinhAnh FROM BacSi WHERE MaBS=@MaBS", conn))
                {
                    cmd.Parameters.Add("@MaBS", SqlDbType.Int).Value = maBS;
                    conn.Open();
                    using (SqlDataReader dr = cmd.ExecuteReader())
                    {
                        if (!dr.Read())
                        {
                            ThongBao("Không tìm thấy bác sĩ.", false);
                            return;
                        }
                        string maKhoa = Convert.ToString(dr["MaKhoa"]);
                        if (ddlKhoa.Items.FindByValue(maKhoa) == null)
                        {
                            ThongBao("Không tìm thấy chuyên khoa. Hãy tải lại trang.", false);
                            return;
                        }
                        ddlKhoa.SelectedValue = maKhoa;
                        txtTenBS.Text = Convert.ToString(dr["TenBS"]);
                        txtChuyenMon.Text = Convert.ToString(dr["ChuyenMon"]);
                        txtSDT.Text = Convert.ToString(dr["SDT"]);
                        txtHinhAnh.Text = Convert.ToString(dr["HinhAnh"]);
                    }
                }

                ViewState["MaBSSua"] = maBS;
                lblTieuDeForm.Text = "Sửa bác sĩ #" + maBS;
                btnLuu.Text = "Lưu thay đổi";
                btnHuy.Visible = true;
                ThongBao("Đang chỉnh sửa bác sĩ. Vui lòng cập nhật thông tin tại biểu mẫu phía trên.", true);
            }
            catch (SqlException ex)
            {
                Trace.Warn("BacSi", "Loi doc du lieu", ex);
                ThongBao("Không thể lấy thông tin bác sĩ.", false);
            }
        }

        private void XoaBacSi(int maBS)
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(strConn))
                using (SqlCommand cmd = new SqlCommand("DELETE FROM BacSi WHERE MaBS=@MaBS", conn))
                {
                    cmd.Parameters.Add("@MaBS", SqlDbType.Int).Value = maBS;
                    conn.Open();
                    if (cmd.ExecuteNonQuery() == 0)
                    {
                        ThongBao("Bác sĩ không còn tồn tại.", false);
                        return;
                    }
                }
                if (ViewState["MaBSSua"] != null && Convert.ToInt32(ViewState["MaBSSua"]) == maBS)
                    XoaTrangForm();
                gvBacSi.PageIndex = 0;
                gvBacSi.DataBind();
                ThongBao("Đã xóa bác sĩ.", true);
            }
            catch (SqlException ex)
            {
                Trace.Warn("BacSi", "Loi xoa du lieu", ex);
                // Không xóa lịch hẹn để vượt qua khóa ngoại.
                ThongBao(ex.Number == 547
                    ? "Không thể xóa bác sĩ vì đã có lịch hẹn liên quan."
                    : "Không thể xóa bác sĩ. Vui lòng thử lại.", false);
            }
        }

        protected void btnHuy_Click(object sender, EventArgs e)
        {
            XoaTrangForm();
            lblThongBao.Visible = false;
        }

        private void XoaTrangForm()
        {
            ViewState.Remove("MaBSSua");
            lblTieuDeForm.Text = "Thêm bác sĩ mới";
            btnLuu.Text = "Thêm bác sĩ";
            btnHuy.Visible = false;
            txtTenBS.Text = "";
            txtChuyenMon.Text = "";
            txtSDT.Text = "";
            txtHinhAnh.Text = "";
            ddlKhoa.SelectedIndex = 0;
        }

        private static object NullNeuTrong(string value)
        {
            return value == "" ? (object)DBNull.Value : value;
        }

        private void ThongBao(string noiDung, bool thanhCong)
        {
            lblThongBao.Visible = true;
            lblThongBao.CssClass = "alert d-block " + (thanhCong ? "alert-success" : "alert-danger");
            lblThongBao.Text = Server.HtmlEncode(noiDung);
        }
    }
}
