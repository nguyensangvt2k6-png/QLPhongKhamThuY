<%@ Page Title="Đặt lịch khám" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="DatLich.aspx.cs" Inherits="QLPhongKhamThuY.DatLich" %>

<asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="server">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <h3 class="text-center fw-bold text-success mb-4">
        <i class="fa-solid fa-calendar-check me-2"></i>ĐẶT LỊCH KHÁM THÚ CƯNG
    </h3>

    <!-- Hộp thông báo lỗi / thành công -->
    <asp:Label ID="lblThongBao" runat="server" CssClass="d-block text-center fw-bold mb-3"></asp:Label>

    <!-- Form đặt lịch (chỉ hiện khi đã đăng nhập) -->
    <asp:Panel ID="pnlFormDatLich" runat="server" CssClass="row g-3 justify-content-center">
        <div class="col-md-8">
            <div class="row g-3">
                <!-- Chọn thú cưng có sẵn HOẶC tự nhập thú cưng mới -->
            <div class="col-md-12">
                <label class="form-label fw-semibold">Chọn thú cưng có sẵn:</label>
                <asp:DropDownList ID="ddlThuCung" runat="server" CssClass="form-select"></asp:DropDownList>
                <div class="form-text text-muted">Hoặc nếu chưa có trong danh sách, tự nhập ở ô bên dưới:</div>
            </div>

            <div class="col-md-8">
                <label class="form-label fw-semibold">Tên thú cưng mới (nếu tự nhập):</label>
                <asp:TextBox ID="txtTenThuCungMoi" runat="server" CssClass="form-control" placeholder="Ví dụ: Lu, Mun, Kem..."></asp:TextBox>
            </div>

            <div class="col-md-4">
                <label class="form-label fw-semibold">Loài:</label>
                <asp:DropDownList ID="ddlLoaiMoi" runat="server" CssClass="form-select">
                    <asp:ListItem Value="Chó">Chó</asp:ListItem>
                    <asp:ListItem Value="Mèo">Mèo</asp:ListItem>
                    <asp:ListItem Value="Khác">Khác</asp:ListItem>
                </asp:DropDownList>
            </div>

                <!-- Chọn chuyên khoa (AutoPostBack để tự lọc bác sĩ bên cạnh) -->
                <div class="col-md-6">
                    <label class="form-label fw-semibold">Chọn chuyên khoa:</label>
                    <asp:DropDownList ID="ddlChuyenKhoa" runat="server" CssClass="form-select"
                        AutoPostBack="true" OnSelectedIndexChanged="ddlChuyenKhoa_SelectedIndexChanged">
                    </asp:DropDownList>
                </div>

                <!-- Chọn bác sĩ (tự thay đổi theo chuyên khoa đã chọn) -->
                <div class="col-md-6">
                    <label class="form-label fw-semibold">Chọn bác sĩ:</label>
                    <asp:DropDownList ID="ddlBacSi" runat="server" CssClass="form-select"></asp:DropDownList>
                </div>

                <!-- Chọn dịch vụ -->
                <div class="col-md-12">
                    <label class="form-label fw-semibold">Chọn dịch vụ:</label>
                    <asp:DropDownList ID="ddlDichVu" runat="server" CssClass="form-select"></asp:DropDownList>
                </div>

                <!-- Chọn ngày khám -->
                <div class="col-md-6">
                    <label class="form-label fw-semibold">Ngày khám:</label>
                    <asp:TextBox ID="txtNgayKham" runat="server" TextMode="Date" CssClass="form-control"></asp:TextBox>
                </div>

                <!-- Chọn giờ khám -->
                <div class="col-md-6">
                    <label class="form-label fw-semibold">Giờ khám:</label>
                    <asp:DropDownList ID="ddlGioKham" runat="server" CssClass="form-select">
                    <asp:ListItem Value="08:00">08:00</asp:ListItem>
                    <asp:ListItem Value="08:30">08:30</asp:ListItem>
                    <asp:ListItem Value="09:00">09:00</asp:ListItem>
                    <asp:ListItem Value="09:30">09:30</asp:ListItem>
                    <asp:ListItem Value="10:00">10:00</asp:ListItem>
                    <asp:ListItem Value="10:30">10:30</asp:ListItem>
                    <asp:ListItem Value="14:00">14:00</asp:ListItem>
                    <asp:ListItem Value="14:30">14:30</asp:ListItem>
                    <asp:ListItem Value="15:00">15:00</asp:ListItem>
                    <asp:ListItem Value="16:00">16:00</asp:ListItem>
                    <asp:ListItem Value="16:30">16:30</asp:ListItem>
                    <asp:ListItem Value="17:00">17:00</asp:ListItem>
                    <asp:ListItem Value="17:30">17:30</asp:ListItem>
                    <asp:ListItem Value="18:00">18:00</asp:ListItem>
                    <asp:ListItem Value="18:30">18:30</asp:ListItem>
                    <asp:ListItem Value="19:00">19:00</asp:ListItem>
                    <asp:ListItem Value="19:30">19:30</asp:ListItem>
                    <asp:ListItem Value="20:00">20:00</asp:ListItem>
                    <asp:ListItem Value="20:30">20:30</asp:ListItem>
                    <asp:ListItem Value="21:00">21:00</asp:ListItem>
                    <asp:ListItem Value="21:30">21:30</asp:ListItem>
                </asp:DropDownList>
                </div>

                <!-- Nút xác nhận -->
                <div class="col-12 text-center mt-4">
                    <asp:Button ID="btnDatLich" runat="server" Text="Xác nhận đặt lịch"
                        CssClass="btn btn-success px-5 py-2 fw-bold" OnClick="btnDatLich_Click" />
                </div>
            </div>
        </div>
    </asp:Panel>

    <!-- Bảng hiển thị lịch hẹn của chính khách hàng đó -->
    <hr class="my-5" />
    <h5 class="fw-bold text-secondary mb-3">
        <i class="fa-solid fa-clock-rotate-left me-2"></i>Lịch hẹn của tôi
    </h5>
    <div class="table-responsive">
        <asp:GridView ID="gvLichCuaToi" runat="server" AutoGenerateColumns="False"
            CssClass="table table-bordered table-hover table-aspnet" EmptyDataText="Bạn chưa có lịch hẹn nào.">
            <Columns>
                <asp:BoundField DataField="MaLichHen" HeaderText="Mã" ItemStyle-HorizontalAlign="Center" />
                <asp:BoundField DataField="TenThuCung" HeaderText="Thú cưng" />
                <asp:BoundField DataField="TenKhoa" HeaderText="Chuyên khoa" />
                <asp:BoundField DataField="TenBS" HeaderText="Bác sĩ" />
                <asp:BoundField DataField="TenDV" HeaderText="Dịch vụ" />
                <asp:BoundField DataField="NgayKham" HeaderText="Ngày khám" DataFormatString="{0:dd/MM/yyyy}" ItemStyle-HorizontalAlign="Center" />
                <asp:BoundField DataField="GioKham" HeaderText="Giờ khám" ItemStyle-HorizontalAlign="Center" />
                <asp:BoundField DataField="TrangThai" HeaderText="Trạng thái" ItemStyle-HorizontalAlign="Center" ItemStyle-Font-Bold="true" />
            </Columns>
        </asp:GridView>
    </div>
</asp:Content>