using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace QLPhongKhamThuY
{
    public partial class ThuCung : System.Web.UI.Page
    {
        string strConn = ConfigurationManager.ConnectionStrings["QLPhongKhamThuYConnectionString"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            ValidationSettings.UnobtrusiveValidationMode = UnobtrusiveValidationMode.None;

            // Bắt buộc đăng nhập mới được vào trang Thú cưng
            if (Session["MaTK"] == null)
            {
                Response.Redirect("DangNhap.aspx");
                return;
            }

            if (!IsPostBack)
            {
                lblChuNuoi.Text = Session["HoTen"].ToString();
                LoadThuCung();
            }
        }

        private void LoadThuCung()
        {
            using (SqlConnection conn = new SqlConnection(strConn))
            {
                string sql = @"SELECT tc.MaThuCung, tc.TenThuCung, tc.Loai, tc.Giong, tc.CanNang, tk.HoTen AS ChuSoHuu 
                               FROM ThuCung tc 
                               INNER JOIN TaiKhoan tk ON tc.MaTK = tk.MaTK";

                // Nếu là Khách hàng thường thì chỉ xem thú cưng của chính mình; Admin xem được tất cả
                if (Session["Quyen"].ToString() != "Admin")
                {
                    sql += " WHERE tc.MaTK = @MaTK";
                }
                sql += " ORDER BY tc.MaThuCung DESC";

                SqlCommand cmd = new SqlCommand(sql, conn);
                if (Session["Quyen"].ToString() != "Admin")
                {
                    cmd.Parameters.AddWithValue("@MaTK", int.Parse(Session["MaTK"].ToString()));
                }

                SqlDataAdapter da = new SqlDataAdapter(cmd);
                DataTable dt = new DataTable();
                da.Fill(dt);

                gvThuCung.DataSource = dt;
                gvThuCung.DataBind();
            }
        }

        // THÊM THÚ CƯNG
        protected void btnThem_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;

            using (SqlConnection conn = new SqlConnection(strConn))
            {
                string sql = "INSERT INTO ThuCung (MaTK, TenThuCung, Loai, Giong, CanNang) VALUES (@MaTK, @Ten, @Loai, @Giong, @CanNang)";
                SqlCommand cmd = new SqlCommand(sql, conn);
                cmd.Parameters.AddWithValue("@MaTK", int.Parse(Session["MaTK"].ToString()));
                cmd.Parameters.AddWithValue("@Ten", txtTenThuCung.Text.Trim());
                cmd.Parameters.AddWithValue("@Loai", ddlLoai.SelectedValue);
                cmd.Parameters.AddWithValue("@Giong", txtGiong.Text.Trim());
                cmd.Parameters.AddWithValue("@CanNang", float.Parse(txtCanNang.Text.Trim()));

                conn.Open();
                cmd.ExecuteNonQuery();

                lblThongBao.Text = "Thêm thú cưng thành công!";
                lblThongBao.CssClass = "text-success fw-semibold";

                txtTenThuCung.Text = "";
                txtGiong.Text = "";
                txtCanNang.Text = "";
                LoadThuCung();
            }
        }

        // SỬA THÚ CƯNG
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
            int maTC = Convert.ToInt32(gvThuCung.DataKeys[e.RowIndex].Value);
            GridViewRow row = gvThuCung.Rows[e.RowIndex];

            string ten = ((TextBox)row.FindControl("txtEditTen")).Text.Trim();
            string loai = ((DropDownList)row.FindControl("ddlEditLoai")).SelectedValue;
            string giong = ((TextBox)row.FindControl("txtEditGiong")).Text.Trim();
            float canNang = float.Parse(((TextBox)row.FindControl("txtEditCanNang")).Text.Trim());

            using (SqlConnection conn = new SqlConnection(strConn))
            {
                string sql = "UPDATE ThuCung SET TenThuCung = @Ten, Loai = @Loai, Giong = @Giong, CanNang = @CanNang WHERE MaThuCung = @MaTC";
                SqlCommand cmd = new SqlCommand(sql, conn);
                cmd.Parameters.AddWithValue("@Ten", ten);
                cmd.Parameters.AddWithValue("@Loai", loai);
                cmd.Parameters.AddWithValue("@Giong", giong);
                cmd.Parameters.AddWithValue("@CanNang", canNang);
                cmd.Parameters.AddWithValue("@MaTC", maTC);

                conn.Open();
                cmd.ExecuteNonQuery();
            }

            gvThuCung.EditIndex = -1;
            lblThongBao.Text = "Cập nhật thông tin thú cưng thành công!";
            lblThongBao.CssClass = "text-success fw-semibold";
            LoadThuCung();
        }

        // XÓA THÚ CƯNG
        protected void gvThuCung_RowDeleting(object sender, GridViewDeleteEventArgs e)
        {
            int maTC = Convert.ToInt32(gvThuCung.DataKeys[e.RowIndex].Value);
            using (SqlConnection conn = new SqlConnection(strConn))
            {
                string sql = "DELETE FROM ThuCung WHERE MaThuCung = @MaTC";
                SqlCommand cmd = new SqlCommand(sql, conn);
                cmd.Parameters.AddWithValue("@MaTC", maTC);

                conn.Open();
                cmd.ExecuteNonQuery();
            }
            lblThongBao.Text = "Đã xóa thú cưng!";
            lblThongBao.CssClass = "text-warning fw-semibold";
            LoadThuCung();
        }
    }
}
