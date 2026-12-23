<%@ Page Title="Quản lý Dịch vụ" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Admin_DichVu.aspx.cs" Inherits="QLPhongKhamThuY.Admin_DichVu" %>

<asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="server">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <h3 class="fw-bold text-success mb-3"><i class="fa-solid fa-briefcase-medical me-2"></i>Quản lý dịch vụ</h3>

    <!-- Thông báo kết quả thao tác -->
    <asp:Label ID="lblThongBao" runat="server" EnableViewState="false"></asp:Label>

    <!-- ===== NGUỒN DỮ LIỆU: bảng DichVu (Chọn / Thêm / Sửa / Xóa) ===== -->
    <asp:SqlDataSource ID="dsDichVu" runat="server"
        ConnectionString="<%$ ConnectionStrings:QLPhongKhamThuYConnectionString %>"
        SelectCommand="SELECT MaDV, TenDV, DonGia, MoTa FROM DichVu WHERE TenDV LIKE N'%' + @TuKhoa + N'%' ORDER BY MaDV"
        InsertCommand="INSERT INTO DichVu (TenDV, DonGia, MoTa) VALUES (@TenDV, @DonGia, @MoTa)"
        UpdateCommand="UPDATE DichVu SET TenDV = @TenDV, DonGia = @DonGia, MoTa = @MoTa WHERE MaDV = @MaDV"
        DeleteCommand="DELETE FROM DichVu WHERE MaDV = @MaDV"
        OnDeleted="dsDichVu_Deleted" OnUpdated="dsDichVu_Updated">
        <SelectParameters>
            <asp:ControlParameter Name="TuKhoa" ControlID="txtTimKiem" PropertyName="Text"
                Type="String" DefaultValue="" ConvertEmptyStringToNull="false" />
        </SelectParameters>
        <InsertParameters>
            <asp:Parameter Name="TenDV" Type="String" />
            <asp:Parameter Name="DonGia" Type="Decimal" />
            <asp:Parameter Name="MoTa" Type="String" ConvertEmptyStringToNull="false" />
        </InsertParameters>
        <UpdateParameters>
            <asp:Parameter Name="TenDV" Type="String" />
            <asp:Parameter Name="DonGia" Type="Decimal" />
            <asp:Parameter Name="MoTa" Type="String" ConvertEmptyStringToNull="false" />
            <asp:Parameter Name="MaDV" Type="Int32" />
        </UpdateParameters>
        <DeleteParameters>
            <asp:Parameter Name="MaDV" Type="Int32" />
        </DeleteParameters>
    </asp:SqlDataSource>

    <!-- ===== THANH TÌM KIẾM ===== -->
    <div class="input-group mb-3" style="max-width: 520px;">
        <asp:TextBox ID="txtTimKiem" runat="server" CssClass="form-control" placeholder="Nhập tên dịch vụ cần tìm..."></asp:TextBox>
        <asp:Button ID="btnTimKiem" runat="server" Text="Tìm kiếm" CssClass="btn btn-success"
            CausesValidation="false" OnClick="btnTimKiem_Click" />
        <asp:Button ID="btnTatCa" runat="server" Text="Hiện tất cả" CssClass="btn btn-outline-secondary"
            CausesValidation="false" OnClick="btnTatCa_Click" />
    </div>

    <!-- ===== BẢNG DANH SÁCH (GridView) ===== -->
    <asp:GridView ID="gvDichVu" runat="server" DataSourceID="dsDichVu" DataKeyNames="MaDV"
        AutoGenerateColumns="False" AllowPaging="True" PageSize="10"
        CssClass="table table-bordered table-hover table-aspnet" GridLines="None"
        EmptyDataText="Không tìm thấy dịch vụ nào.">
        <Columns>
            <asp:BoundField DataField="MaDV" HeaderText="Mã DV" ReadOnly="True" ItemStyle-Width="80px" ItemStyle-CssClass="text-center" />

            <asp:TemplateField HeaderText="Tên dịch vụ">
                <ItemTemplate><%# Eval("TenDV") %></ItemTemplate>
                <EditItemTemplate>
                    <asp:TextBox ID="txtSuaTen" runat="server" CssClass="form-control" MaxLength="150" Text='<%# Bind("TenDV") %>'></asp:TextBox>
                    <asp:RequiredFieldValidator runat="server" ControlToValidate="txtSuaTen" ValidationGroup="Sua"
                        ErrorMessage="Nhập tên dịch vụ" CssClass="text-danger small" Display="Dynamic" />
                </EditItemTemplate>
            </asp:TemplateField>

            <asp:TemplateField HeaderText="Đơn giá (VNĐ)">
                <ItemTemplate><%# Eval("DonGia", "{0:N0}") %></ItemTemplate>
                <EditItemTemplate>
                    <asp:TextBox ID="txtSuaGia" runat="server" CssClass="form-control" Text='<%# Bind("DonGia", "{0:0}") %>'></asp:TextBox>
                    <asp:RequiredFieldValidator runat="server" ControlToValidate="txtSuaGia" ValidationGroup="Sua"
                        ErrorMessage="Nhập đơn giá" CssClass="text-danger small" Display="Dynamic" />
                    <asp:RangeValidator runat="server" ControlToValidate="txtSuaGia" ValidationGroup="Sua"
                        Type="Double" MinimumValue="0" MaximumValue="999999999999"
                        ErrorMessage="Đơn giá phải là số ≥ 0" CssClass="text-danger small" Display="Dynamic" />
                </EditItemTemplate>
                <ItemStyle HorizontalAlign="Right" />
            </asp:TemplateField>

            <asp:TemplateField HeaderText="Mô tả">
                <ItemTemplate><%# Eval("MoTa") %></ItemTemplate>
                <EditItemTemplate>
                    <asp:TextBox ID="txtSuaMoTa" runat="server" CssClass="form-control" MaxLength="500" TextMode="MultiLine" Rows="2" Text='<%# Bind("MoTa") %>'></asp:TextBox>
                </EditItemTemplate>
            </asp:TemplateField>

            <asp:TemplateField HeaderText="Thao tác" ItemStyle-Width="170px" ItemStyle-CssClass="text-center">
                <ItemTemplate>
                    <asp:LinkButton runat="server" CommandName="Edit" CausesValidation="false" CssClass="btn btn-primary btn-sm">
                        <i class="fa-solid fa-pen me-1"></i>Sửa</asp:LinkButton>
                    <asp:LinkButton runat="server" CommandName="Delete" CausesValidation="false" CssClass="btn btn-danger btn-sm"
                        OnClientClick="return confirm('Bạn có chắc muốn xóa dịch vụ này?');">
                        <i class="fa-solid fa-trash me-1"></i>Xóa</asp:LinkButton>
                </ItemTemplate>
                <EditItemTemplate>
                    <asp:LinkButton runat="server" CommandName="Update" ValidationGroup="Sua" CssClass="btn btn-success btn-sm">
                        <i class="fa-solid fa-floppy-disk me-1"></i>Lưu</asp:LinkButton>
                    <asp:LinkButton runat="server" CommandName="Cancel" CausesValidation="false" CssClass="btn btn-secondary btn-sm">
                        <i class="fa-solid fa-xmark me-1"></i>Hủy</asp:LinkButton>
                </EditItemTemplate>
            </asp:TemplateField>
        </Columns>
        <PagerStyle HorizontalAlign="Center" />
    </asp:GridView>

    <!-- ===== FORM THÊM DỊCH VỤ MỚI ===== -->
    <div class="card mt-4">
        <div class="card-header bg-success text-white fw-bold">
            <i class="fa-solid fa-plus me-1"></i>Thêm dịch vụ mới
        </div>
        <div class="card-body">
            <div class="row g-3">
                <div class="col-md-5">
                    <label class="form-label">Tên dịch vụ</label>
                    <asp:TextBox ID="txtTenDV" runat="server" CssClass="form-control" MaxLength="150" placeholder="Nhập tên dịch vụ"></asp:TextBox>
                    <asp:RequiredFieldValidator runat="server" ControlToValidate="txtTenDV" ValidationGroup="Them"
                        ErrorMessage="Vui lòng nhập tên dịch vụ" CssClass="text-danger small" Display="Dynamic" />
                </div>
                <div class="col-md-3">
                    <label class="form-label">Đơn giá (VNĐ)</label>
                    <asp:TextBox ID="txtDonGia" runat="server" CssClass="form-control" placeholder="Ví dụ: 150000"></asp:TextBox>
                    <asp:RequiredFieldValidator runat="server" ControlToValidate="txtDonGia" ValidationGroup="Them"
                        ErrorMessage="Vui lòng nhập đơn giá" CssClass="text-danger small" Display="Dynamic" />
                    <asp:RangeValidator runat="server" ControlToValidate="txtDonGia" ValidationGroup="Them"
                        Type="Double" MinimumValue="0" MaximumValue="999999999999"
                        ErrorMessage="Đơn giá phải là số ≥ 0" CssClass="text-danger small" Display="Dynamic" />
                </div>
                <div class="col-md-4">
                    <label class="form-label">Mô tả</label>
                    <asp:TextBox ID="txtMoTa" runat="server" CssClass="form-control" MaxLength="500" TextMode="MultiLine" Rows="2" placeholder="Nhập mô tả dịch vụ..."></asp:TextBox>
                </div>
            </div>
            <div class="mt-3">
                <asp:Button ID="btnThem" runat="server" Text="Thêm dịch vụ" CssClass="btn btn-success"
                    ValidationGroup="Them" OnClick="btnThem_Click" />
            </div>
        </div>
    </div>
</asp:Content>
