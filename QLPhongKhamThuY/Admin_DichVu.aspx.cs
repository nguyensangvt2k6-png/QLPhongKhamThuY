using System;
using System.Globalization;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace QLPhongKhamThuY
{
    // [SV 1] Trang Admin: Thêm / Sửa / Xóa / Tìm kiếm Dịch vụ (bảng DichVu)
    public partial class Admin_DichVu : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            // Chỉ cho phép tài khoản có quyền Admin (Session do trang Đăng nhập của SV 3 tạo ra)
            if (Session["Quyen"] == null || Session["Quyen"].ToString() != "Admin")
            {
                Response.Redirect("DangNhap.aspx");
            }
        }

        // ---------- TÌM KIẾM ----------
        protected void btnTimKiem_Click(object sender, EventArgs e)
        {
            gvDichVu.PageIndex = 0;   // quay về trang đầu của kết quả
            gvDichVu.DataBind();
        }

        protected void btnTatCa_Click(object sender, EventArgs e)
        {
            txtTimKiem.Text = "";
            gvDichVu.PageIndex = 0;
            gvDichVu.DataBind();
        }

        // ---------- THÊM ----------
        protected void btnThem_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;

            decimal donGia;
            if (!decimal.TryParse(txtDonGia.Text.Trim(), NumberStyles.Number, CultureInfo.CurrentCulture, out donGia))
            {
                HienThongBao("Đơn giá không hợp lệ.", false);
                return;
            }

            dsDichVu.InsertParameters["TenDV"].DefaultValue = txtTenDV.Text.Trim();
            dsDichVu.InsertParameters["DonGia"].DefaultValue = donGia.ToString(CultureInfo.InvariantCulture);
            dsDichVu.InsertParameters["MoTa"].DefaultValue = txtMoTa.Text.Trim();
            dsDichVu.Insert();

            txtTenDV.Text = "";
            txtDonGia.Text = "";
            txtMoTa.Text = "";
            gvDichVu.DataBind();
            HienThongBao("Đã thêm dịch vụ mới.", true);
        }

        // ---------- SỬA ----------
        protected void dsDichVu_Updated(object sender, SqlDataSourceStatusEventArgs e)
        {
            if (e.Exception != null)
            {
                e.ExceptionHandled = true;
                HienThongBao("Không thể cập nhật dịch vụ: " + e.Exception.Message, false);
            }
            else
            {
                HienThongBao("Đã cập nhật dịch vụ.", true);
            }
        }

        // ---------- XÓA ----------
        protected void dsDichVu_Deleted(object sender, SqlDataSourceStatusEventArgs e)
        {
            if (e.Exception != null)
            {
                // Lỗi khóa ngoại: dịch vụ đã được dùng trong bảng LichHen nên không xóa được
                e.ExceptionHandled = true;
                HienThongBao("Không thể xóa: dịch vụ này đã có trong lịch hẹn.", false);
            }
            else
            {
                HienThongBao("Đã xóa dịch vụ.", true);
            }
        }

        private void HienThongBao(string noiDung, bool thanhCong)
        {
            lblThongBao.Text = "<div class=\"alert " + (thanhCong ? "alert-success" : "alert-danger") + "\">"
                               + Server.HtmlEncode(noiDung) + "</div>";
        }
    }
}
