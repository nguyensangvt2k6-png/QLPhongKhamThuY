using System;
using System.IO;
using System.Text.RegularExpressions;
using System.Web.UI;

namespace QLPhongKhamThuY
{
    public partial class BacSi : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
        }

        protected string GetImageUrl(object value)
        {
            string file = Convert.ToString(value);
            if (!Regex.IsMatch(file, @"\A[A-Za-z0-9_-]+\.(jpg|jpeg|png|webp)\z", RegexOptions.IgnoreCase))
                return "";
            string path = "~/Images/" + file;
            return File.Exists(Server.MapPath(path)) ? path : "";
        }
    }
}
