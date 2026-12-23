using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;

namespace QLPhongKhamThuY
{
    public partial class DatLich : System.Web.UI.Page
    {
        string strConn = ConfigurationManager.ConnectionStrings["QLPhongKhamThuY"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            // Kiểm tra đăng nhập (muốn test tạm khi SV 3 chưa xong thì bỏ comment 3 dòng dưới)
            // Session["MaTK"] = 2;
            // Session["HoTen"] = "Nguyễn Văn An";
            // Session["Quyen"] = "KhachHang";

            if (Session["MaTK"] == null)
            {
                pnlFormDatLich.Visible = false;
                lblThongBao.ForeColor = System.Drawing.Color.Red;
                lblThongBao.Text = "Vui lòng đăng nhập tài khoản khách hàng để đặt lịch khám!";
                return;
            }

            if (!IsPostBack)
            {
                LoadThuCung();
                LoadChuyenKhoa();
                LoadBacSiTheoKhoa(); // Nạp bác sĩ theo chuyên khoa đầu tiên
                LoadDichVu();
                LoadLichHenCuaToi();
                txtNgayKham.Text = DateTime.Now.ToString("yyyy-MM-dd");
            }
        }

        // 1. Nạp danh sách Thú cưng CỦA RIÊNG khách đang đăng nhập
        void LoadThuCung()
        {
            using (SqlConnection conn = new SqlConnection(strConn))
            {
                string sql = "SELECT MaThuCung, TenThuCung + ' (' + Loai + ')' AS HienThi FROM ThuCung WHERE MaTK = @MaTK";
                SqlDataAdapter da = new SqlDataAdapter(sql, conn);
                da.SelectCommand.Parameters.AddWithValue("@MaTK", Session["MaTK"]);
                DataTable dt = new DataTable();
                da.Fill(dt);

                ddlThuCung.DataSource = dt;
                ddlThuCung.DataTextField = "HienThi";
                ddlThuCung.DataValueField = "MaThuCung";
                ddlThuCung.DataBind();

                ddlThuCung.Items.Insert(0, new System.Web.UI.WebControls.ListItem("", ""));
            }
        }

        // 2. Nạp danh sách Chuyên khoa (từ bảng ChuyenKhoa)
        void LoadChuyenKhoa()
        {
            using (SqlConnection conn = new SqlConnection(strConn))
            {
                string sql = "SELECT MaKhoa, TenKhoa FROM ChuyenKhoa";
                SqlDataAdapter da = new SqlDataAdapter(sql, conn);
                DataTable dt = new DataTable();
                da.Fill(dt);

                ddlChuyenKhoa.DataSource = dt;
                ddlChuyenKhoa.DataTextField = "TenKhoa";
                ddlChuyenKhoa.DataValueField = "MaKhoa";
                ddlChuyenKhoa.DataBind();
            }
        }

        // 3. Lọc Bác sĩ theo MaKhoa đang chọn
        void LoadBacSiTheoKhoa()
        {
            if (string.IsNullOrEmpty(ddlChuyenKhoa.SelectedValue)) return;

            using (SqlConnection conn = new SqlConnection(strConn))
            {
                string sql = "SELECT MaBS, TenBS + ' - ' + ISNULL(ChuyenMon, '') AS HienThi FROM BacSi WHERE MaKhoa = @MaKhoa";
                SqlDataAdapter da = new SqlDataAdapter(sql, conn);
                da.SelectCommand.Parameters.AddWithValue("@MaKhoa", ddlChuyenKhoa.SelectedValue);
                DataTable dt = new DataTable();
                da.Fill(dt);

                ddlBacSi.DataSource = dt;
                ddlBacSi.DataTextField = "HienThi";
                ddlBacSi.DataValueField = "MaBS";
                ddlBacSi.DataBind();
            }
        }

        // Khi khách đổi Chuyên khoa -> tự nạp lại danh sách Bác sĩ
        protected void ddlChuyenKhoa_SelectedIndexChanged(object sender, EventArgs e)
        {
            LoadBacSiTheoKhoa();
        }

        // 4. Nạp danh sách Dịch vụ kèm đơn giá (và tự chọn nếu có ?MaDV=... trên URL)
        void LoadDichVu()
        {
            using (SqlConnection conn = new SqlConnection(strConn))
            {
                string sql = "SELECT MaDV, TenDV + ' (' + FORMAT(DonGia, 'N0') + N' đ)' AS HienThi FROM DichVu";
                SqlDataAdapter da = new SqlDataAdapter(sql, conn);
                DataTable dt = new DataTable();
                da.Fill(dt);

                ddlDichVu.DataSource = dt;
                ddlDichVu.DataTextField = "HienThi";
                ddlDichVu.DataValueField = "MaDV";
                ddlDichVu.DataBind();

                // Đọc mã dịch vụ từ trang DichVu.aspx truyền sang (ví dụ: DatLich.aspx?MaDV=3)
                string maDV = Request.QueryString["MaDV"];
                if (!string.IsNullOrEmpty(maDV) && ddlDichVu.Items.FindByValue(maDV) != null)
                {
                    ddlDichVu.SelectedValue = maDV;
                }
            }
        }

