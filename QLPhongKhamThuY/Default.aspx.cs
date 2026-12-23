using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;

namespace QLPhongKhamThuY
{
    public partial class _Default : System.Web.UI.Page
    {
        string strConn = ConfigurationManager.ConnectionStrings["QLPhongKhamThuY"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                LoadThongKe();
                LoadDichVuNoiBat();
                LoadBacSiTieuBieu();
            }
        }

        // 1. Đếm số liệu thống kê nhanh từ CSDL
        void LoadThongKe()
        {
            using (SqlConnection conn = new SqlConnection(strConn))
            {
                conn.Open();
                lblSoBacSi.Text = new SqlCommand("SELECT COUNT(*) FROM BacSi", conn).ExecuteScalar().ToString();
                lblSoDichVu.Text = new SqlCommand("SELECT COUNT(*) FROM DichVu", conn).ExecuteScalar().ToString();
                lblSoThuCung.Text = new SqlCommand("SELECT COUNT(*) FROM ThuCung", conn).ExecuteScalar().ToString();
                lblSoLichHen.Text = new SqlCommand("SELECT COUNT(*) FROM LichHen", conn).ExecuteScalar().ToString();
            }
        }

        // 2. Lấy 3 dịch vụ đầu tiên trong bảng DichVu
        void LoadDichVuNoiBat()
        {
            using (SqlConnection conn = new SqlConnection(strConn))
            {
                string sql = "SELECT TOP 3 MaDV, TenDV, DonGia, MoTa FROM DichVu ORDER BY MaDV";
                SqlDataAdapter da = new SqlDataAdapter(sql, conn);
                DataTable dt = new DataTable();
                da.Fill(dt);

                rptDichVu.DataSource = dt;
                rptDichVu.DataBind();
            }
        }

        // 3. Lấy 3 bác sĩ tiêu biểu kèm tên chuyên khoa
        void LoadBacSiTieuBieu()
        {
            using (SqlConnection conn = new SqlConnection(strConn))
            {
                string sql = @"SELECT TOP 3 bs.TenBS, ck.TenKhoa AS TenCK, bs.ChuyenMon
                       FROM BacSi bs
                       INNER JOIN ChuyenKhoa ck ON bs.MaKhoa = ck.MaKhoa
                       ORDER BY bs.MaBS";
                SqlDataAdapter da = new SqlDataAdapter(sql, conn);
                DataTable dt = new DataTable();
                da.Fill(dt);

                rptBacSi.DataSource = dt;
                rptBacSi.DataBind();
            }
        }
    }
}