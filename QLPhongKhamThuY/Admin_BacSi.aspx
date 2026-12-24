<%@ Page Title="Quản lý bác sĩ" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Admin_BacSi.aspx.cs" Inherits="QLPhongKhamThuY.Admin_BacSi" %>

<asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="server">
    <style>
        .bs-heading { color: #0f766e; }
        .bs-panel { background: #f0fdfa; border: 1px solid #99f6e4; border-radius: 12px; }
    </style>
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <h2 class="fw-bold bs-heading mb-4"><i class="fa-solid fa-user-doctor me-2"></i>Quản lý bác sĩ</h2>
    <asp:Label ID="lblThongBao" runat="server" Visible="false" EnableViewState="false" />

    <asp:SqlDataSource ID="dsKhoa" runat="server"
        ConnectionString="<%$ ConnectionStrings:QLPhongKhamThuY %>"
        SelectCommand="SELECT MaKhoa, TenKhoa FROM ChuyenKhoa ORDER BY TenKhoa" />

    <div class="bs-panel p-3 p-md-4 mb-4">
        <h5 class="fw-bold mb-3"><asp:Label ID="lblTieuDeForm" runat="server" Text="Thêm bác sĩ mới" /></h5>
        <div class="row g-3">
            <div class="col-md-6">
                <asp:Label runat="server" AssociatedControlID="txtTenBS" CssClass="form-label fw-semibold" Text="Họ tên bác sĩ *" />
                <asp:TextBox ID="txtTenBS" runat="server" CssClass="form-control" MaxLength="100" />
            </div>
            <div class="col-md-6">
                <asp:Label runat="server" AssociatedControlID="ddlKhoa" CssClass="form-label fw-semibold" Text="Chuyên khoa *" />
                <asp:DropDownList ID="ddlKhoa" runat="server" CssClass="form-select" DataSourceID="dsKhoa"
                    DataTextField="TenKhoa" DataValueField="MaKhoa" AppendDataBoundItems="true">
                    <asp:ListItem Value="">-- Chọn chuyên khoa --</asp:ListItem>
                </asp:DropDownList>
            </div>
            <div class="col-md-6">
                <asp:Label runat="server" AssociatedControlID="txtChuyenMon" CssClass="form-label fw-semibold" Text="Chuyên môn" />
                <asp:TextBox ID="txtChuyenMon" runat="server" CssClass="form-control" MaxLength="150" />
            </div>
            <div class="col-md-6">
                <asp:Label runat="server" AssociatedControlID="txtSDT" CssClass="form-label fw-semibold" Text="Số điện thoại" />
                <asp:TextBox ID="txtSDT" runat="server" CssClass="form-control" MaxLength="15" placeholder="9–15 chữ số (không bắt buộc)" />
            </div>
            <div class="col-md-6">
                <asp:Label runat="server" AssociatedControlID="txtHinhAnh" CssClass="form-label fw-semibold" Text="Tên file ảnh" />
                <asp:TextBox ID="txtHinhAnh" runat="server" CssClass="form-control" MaxLength="255" placeholder="VD: bs1.jpg" />
                <small class="text-muted">Ảnh tùy chọn; đặt file trong thư mục Images. Nếu không có ảnh sẽ hiện biểu tượng bác sĩ.</small>
            </div>
        </div>
        <div class="d-flex gap-2 mt-3">
            <asp:Button ID="btnLuu" runat="server" Text="Thêm bác sĩ" CssClass="btn btn-success" OnClick="btnLuu_Click" />
            <asp:Button ID="btnHuy" runat="server" Text="Hủy sửa" CssClass="btn btn-outline-secondary" OnClick="btnHuy_Click" CausesValidation="false" Visible="false" />
        </div>
    </div>

    <h5 class="fw-bold mb-3">Danh sách bác sĩ</h5>
    <div class="row g-2 mb-3">
        <div class="col-md-7">
            <asp:TextBox ID="txtTimKiem" runat="server" CssClass="form-control" MaxLength="100" placeholder="Tìm theo tên, khoa, chuyên môn hoặc SĐT" />
        </div>
        <div class="col-auto">
            <asp:Button ID="btnTimKiem" runat="server" Text="Tìm kiếm" CssClass="btn btn-primary" OnClick="btnTimKiem_Click" CausesValidation="false" />
        </div>
        <div class="col-auto">
            <asp:Button ID="btnTatCa" runat="server" Text="Tất cả" CssClass="btn btn-outline-secondary" OnClick="btnTatCa_Click" CausesValidation="false" />
        </div>
    </div>

    <asp:SqlDataSource ID="dsBacSi" runat="server"
        ConnectionString="<%$ ConnectionStrings:QLPhongKhamThuY %>"
        CancelSelectOnNullParameter="false"
        SelectCommand="SELECT b.MaBS, b.TenBS, k.TenKhoa, b.ChuyenMon, b.SDT, b.HinhAnh FROM BacSi b INNER JOIN ChuyenKhoa k ON b.MaKhoa = k.MaKhoa
        WHERE COALESCE(@TuKhoa,N'') = N'' OR CHARINDEX(@TuKhoa,b.TenBS) > 0 OR CHARINDEX(@TuKhoa,k.TenKhoa) > 0 OR CHARINDEX(@TuKhoa,COALESCE(b.ChuyenMon,N'')) > 0 OR CHARINDEX(@TuKhoa,COALESCE(b.SDT,'')) > 0 ORDER BY b.MaBS DESC">
        <SelectParameters>
            <asp:ControlParameter Name="TuKhoa" ControlID="txtTimKiem" PropertyName="Text" Type="String" ConvertEmptyStringToNull="false" />
        </SelectParameters>
    </asp:SqlDataSource>

    <div class="table-responsive">
        <asp:GridView ID="gvBacSi" runat="server" DataSourceID="dsBacSi" DataKeyNames="MaBS" AutoGenerateColumns="false"
            CssClass="table table-hover table-bordered table-aspnet mb-0" AllowPaging="true" PageSize="10"
            EmptyDataText="Không tìm thấy bác sĩ." OnRowCommand="gvBacSi_RowCommand">
            <Columns>
                <asp:BoundField DataField="MaBS" HeaderText="Mã" />
                <asp:BoundField DataField="TenBS" HeaderText="Họ tên" />
                <asp:BoundField DataField="TenKhoa" HeaderText="Chuyên khoa" />
                <asp:BoundField DataField="ChuyenMon" HeaderText="Chuyên môn" />
                <asp:BoundField DataField="SDT" HeaderText="SĐT" />
                <asp:BoundField DataField="HinhAnh" HeaderText="Ảnh" />
                <asp:TemplateField HeaderText="Thao tác">
                    <ItemTemplate>
                        <div class="d-flex gap-1 justify-content-center">
                            <asp:LinkButton ID="lnkSua" runat="server" Text="Sửa" CssClass="btn btn-warning btn-sm"
                                CommandName="ChonSua" CommandArgument='<%# Eval("MaBS") %>' CausesValidation="false" />
                            <asp:LinkButton ID="lnkXoa" runat="server" Text="Xóa" CssClass="btn btn-danger btn-sm"
                                CommandName="ChonXoa" CommandArgument='<%# Eval("MaBS") %>' CausesValidation="false"
                                OnClientClick="return confirm('Bạn có chắc chắn muốn xóa bác sĩ này?');" />
                        </div>
                    </ItemTemplate>
                </asp:TemplateField>
            </Columns>
            <HeaderStyle CssClass="text-center" />
            <PagerStyle CssClass="text-center" />
        </asp:GridView>
    </div>
</asp:Content>
