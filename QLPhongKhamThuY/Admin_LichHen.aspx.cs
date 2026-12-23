using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI.WebControls;

namespace QLPhongKhamThuY
{
    public partial class Admin_LichHen : System.Web.UI.Page
    {
        string strConn = ConfigurationManager.ConnectionStrings["QLPhongKhamThuY"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            // Kiểm tra quyền Admin (muốn test tạm thì bỏ comment 2 dòng dưới)
            // Session["HoTen"] = "Quản Trị Viên";
            // Session["Quyen"] = "Admin";

            if (Session["Quyen"] == null || Session["Quyen"].ToString() != "Admin")
            {
                Response.Redirect("Default.aspx");
                return;
            }

            if (!IsPostBack)
            {
                LoadBoLocKhoa();
                LoadDanhSachLichHen();
            }
        }

        // Nạp danh sách Chuyên khoa vào Dropdown lọc
        void LoadBoLocKhoa()
        {
            using (SqlConnection conn = new SqlConnection(strConn))
            {
                string sql = "SELECT MaKhoa, TenKhoa FROM ChuyenKhoa";
                SqlDataAdapter da = new SqlDataAdapter(sql, conn);
                DataTable dt = new DataTable();
                da.Fill(dt);

                ddlLocKhoa.DataSource = dt;
                ddlLocKhoa.DataTextField = "TenKhoa";
                ddlLocKhoa.DataValueField = "MaKhoa";
                ddlLocKhoa.DataBind();

                // Thêm mục "Tất cả" lên đầu
                ddlLocKhoa.Items.Insert(0, new ListItem("-- Tất cả chuyên khoa --", ""));
            }
        }

        // Tải danh sách lịch hẹn (JOIN đầy đủ 6 bảng)
        void LoadDanhSachLichHen()
        {
            using (SqlConnection conn = new SqlConnection(strConn))
            {
                string sql = @"SELECT L.MaLichHen, TK.HoTen, T.TenThuCung, CK.TenKhoa,
                                      B.TenBS, D.TenDV, L.NgayKham, L.GioKham, L.TrangThai
                               FROM LichHen L
                               JOIN TaiKhoan TK ON L.MaTK = TK.MaTK
                               JOIN ThuCung T ON L.MaThuCung = T.MaThuCung
                               JOIN BacSi B ON L.MaBS = B.MaBS
                               JOIN ChuyenKhoa CK ON B.MaKhoa = CK.MaKhoa
                               JOIN DichVu D ON L.MaDV = D.MaDV
                               WHERE (@TrangThai = '' OR L.TrangThai = @TrangThai)
                                 AND (@MaKhoa = '' OR CK.MaKhoa = @MaKhoa)
                               ORDER BY L.MaLichHen DESC";
                SqlDataAdapter da = new SqlDataAdapter(sql, conn);
                da.SelectCommand.Parameters.AddWithValue("@TrangThai", ddlLocTrangThai.SelectedValue);
                da.SelectCommand.Parameters.AddWithValue("@MaKhoa", ddlLocKhoa.SelectedValue);
                DataTable dt = new DataTable();
                da.Fill(dt);

                gvLichHen.DataSource = dt;
                gvLichHen.DataBind();
            }
        }

        // Khi đổi bộ lọc Trạng thái hoặc Chuyên khoa
        protected void BoLoc_SelectedIndexChanged(object sender, EventArgs e)
        {
            LoadDanhSachLichHen();
        }

        // Xử lý 3 nút bấm: Duyệt / Xong / Hủy
        protected void gvLichHen_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            string trangThaiMoi = "";
            if (e.CommandName == "XacNhan") trangThaiMoi = "Đã xác nhận";
            else if (e.CommandName == "HoanThanh") trangThaiMoi = "Hoàn thành";
            else if (e.CommandName == "Huy") trangThaiMoi = "Đã hủy";

            if (trangThaiMoi != "")
            {
                int maLichHen = Convert.ToInt32(e.CommandArgument);
                using (SqlConnection conn = new SqlConnection(strConn))
                {
                    string sql = "UPDATE LichHen SET TrangThai = @TrangThai WHERE MaLichHen = @MaLichHen";
                    SqlCommand cmd = new SqlCommand(sql, conn);
                    cmd.Parameters.AddWithValue("@TrangThai", trangThaiMoi);
                    cmd.Parameters.AddWithValue("@MaLichHen", maLichHen);

                    conn.Open();
                    cmd.ExecuteNonQuery();
                }
                lblThongBao.ForeColor = System.Drawing.Color.Green;
                lblThongBao.Text = "Đã cập nhật lịch hẹn #" + maLichHen + " thành: " + trangThaiMoi;
                LoadDanhSachLichHen();
            }
        }

        // Xử lý nút Xóa lịch hẹn
        protected void gvLichHen_RowDeleting(object sender, GridViewDeleteEventArgs e)
        {
            int maLichHen = Convert.ToInt32(gvLichHen.DataKeys[e.RowIndex].Value);
            using (SqlConnection conn = new SqlConnection(strConn))
            {
                string sql = "DELETE FROM LichHen WHERE MaLichHen = @MaLichHen";
                SqlCommand cmd = new SqlCommand(sql, conn);
                cmd.Parameters.AddWithValue("@MaLichHen", maLichHen);

                conn.Open();
                cmd.ExecuteNonQuery();
            }
            lblThongBao.ForeColor = System.Drawing.Color.Green;
            lblThongBao.Text = "Đã xóa lịch hẹn #" + maLichHen;
            LoadDanhSachLichHen();
        }
    }
}