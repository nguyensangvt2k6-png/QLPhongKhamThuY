using System;
using System.Web.UI;

namespace QLPhongKhamThuY
{
    // [SV 1] Trang Dịch vụ (khách hàng xem): dữ liệu lấy từ SqlDataSource, hiển thị bằng Repeater
    public partial class DichVu : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            // Trang chỉ đọc dữ liệu nên không cần xử lý thêm
        }
    }
}
