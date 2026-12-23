using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Globalization;
using System.Text.RegularExpressions;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace QLPhongKhamThuY
{
    public partial class ThuCung : Page
    {
        private readonly string strConn = ConfigurationManager.ConnectionStrings["QLPhongKhamThuYConnectionString"].ConnectionString;
        private int maTK;
        private bool laAdmin;

        protected override void OnInit(EventArgs e)
        {
            // Ràng buộc ViewState vào phiên hiện tại.
            ViewStateUserKey = Session.SessionID;
            base.OnInit(e);
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            ValidationSettings.UnobtrusiveValidationMode = UnobtrusiveValidationMode.None;
            string quyen = Convert.ToString(Session["Quyen"]);
            if (!int.TryParse(Convert.ToString(Session["MaTK"]), out maTK) || maTK <= 0 ||
                (quyen != "Admin" && quyen != "KhachHang"))
            {
                Response.Redirect("DangNhap.aspx");
                return;
            }

            laAdmin = quyen == "Admin";
            if (!IsPostBack)
            {
                lblChuNuoi.Text = Server.HtmlEncode(Convert.ToString(Session["HoTen"]));
                LoadThuCung();
            }
        }

        private void LoadThuCung()
        {
            try
            {
                using (SqlConnection conn = new SqlConnection(strConn))
                using (SqlCommand cmd = new SqlCommand(
                    @"SELECT tc.MaThuCung, tc.TenThuCung, tc.Loai, tc.Giong, tc.CanNang, tk.HoTen AS ChuSoHuu
                      FROM ThuCung tc INNER JOIN TaiKhoan tk ON tc.MaTK = tk.MaTK
                      WHERE (@Admin = 1 OR tc.MaTK = @MaTK)
                      ORDER BY tc.MaThuCung DESC", conn))
                {
                    cmd.Parameters.Add("@Admin", SqlDbType.Bit).Value = laAdmin;
                    cmd.Parameters.Add("@MaTK", SqlDbType.Int).Value = maTK;
                    using (SqlDataAdapter da = new SqlDataAdapter(cmd))
                    {
                        DataTable dt = new DataTable();
                        da.Fill(dt);
                        gvThuCung.DataSource = dt;
                        gvThuCung.DataBind();
                    }
                }
            }
            catch (SqlException)
            {
                ThongBao("Không thể tải danh sách. Kiểm tra kết nối SQL Server.", false);
            }
        }

        private bool KiemTra(string ten, string loai, string giong, string canNangText, out double canNang)
        {
            canNang = 0;
            if (ten.Length == 0 || ten.Length > 100 || giong.Length > 100)
            {
                ThongBao("Tên thú cưng phải từ 1 đến 100 ký tự; giống loài tối đa 100 ký tự.", false);
                return false;
            }
            if (loai != "Chó" && loai != "Mèo" && loai != "Khác")
            {
                ThongBao("Loài thú cưng không hợp lệ.", false);
                return false;
            }

            // Chấp nhận 4.5 hoặc 4,5, không chấp nhận dấu phân cách hàng nghìn.
            string raw = canNangText.Trim();
            if (!Regex.IsMatch(raw, @"^[0-9]+([.,][0-9]+)?$") ||
                !double.TryParse(raw.Replace(',', '.'), NumberStyles.AllowDecimalPoint,
                                 CultureInfo.InvariantCulture, out canNang) ||
                double.IsNaN(canNang) || double.IsInfinity(canNang) || canNang <= 0)
            {
                ThongBao("Cân nặng phải là số dương, ví dụ 4.5 hoặc 4,5.", false);
                return false;
            }
            return true;
        }

        private static void GanThongTin(SqlCommand cmd, string ten, string loai, string giong, double canNang)
        {
            cmd.Parameters.Add("@Ten", SqlDbType.NVarChar, 100).Value = ten;
            cmd.Parameters.Add("@Loai", SqlDbType.NVarChar, 50).Value = loai;
            cmd.Parameters.Add("@Giong", SqlDbType.NVarChar, 100).Value = giong;
            cmd.Parameters.Add("@CanNang", SqlDbType.Float).Value = canNang;
        }

        protected void btnThem_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;
            string ten = txtTenThuCung.Text.Trim();
            string loai = ddlLoai.SelectedValue;
            string giong = txtGiong.Text.Trim();
            double canNang;
            if (!KiemTra(ten, loai, giong, txtCanNang.Text, out canNang)) return;

            try
            {
                using (SqlConnection conn = new SqlConnection(strConn))
                using (SqlCommand cmd = new SqlCommand(
                    "INSERT INTO ThuCung (MaTK, TenThuCung, Loai, Giong, CanNang) VALUES (@MaTK, @Ten, @Loai, @Giong, @CanNang)", conn))
                {
                    cmd.Parameters.Add("@MaTK", SqlDbType.Int).Value = maTK;
                    GanThongTin(cmd, ten, loai, giong, canNang);
                    conn.Open();
                    cmd.ExecuteNonQuery();
                }

                gvThuCung.EditIndex = -1;
                txtTenThuCung.Text = txtGiong.Text = txtCanNang.Text = "";
                ThongBao("Thêm thú cưng thành công!", true);
                LoadThuCung();
            }
            catch (SqlException)
            {
                ThongBao("Không thể thêm thú cưng. Vui lòng kiểm tra dữ liệu hoặc kết nối.", false);
            }
        }

        protected void gvThuCung_RowEditing(object sender, GridViewEditEventArgs e)
        {
            gvThuCung.EditIndex = e.NewEditIndex;
            LoadThuCung();
        }

        protected void gvThuCung_RowCancelingEdit(object sender, GridViewCancelEditEventArgs e)
        {
            gvThuCung.EditIndex = -1;
            LoadThuCung();
        }

        protected void gvThuCung_RowUpdating(object sender, GridViewUpdateEventArgs e)
        {
            e.Cancel = true; // GridView dùng DataTable; cập nhật thủ công.
            int maTC = Convert.ToInt32(gvThuCung.DataKeys[e.RowIndex].Value);
            GridViewRow row = gvThuCung.Rows[e.RowIndex];
            string ten = ((TextBox)row.FindControl("txtEditTen")).Text.Trim();
            string loai = ((DropDownList)row.FindControl("ddlEditLoai")).SelectedValue;
            string giong = ((TextBox)row.FindControl("txtEditGiong")).Text.Trim();
            double canNang;
            if (!KiemTra(ten, loai, giong, ((TextBox)row.FindControl("txtEditCanNang")).Text, out canNang)) return;

            try
            {
                int affected;
                using (SqlConnection conn = new SqlConnection(strConn))
                using (SqlCommand cmd = new SqlCommand(
                    @"UPDATE ThuCung SET TenThuCung=@Ten, Loai=@Loai, Giong=@Giong, CanNang=@CanNang
                      WHERE MaThuCung=@MaTC AND (@Admin=1 OR MaTK=@MaTK)", conn))
                {
                    GanThongTin(cmd, ten, loai, giong, canNang);
                    GanPhamVi(cmd, maTC);
                    conn.Open();
                    affected = cmd.ExecuteNonQuery();
                }
                gvThuCung.EditIndex = -1;
                ThongBao(affected == 1 ? "Cập nhật thông tin thú cưng thành công!" :
                         "Không tìm thấy thú cưng hoặc bạn không có quyền sửa.", affected == 1);
                LoadThuCung();
            }
            catch (SqlException)
            {
                ThongBao("Không thể cập nhật thú cưng. Vui lòng thử lại.", false);
            }
        }

        protected void gvThuCung_RowDeleting(object sender, GridViewDeleteEventArgs e)
        {
            e.Cancel = true;
            int maTC = Convert.ToInt32(gvThuCung.DataKeys[e.RowIndex].Value);

            try
            {
                int affected;
                using (SqlConnection conn = new SqlConnection(strConn))
                using (SqlCommand cmd = new SqlCommand(
                    "DELETE FROM ThuCung WHERE MaThuCung=@MaTC AND (@Admin=1 OR MaTK=@MaTK)", conn))
                {
                    GanPhamVi(cmd, maTC);
                    conn.Open();
                    affected = cmd.ExecuteNonQuery();
                }
                gvThuCung.EditIndex = -1;
                ThongBao(affected == 1 ? "Đã xóa thú cưng!" :
                         "Không tìm thấy thú cưng hoặc bạn không có quyền xóa.", affected == 1);
                LoadThuCung();
            }
            catch (SqlException ex)
            {
                ThongBao(ex.Number == 547 ?
                    "Không thể xóa: thú cưng này đã có lịch hẹn. Hãy giữ lại hồ sơ." :
                    "Không thể xóa thú cưng. Vui lòng thử lại.", false);
            }
        }

        private void GanPhamVi(SqlCommand cmd, int maTC)
        {
            cmd.Parameters.Add("@MaTC", SqlDbType.Int).Value = maTC;
            cmd.Parameters.Add("@MaTK", SqlDbType.Int).Value = maTK;
            cmd.Parameters.Add("@Admin", SqlDbType.Bit).Value = laAdmin;
        }

        private void ThongBao(string noiDung, bool thanhCong)
        {
            lblThongBao.Text = noiDung;
            lblThongBao.CssClass = thanhCong ? "text-success fw-semibold" : "text-danger fw-semibold";
        }
    }
}
