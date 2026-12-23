using System;
using System.Web.UI;

namespace QLPhongKhamThuY
{
    public partial class SiteMaster : MasterPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            // Kiểm tra xem người dùng đã đăng nhập chưa
            if (Session["HoTen"] != null)
            {
                // ĐÃ ĐĂNG NHẬP: ẩn nút Đăng nhập/Đăng ký, hiện lời chào và nút Đăng xuất
                pnlChuaDangNhap.Visible = false;
                pnlDaDangNhap.Visible = true;
                lblHoTen.Text = Session["HoTen"].ToString();

                // Phân quyền hiển thị menu
                if (Session["Quyen"] != null && Session["Quyen"].ToString() == "Admin")
                {
                    // Là Admin: hiện menu Quản trị, ẩn 2 menu riêng của khách
                    menuAdmin.Visible = true;
                    menuThuCung.Visible = false;
                    menuDatLich.Visible = false;
                }
                else
                {
                    // Là Khách hàng: hiện Thú cưng & Đặt lịch, ẩn menu Admin
                    menuAdmin.Visible = false;
                    menuThuCung.Visible = true;
                    menuDatLich.Visible = true;
                }
            }
            else
            {
                // CHƯA ĐĂNG NHẬP: chỉ hiện nút Đăng nhập / Đăng ký và Đặt lịch
                pnlChuaDangNhap.Visible = true;
                pnlDaDangNhap.Visible = false;
                menuThuCung.Visible = false;
                menuAdmin.Visible = false;
                menuDatLich.Visible = true;
            }
        }

        // Xử lý khi bấm nút "Đăng xuất"
        protected void btnDangXuat_Click(object sender, EventArgs e)
        {
            Session.Clear();      // Xóa toàn bộ thông tin đăng nhập
            Session.Abandon();    // Hủy phiên làm việc
            Response.Redirect("Default.aspx"); // Quay về trang chủ
        }
    }
}