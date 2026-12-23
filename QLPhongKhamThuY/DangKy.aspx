<%@ Page Title="Đăng ký tài khoản" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="DangKy.aspx.cs" Inherits="QLPhongKhamThuY.DangKy" %>

<asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="server">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="row justify-content-center my-4">
        <div class="col-md-6">
            <div class="card border-0 shadow-sm rounded-4">
                <div class="card-header text-white text-center py-3 rounded-top-4" style="background: linear-gradient(90deg, #0f766e, #14b8a6);">
                    <h4 class="mb-0 fw-bold"><i class="fa-solid fa-user-plus me-2"></i>ĐĂNG KÝ TÀI KHOẢN KHÁCH HÀNG</h4>
                </div>
                <div class="card-body p-4">
                    <div class="row g-3">
                        <div class="col-md-6">
                            <label class="form-label fw-semibold">Họ và tên <span class="text-danger">*</span></label>
                            <asp:TextBox ID="txtHoTen" runat="server" MaxLength="100" CssClass="form-control" placeholder="VD: Nguyễn Văn An"></asp:TextBox>
                            <asp:RequiredFieldValidator ID="rfvHoTen" runat="server" ControlToValidate="txtHoTen"
                                ErrorMessage="Vui lòng nhập họ tên!" CssClass="text-danger small" Display="Dynamic" />
                        </div>

                        <div class="col-md-6">
                            <label class="form-label fw-semibold">Số điện thoại <span class="text-danger">*</span></label>
                            <asp:TextBox ID="txtSDT" runat="server" MaxLength="15" CssClass="form-control" placeholder="VD: 0901234567"></asp:TextBox>
                            <asp:RequiredFieldValidator ID="rfvSDT" runat="server" ControlToValidate="txtSDT"
                                ErrorMessage="Vui lòng nhập SĐT!" CssClass="text-danger small" Display="Dynamic" />
                        </div>

                        <div class="col-12">
                            <label class="form-label fw-semibold">Tên đăng nhập <span class="text-danger">*</span></label>
                            <asp:TextBox ID="txtTenDangNhap" runat="server" MaxLength="50" CssClass="form-control" placeholder="Tên viết liền không dấu..."></asp:TextBox>
                            <asp:RequiredFieldValidator ID="rfvUser" runat="server" ControlToValidate="txtTenDangNhap"
                                ErrorMessage="Vui lòng nhập tên đăng nhập!" CssClass="text-danger small" Display="Dynamic" />
                        </div>

                        <div class="col-md-6">
                            <label class="form-label fw-semibold">Mật khẩu <span class="text-danger">*</span></label>
                            <asp:TextBox ID="txtMatKhau" runat="server" MaxLength="128" CssClass="form-control" TextMode="Password" placeholder="Ít nhất 8 ký tự..."></asp:TextBox>
                            <asp:RequiredFieldValidator ID="rfvPass" runat="server" ControlToValidate="txtMatKhau"
                                ErrorMessage="Vui lòng nhập mật khẩu!" CssClass="text-danger small" Display="Dynamic" />
                        </div>

                        <div class="col-md-6">
                            <label class="form-label fw-semibold">Nhập lại mật khẩu <span class="text-danger">*</span></label>
                            <asp:TextBox ID="txtNhapLaiMK" runat="server" MaxLength="128" CssClass="form-control" TextMode="Password" placeholder="Xác nhận mật khẩu..."></asp:TextBox>
                            <asp:CompareValidator ID="cvPass" runat="server" ControlToValidate="txtNhapLaiMK" ControlToCompare="txtMatKhau"
                                ErrorMessage="Mật khẩu nhập lại không khớp!" CssClass="text-danger small" Display="Dynamic" />
                        </div>

                        <div class="col-12">
                            <asp:Label ID="lblThongBao" runat="server" CssClass="fw-semibold d-block text-center"></asp:Label>
                        </div>

                        <div class="col-12 d-grid">
                            <asp:Button ID="btnDangKy" runat="server" Text="Hoàn tất Đăng ký"
                                CssClass="btn btn-warning fw-bold py-2" OnClick="btnDangKy_Click" />
                        </div>
                    </div>

                    <hr class="my-3" />
                    <div class="text-center small">
                        Đã có tài khoản? <a href="DangNhap.aspx" class="fw-bold text-decoration-none" style="color: #0f766e;">Đăng nhập tại đây</a>
                    </div>
                </div>
            </div>
        </div>
    </div>
</asp:Content>
