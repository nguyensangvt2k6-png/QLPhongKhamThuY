<%@ Page Title="Đăng nhập" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="DangNhap.aspx.cs" Inherits="QLPhongKhamThuY.DangNhap" %>

<asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="server">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="row justify-content-center my-4">
        <div class="col-md-5">
            <div class="card border-0 shadow-sm rounded-4">
                <div class="card-header text-white text-center py-3 rounded-top-4" style="background: linear-gradient(90deg, #0f766e, #14b8a6);">
                    <h4 class="mb-0 fw-bold"><i class="fa-solid fa-right-to-bracket me-2"></i>ĐĂNG NHẬP HỆ THỐNG</h4>
                </div>
                <div class="card-body p-4">
                    <div class="mb-3">
                        <label class="form-label fw-semibold">Tên đăng nhập <span class="text-danger">*</span></label>
                        <div class="input-group">
                            <span class="input-group-text bg-light"><i class="fa-solid fa-user text-teal"></i></span>
                            <asp:TextBox ID="txtTenDangNhap" runat="server" MaxLength="50" CssClass="form-control" placeholder="Nhập tên đăng nhập..."></asp:TextBox>
                        </div>
                        <asp:RequiredFieldValidator ID="rfvUser" runat="server" ControlToValidate="txtTenDangNhap"
                            ErrorMessage="Vui lòng nhập tên đăng nhập!" CssClass="text-danger small" Display="Dynamic" />
                    </div>

                    <div class="mb-3">
                        <label class="form-label fw-semibold">Mật khẩu <span class="text-danger">*</span></label>
                        <div class="input-group">
                            <span class="input-group-text bg-light"><i class="fa-solid fa-lock"></i></span>
                            <asp:TextBox ID="txtMatKhau" runat="server" MaxLength="128" CssClass="form-control" TextMode="Password" placeholder="Nhập mật khẩu..."></asp:TextBox>
                        </div>
                        <asp:RequiredFieldValidator ID="rfvPass" runat="server" ControlToValidate="txtMatKhau"
                            ErrorMessage="Vui lòng nhập mật khẩu!" CssClass="text-danger small" Display="Dynamic" />
                    </div>

                    <div class="mb-3">
                        <asp:Label ID="lblThongBao" runat="server" CssClass="fw-semibold d-block text-center"></asp:Label>
                    </div>

                    <div class="d-grid gap-2">
                        <asp:Button ID="btnDangNhap" runat="server" Text="Đăng nhập ngay"
                            CssClass="btn text-white fw-bold py-2" Style="background-color: #0f766e;"
                            OnClick="btnDangNhap_Click" />
                    </div>

                    <hr class="my-4" />
                    <div class="text-center small">
                        Chưa có tài khoản khách hàng? <a href="DangKy.aspx" class="fw-bold text-decoration-none" style="color: #0f766e;">Đăng ký ngay</a>
                    </div>
                </div>
            </div>
        </div>
    </div>
</asp:Content>
