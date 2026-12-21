<%@ Page Title="Thú cưng của tôi" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="ThuCung.aspx.cs" Inherits="QLPhongKhamThuY.ThuCung" %>

<asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="server">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="d-flex justify-content-between align-items-center mb-4">
        <h3 class="fw-bold mb-0" style="color: #0f766e;">
            <i class="fa-solid fa-paw me-2"></i>QUẢN LÝ HỒ SƠ THÚ CƯNG
        </h3>
        <span class="badge bg-light text-dark border px-3 py-2">
            Chủ nuôi: <asp:Label ID="lblChuNuoi" runat="server" CssClass="fw-bold text-success"></asp:Label>
        </span>
    </div>

    <!-- FORM THÊM THÚ CƯNG MỚI -->
    <div class="card border-0 bg-light rounded-3 mb-4">
        <div class="card-body p-4">
            <h6 class="fw-bold text-uppercase mb-3" style="color: #0f766e;">
                <i class="fa-solid fa-circle-plus me-1"></i>Thêm thú cưng mới
            </h6>
            <div class="row g-3">
                <div class="col-md-3">
                    <label class="form-label fw-semibold">Tên thú cưng <span class="text-danger">*</span></label>
                    <asp:TextBox ID="txtTenThuCung" runat="server" CssClass="form-control" placeholder="VD: Milo, Bơ..."></asp:TextBox>
                    <asp:RequiredFieldValidator ID="rfvTen" runat="server" ControlToValidate="txtTenThuCung"
                        ErrorMessage="Nhập tên thú cưng!" CssClass="text-danger small" Display="Dynamic" ValidationGroup="ThemTC" />
                </div>

                <div class="col-md-3">
                    <label class="form-label fw-semibold">Loài <span class="text-danger">*</span></label>
                    <asp:DropDownList ID="ddlLoai" runat="server" CssClass="form-select">
                        <asp:ListItem Value="Chó">Chó</asp:ListItem>
                        <asp:ListItem Value="Mèo">Mèo</asp:ListItem>
                        <asp:ListItem Value="Khác">Khác (Hamster, Thỏ...)</asp:ListItem>
                    </asp:DropDownList>
                </div>

                <div class="col-md-3">
                    <label class="form-label fw-semibold">Giống loài</label>
                    <asp:TextBox ID="txtGiong" runat="server" CssClass="form-control" placeholder="VD: Poodle, Corgi..."></asp:TextBox>
                </div>

                <div class="col-md-3">
                    <label class="form-label fw-semibold">Cân nặng (kg) <span class="text-danger">*</span></label>
                    <asp:TextBox ID="txtCanNang" runat="server" CssClass="form-control" placeholder="VD: 4.5"></asp:TextBox>
                    <asp:RequiredFieldValidator ID="rfvCN" runat="server" ControlToValidate="txtCanNang"
                        ErrorMessage="Nhập cân nặng!" CssClass="text-danger small" Display="Dynamic" ValidationGroup="ThemTC" />
                    <asp:CompareValidator ID="cvCN" runat="server" ControlToValidate="txtCanNang" Operator="GreaterThan"
                        ValueToCompare="0" Type="Double" ErrorMessage="Cân nặng phải > 0!" CssClass="text-danger small" Display="Dynamic" ValidationGroup="ThemTC" />
                </div>

                <div class="col-12 d-flex align-items-center gap-3 mt-3">
                    <asp:Button ID="btnThem" runat="server" Text="Lưu thú cưng"
                        CssClass="btn text-white fw-semibold px-4" Style="background-color: #0f766e;"
                        ValidationGroup="ThemTC" OnClick="btnThem_Click" />
                    <asp:Label ID="lblThongBao" runat="server" CssClass="fw-semibold"></asp:Label>
                </div>
            </div>
        </div>
    </div>

    <!-- DANH SÁCH THÚ CƯNG -->
    <div class="table-responsive">
        <asp:GridView ID="gvThuCung" runat="server" AutoGenerateColumns="False" DataKeyNames="MaThuCung"
            CssClass="table table-bordered table-hover table-aspnet align-middle"
            EmptyDataText="Bạn chưa có hồ sơ thú cưng nào. Hãy thêm bé đầu tiên ở phía trên!"
            OnRowEditing="gvThuCung_RowEditing"
            OnRowCancelingEdit="gvThuCung_RowCancelingEdit"
            OnRowUpdating="gvThuCung_RowUpdating"
            OnRowDeleting="gvThuCung_RowDeleting">
            <Columns>
                <asp:BoundField DataField="MaThuCung" HeaderText="Mã TC" ReadOnly="True" ItemStyle-CssClass="text-center fw-bold" ItemStyle-Width="80px" />

                <asp:TemplateField HeaderText="Tên thú cưng">
                    <ItemTemplate>
                        <span class="fw-bold text-dark"><%# Eval("TenThuCung") %></span>
                    </ItemTemplate>
                    <EditItemTemplate>
                        <asp:TextBox ID="txtEditTen" runat="server" Text='<%# Bind("TenThuCung") %>' CssClass="form-control form-control-sm" />
                    </EditItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Loài" ItemStyle-CssClass="text-center">
                    <ItemTemplate>
                        <span class="badge bg-info text-dark"><%# Eval("Loai") %></span>
                    </ItemTemplate>
                    <EditItemTemplate>
                        <asp:DropDownList ID="ddlEditLoai" runat="server" SelectedValue='<%# Bind("Loai") %>' CssClass="form-select form-select-sm">
                            <asp:ListItem Value="Chó">Chó</asp:ListItem>
                            <asp:ListItem Value="Mèo">Mèo</asp:ListItem>
                            <asp:ListItem Value="Khác">Khác</asp:ListItem>
                        </asp:DropDownList>
                    </EditItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Giống">
                    <ItemTemplate><%# Eval("Giong") %></ItemTemplate>
                    <EditItemTemplate>
                        <asp:TextBox ID="txtEditGiong" runat="server" Text='<%# Bind("Giong") %>' CssClass="form-control form-control-sm" />
                    </EditItemTemplate>
                </asp:TemplateField>

                <asp:TemplateField HeaderText="Cân nặng (kg)" ItemStyle-CssClass="text-center">
                    <ItemTemplate><%# Eval("CanNang") %> kg</ItemTemplate>
                    <EditItemTemplate>
                        <asp:TextBox ID="txtEditCanNang" runat="server" Text='<%# Bind("CanNang") %>' CssClass="form-control form-control-sm" />
                    </EditItemTemplate>
                </asp:TemplateField>

                <asp:BoundField DataField="ChuSoHuu" HeaderText="Chủ sở hữu" ReadOnly="True" />

                <asp:TemplateField HeaderText="Thao tác" ItemStyle-CssClass="text-center" ItemStyle-Width="160px">
                    <ItemTemplate>
                        <asp:LinkButton ID="btnEdit" runat="server" CommandName="Edit" CssClass="btn btn-sm btn-outline-primary me-1">
                            <i class="fa-solid fa-pen"></i> Sửa
                        </asp:LinkButton>
                        <asp:LinkButton ID="btnDelete" runat="server" CommandName="Delete" CssClass="btn btn-sm btn-outline-danger"
                            OnClientClick="return confirm('Bạn có chắc muốn xóa hồ sơ thú cưng này?');">
                            <i class="fa-solid fa-trash"></i> Xóa
                        </asp:LinkButton>
                    </ItemTemplate>
                    <EditItemTemplate>
                        <asp:LinkButton ID="btnUpdate" runat="server" CommandName="Update" CssClass="btn btn-sm btn-success me-1">Lưu</asp:LinkButton>
                        <asp:LinkButton ID="btnCancel" runat="server" CommandName="Cancel" CssClass="btn btn-sm btn-secondary">Hủy</asp:LinkButton>
                    </EditItemTemplate>
                </asp:TemplateField>
            </Columns>
        </asp:GridView>
    </div>
</asp:Content>
