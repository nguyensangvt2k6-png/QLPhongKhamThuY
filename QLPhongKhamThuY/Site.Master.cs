using System;
using System.Web.UI;

namespace QLPhongKhamThuY // Đổi tên này cho giống tên Project của nhóm bạn
{
    public partial class SiteMaster : MasterPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            // Kiểm tra xem người dùng đã đăng nhập chưa (dựa vào Session từ trang DangNhap.aspx của SV 3)
            if (Session["HoTen"] != null)
            {
                // ĐÃ ĐĂNG NHẬP: ẩn nút Đăng nhập/Đăng ký, hiện lời chào và nút Đăng xuất
                pnlChuaDangNhap.Visible = false;
                pnlDaDangNhap.Visible = true;
                lblHoTen.Text = Server.HtmlEncode(Convert.ToString(Session["HoTen"]));

                // Hiện menu "Thú cưng của tôi"
                menuThuCung.Visible = true;

                // Nếu quyền là "Admin" thì mới hiện menu Quản trị Admin
                if (Session["Quyen"] != null && Session["Quyen"].ToString() == "Admin")
                {
                    menuAdmin.Visible = true;
                }
                else
                {
                    menuAdmin.Visible = false;
                }
            }
            else
            {
                // CHƯA ĐĂNG NHẬP: chỉ hiện nút Đăng nhập / Đăng ký
                pnlChuaDangNhap.Visible = true;
                pnlDaDangNhap.Visible = false;
                menuThuCung.Visible = false;
                menuAdmin.Visible = false;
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