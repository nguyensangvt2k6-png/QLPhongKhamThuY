<%@ Page Title="Quản lý Lịch hẹn" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Admin_LichHen.aspx.cs" Inherits="QLPhongKhamThuY.Admin_LichHen" %>

<asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="server">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <h3 class="text-center fw-bold text-primary mb-4">
        <i class="fa-solid fa-calendar-days me-2"></i>QUẢN LÝ &amp; DUYỆT LỊCH HẸN (ADMIN)
    </h3>

    <asp:Label ID="lblThongBao" runat="server" CssClass="d-block text-center fw-bold mb-3"></asp:Label>

    <!-- Bộ lọc theo trạng thái và chuyên khoa -->
    <div class="row mb-3 g-2 align-items-center">
        <div class="col-md-4">
            <label class="form-label small fw-semibold mb-1">Lọc theo trạng thái:</label>
            <asp:DropDownList ID="ddlLocTrangThai" runat="server" CssClass="form-select"
                AutoPostBack="true" OnSelectedIndexChanged="BoLoc_SelectedIndexChanged">
                <asp:ListItem Value="">-- Tất cả trạng thái --</asp:ListItem>
                <asp:ListItem Value="Chờ duyệt">Chờ duyệt</asp:ListItem>
                <asp:ListItem Value="Đã xác nhận">Đã xác nhận</asp:ListItem>
                <asp:ListItem Value="Hoàn thành">Hoàn thành</asp:ListItem>
                <asp:ListItem Value="Đã hủy">Đã hủy</asp:ListItem>
            </asp:DropDownList>
        </div>
        <div class="col-md-4">
            <label class="form-label small fw-semibold mb-1">Lọc theo chuyên khoa:</label>
            <asp:DropDownList ID="ddlLocKhoa" runat="server" CssClass="form-select"
                AutoPostBack="true" OnSelectedIndexChanged="BoLoc_SelectedIndexChanged">
            </asp:DropDownList>
        </div>
    </div>

    <!-- Bảng danh sách lịch hẹn -->
    <div class="table-responsive">
        <asp:GridView ID="gvLichHen" runat="server" AutoGenerateColumns="False"
            DataKeyNames="MaLichHen"
            CssClass="table table-bordered table-hover table-aspnet"
            OnRowCommand="gvLichHen_RowCommand"
            OnRowDeleting="gvLichHen_RowDeleting"
            EmptyDataText="Không có lịch hẹn nào phù hợp.">
            <Columns>
                <asp:BoundField DataField="MaLichHen" HeaderText="Mã" ItemStyle-HorizontalAlign="Center" />
                <asp:BoundField DataField="HoTen" HeaderText="Khách hàng" />
                <asp:BoundField DataField="TenThuCung" HeaderText="Thú cưng" />
                <asp:BoundField DataField="TenKhoa" HeaderText="Chuyên khoa" />
                <asp:BoundField DataField="TenBS" HeaderText="Bác sĩ" />
                <asp:BoundField DataField="TenDV" HeaderText="Dịch vụ" />
                <asp:BoundField DataField="NgayKham" HeaderText="Ngày" DataFormatString="{0:dd/MM/yyyy}" ItemStyle-HorizontalAlign="Center" />
                <asp:BoundField DataField="GioKham" HeaderText="Giờ" ItemStyle-HorizontalAlign="Center" />
                <asp:BoundField DataField="TrangThai" HeaderText="Trạng thái" ItemStyle-HorizontalAlign="Center" ItemStyle-Font-Bold="true" />

                <asp:TemplateField HeaderText="Thao tác" ItemStyle-HorizontalAlign="Center" ItemStyle-Width="230px">
                    <ItemTemplate>
                        <asp:Button ID="btnXacNhan" runat="server" Text="Duyệt" CssClass="btn btn-success btn-sm"
                            CommandName="XacNhan" CommandArgument='<%# Eval("MaLichHen") %>' />
                        <asp:Button ID="btnHoanThanh" runat="server" Text="Xong" CssClass="btn btn-primary btn-sm"
                            CommandName="HoanThanh" CommandArgument='<%# Eval("MaLichHen") %>' />
                        <asp:Button ID="btnHuy" runat="server" Text="Hủy" CssClass="btn btn-warning btn-sm"
                            CommandName="Huy" CommandArgument='<%# Eval("MaLichHen") %>' />
                        <asp:Button ID="btnXoa" runat="server" Text="Xóa" CssClass="btn btn-danger btn-sm"
                            CommandName="Delete" OnClientClick="return confirm('Bạn chắc chắn muốn xóa lịch hẹn này?');" />
                    </ItemTemplate>
                </asp:TemplateField>
            </Columns>
        </asp:GridView>
    </div>
</asp:Content>