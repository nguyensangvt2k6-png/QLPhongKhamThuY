<%@ Page Title="Trang chủ" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Default.aspx.cs" Inherits="QLPhongKhamThuY._Default" %>

<asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="server">
    <style>
        .hero-banner {
            background: linear-gradient(135deg, #0f766e 0%, #14b8a6 100%);
            border-radius: 12px;
            color: #ffffff;
            padding: 44px 32px;
        }
        .stat-box {
            background: #f0fdfa;
            border: 1px solid #99f6e4;
            border-radius: 12px;
            padding: 20px 15px;
            text-align: center;
        }
        .stat-number {
            font-size: 2rem;
            font-weight: 800;
            color: #0f766e;
            line-height: 1.2;
        }
        .item-card {
            border: 1px solid #e2e8f0;
            border-radius: 12px;
            transition: transform 0.2s, box-shadow 0.2s;
            height: 100%;
        }
        .item-card:hover {
            transform: translateY(-4px);
            box-shadow: 0 8px 20px rgba(15, 118, 110, 0.12);
        }
        .icon-circle {
            width: 56px;
            height: 56px;
            border-radius: 50%;
            background-color: #ccfbf1;
            color: #0f766e;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            font-size: 1.4rem;
            margin-bottom: 12px;
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <!-- BANNER CHÍNH -->
    <div class="hero-banner text-center text-md-start mb-4">
        <div class="row align-items-center g-4">
            <div class="col-md-8">
                <span class="badge bg-light text-dark mb-3 px-3 py-2 rounded-pill fw-semibold">
                    <i class="fa-solid fa-heart text-danger me-1"></i>Chăm sóc thú cưng tận tâm
                </span>
                <h1 class="fw-bold display-6 mb-3">Phòng Khám Thú Y PetCare</h1>
                <p class="lead mb-4 opacity-90">
                    Dịch vụ khám chữa bệnh, tiêm phòng, xét nghiệm và spa làm đẹp chuyên nghiệp cho chó mèo. Đặt lịch trực tuyến nhanh chóng từ 08:00 – 21:30.
                </p>
                <div class="d-flex flex-wrap gap-2 justify-content-center justify-content-md-start">
                    <a href="DatLich.aspx" class="btn btn-warning btn-lg fw-semibold px-4">
                        <i class="fa-solid fa-calendar-check me-2"></i>Đặt lịch khám ngay
                    </a>
                    <a href="DichVu.aspx" class="btn btn-outline-light btn-lg px-4">
                        <i class="fa-solid fa-briefcase-medical me-2"></i>Xem tất cả dịch vụ
                    </a>
                </div>
            </div>
            <div class="col-md-4 text-center d-none d-md-block">
                <i class="fa-solid fa-shield-dog" style="font-size: 7.5rem; opacity: 0.9;"></i>
            </div>
        </div>
    </div>

    <!-- 1. THỐNG KÊ NHANH (LẤY TỪ CSDL) -->
    <div class="row g-3 mb-5">
        <div class="col-6 col-md-3">
            <div class="stat-box">
                <div class="stat-number"><asp:Label ID="lblSoBacSi" runat="server" Text="0"></asp:Label>+</div>
                <div class="text-muted small fw-semibold mt-1">Bác sĩ chuyên môn</div>
            </div>
        </div>
        <div class="col-6 col-md-3">
            <div class="stat-box">
                <div class="stat-number"><asp:Label ID="lblSoDichVu" runat="server" Text="0"></asp:Label></div>
                <div class="text-muted small fw-semibold mt-1">Gói dịch vụ thú y</div>
            </div>
        </div>
        <div class="col-6 col-md-3">
            <div class="stat-box">
                <div class="stat-number"><asp:Label ID="lblSoThuCung" runat="server" Text="0"></asp:Label>+</div>
                <div class="text-muted small fw-semibold mt-1">Thú cưng đang chăm sóc</div>
            </div>
        </div>
        <div class="col-6 col-md-3">
            <div class="stat-box">
                <div class="stat-number"><asp:Label ID="lblSoLichHen" runat="server" Text="0"></asp:Label>+</div>
                <div class="text-muted small fw-semibold mt-1">Lịch hẹn đã tiếp nhận</div>
            </div>
        </div>
    </div>

    <!-- 2. DỊCH VỤ NỔI BẬT (TOP 3 TỪ BẢNG DichVu) -->
    <div class="d-flex justify-content-between align-items-center mb-3">
        <h4 class="fw-bold mb-0" style="color: #0f766e;">
            <i class="fa-solid fa-briefcase-medical me-2"></i>Dịch vụ nổi bật
        </h4>
        <a href="DichVu.aspx" class="text-decoration-none fw-semibold small" style="color: #0f766e;">
            Xem tất cả <i class="fa-solid fa-arrow-right ms-1"></i>
        </a>
    </div>
    <div class="row g-3 mb-5">
        <asp:Repeater ID="rptDichVu" runat="server">
            <ItemTemplate>
                <div class="col-md-4">
                    <div class="card item-card p-4 text-center">
                        <div class="mx-auto icon-circle">
                            <i class="fa-solid fa-kit-medical"></i>
                        </div>
                        <h5 class="fw-bold"><%# Eval("TenDV") %></h5>
                        <p class="text-muted small flex-grow-1"><%# Eval("MoTa") %></p>
                        <div class="fs-5 fw-bold mb-3" style="color: #0f766e;">
                            <%# string.Format("{0:N0} đ", Eval("DonGia")) %>
                        </div>
                        <a href='DatLich.aspx?MaDV=<%# Eval("MaDV") %>' class="btn text-white fw-semibold" style="background-color: #0f766e;">
                            <i class="fa-solid fa-calendar-check me-1"></i>Đặt lịch
                        </a>
                    </div>
                </div>
            </ItemTemplate>
        </asp:Repeater>
    </div>

    <!-- 3. ĐỘI NGŨ BÁC SĨ TIÊU BIỂU (TOP 3 TỪ BẢNG BacSi + ChuyenKhoa) -->
    <div class="d-flex justify-content-between align-items-center mb-3">
        <h4 class="fw-bold mb-0" style="color: #0f766e;">
            <i class="fa-solid fa-user-doctor me-2"></i>Đội ngũ bác sĩ tiêu biểu
        </h4>
        <a href="BacSi.aspx" class="text-decoration-none fw-semibold small" style="color: #0f766e;">
            Xem tất cả <i class="fa-solid fa-arrow-right ms-1"></i>
        </a>
    </div>
    <div class="row g-3">
        <asp:Repeater ID="rptBacSi" runat="server">
            <ItemTemplate>
                <div class="col-md-4">
                    <div class="card item-card p-4 text-center">
                        <div class="mx-auto icon-circle">
                            <i class="fa-solid fa-user-doctor"></i>
                        </div>
                        <h5 class="fw-bold mb-1"><%# Eval("TenBS") %></h5>
                        <span class="badge bg-light text-dark border mb-2 mx-auto">
                            <%# Eval("TenCK") %>
                        </span>
                        <p class="text-muted small mb-0"><%# Eval("ChuyenMon") %></p>
                    </div>
                </div>
            </ItemTemplate>
        </asp:Repeater>
    </div>
</asp:Content>