        // 5. Hiển thị lịch sử đặt lịch (JOIN thêm bảng ChuyenKhoa để hiện TenKhoa)
        void LoadLichHenCuaToi()
        {
            using (SqlConnection conn = new SqlConnection(strConn))
            {
                string sql = @"SELECT L.MaLichHen, T.TenThuCung, CK.TenKhoa, B.TenBS, D.TenDV,
                                      L.NgayKham, L.GioKham, L.TrangThai
                               FROM LichHen L
                               JOIN ThuCung T ON L.MaThuCung = T.MaThuCung
                               JOIN BacSi B ON L.MaBS = B.MaBS
                               JOIN ChuyenKhoa CK ON B.MaKhoa = CK.MaKhoa
                               JOIN DichVu D ON L.MaDV = D.MaDV
                               WHERE L.MaTK = @MaTK
                               ORDER BY L.MaLichHen DESC";
                SqlDataAdapter da = new SqlDataAdapter(sql, conn);
                da.SelectCommand.Parameters.AddWithValue("@MaTK", Session["MaTK"]);
                DataTable dt = new DataTable();
                da.Fill(dt);

                gvLichCuaToi.DataSource = dt;
                gvLichCuaToi.DataBind();
            }
        }

        // 6. Xử lý nút "Xác nhận đặt lịch"
        protected void btnDatLich_Click(object sender, EventArgs e)
        {
            if (string.IsNullOrEmpty(ddlBacSi.SelectedValue))
            {
                lblThongBao.ForeColor = System.Drawing.Color.Red;
                lblThongBao.Text = "Chuyên khoa này hiện chưa có bác sĩ!";
                return;
            }
            if (string.IsNullOrEmpty(txtNgayKham.Text))
            {
                lblThongBao.ForeColor = System.Drawing.Color.Red;
                lblThongBao.Text = "Vui lòng chọn ngày khám!";
                return;
            }

            int maThuCung = 0;

            using (SqlConnection conn = new SqlConnection(strConn))
            {
                conn.Open();

                // 1. Kiểm tra khách có TỰ NHẬP thú cưng mới không
                if (!string.IsNullOrWhiteSpace(txtTenThuCungMoi.Text))
                {
                    // Tự thêm vào bảng ThuCung và lấy ngay MaThuCung vừa tạo
                    string sqlThemTC = @"INSERT INTO ThuCung (MaTK, TenThuCung, Loai)
                                 VALUES (@MaTK, @TenThuCung, @Loai);
                                 SELECT SCOPE_IDENTITY();";
                    SqlCommand cmdTC = new SqlCommand(sqlThemTC, conn);
                    cmdTC.Parameters.AddWithValue("@MaTK", Session["MaTK"]);
                    cmdTC.Parameters.AddWithValue("@TenThuCung", txtTenThuCungMoi.Text.Trim());
                    cmdTC.Parameters.AddWithValue("@Loai", ddlLoaiMoi.SelectedValue);

                    maThuCung = Convert.ToInt32(cmdTC.ExecuteScalar());
                }
                else if (!string.IsNullOrEmpty(ddlThuCung.SelectedValue))
                {
                    // Không nhập mới -> dùng thú cưng đang chọn trong danh sách
                    maThuCung = Convert.ToInt32(ddlThuCung.SelectedValue);
                }
                else
                {
                    lblThongBao.ForeColor = System.Drawing.Color.Red;
                    lblThongBao.Text = "Vui lòng chọn thú cưng hoặc nhập tên thú cưng mới!";
                    return;
                }

                // 2. Thêm lịch hẹn với maThuCung vừa xác định
                string sql = @"INSERT INTO LichHen (MaTK, MaThuCung, MaBS, MaDV, NgayKham, GioKham, TrangThai)
                       VALUES (@MaTK, @MaThuCung, @MaBS, @MaDV, @NgayKham, @GioKham, N'Chờ duyệt')";
                SqlCommand cmd = new SqlCommand(sql, conn);
                cmd.Parameters.AddWithValue("@MaTK", Session["MaTK"]);
                cmd.Parameters.AddWithValue("@MaThuCung", maThuCung);
                cmd.Parameters.AddWithValue("@MaBS", ddlBacSi.SelectedValue);
                cmd.Parameters.AddWithValue("@MaDV", ddlDichVu.SelectedValue);
                cmd.Parameters.AddWithValue("@NgayKham", txtNgayKham.Text);
                cmd.Parameters.AddWithValue("@GioKham", ddlGioKham.SelectedValue);
                cmd.ExecuteNonQuery();
            }

            // Xóa trắng ô nhập mới và nạp lại danh sách
            txtTenThuCungMoi.Text = "";
            lblThongBao.ForeColor = System.Drawing.Color.Green;
            lblThongBao.Text = "Đặt lịch khám thành công! Trạng thái hiện tại: Chờ duyệt.";

            LoadThuCung();       // Để thú cưng mới hiện luôn trong danh sách chọn
            LoadLichHenCuaToi();
        }
    }
}