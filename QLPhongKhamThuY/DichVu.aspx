<%@ Page Title="Dịch vụ" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="DichVu.aspx.cs" Inherits="QLPhongKhamThuY.DichVu" %>

<asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="server">
    <style>
        .dv-card { border: 0; border-radius: 12px; box-shadow: 0 2px 10px rgba(0,0,0,.08); transition: transform .2s; }
        .dv-card:hover { transform: translateY(-4px); }
        .dv-icon { font-size: 2.4rem; color: #0f766e; }
        .dv-gia { font-size: 1.35rem; font-weight: 700; color: #0f766e; }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="text-center mb-4">
        <h2 class="fw-bold text-success"><i class="fa-solid fa-paw me-2"></i>Danh sách dịch vụ thú y</h2>
        <p class="text-muted mb-0">Chuyên nghiệp - Tận tâm - Hiệu quả</p>
    </div>

    <!-- Nguồn dữ liệu: lấy toàn bộ dịch vụ từ bảng DichVu -->
    <asp:SqlDataSource ID="dsDichVu" runat="server"
       ConnectionString="<%$ ConnectionStrings:QLPhongKhamThuYConnectionString %>"
        SelectCommand="SELECT MaDV, TenDV, DonGia, MoTa FROM DichVu ORDER BY TenDV"></asp:SqlDataSource>

    <!-- Hiển thị mỗi dịch vụ thành 1 thẻ (card) Bootstrap -->
    <div class="row g-4">
        <asp:Repeater ID="rptDichVu" runat="server" DataSourceID="dsDichVu">
            <ItemTemplate>
                <div class="col-12 col-md-6 col-lg-4">
                    <div class="card dv-card h-100 text-center">
                        <div class="card-body d-flex flex-column">
                            <div class="dv-icon mb-2"><i class="fa-solid fa-briefcase-medical"></i></div>
                            <h5 class="card-title fw-bold"><%# Eval("TenDV") %></h5>
                            <p class="card-text text-muted flex-grow-1"><%# Eval("MoTa") %></p>
                            <div class="dv-gia mb-3"><%# Eval("DonGia", "{0:N0}") %> đ</div>
                            <a href='DatLich.aspx?MaDV=<%# Eval("MaDV") %>' class="btn btn-success">
                                <i class="fa-solid fa-calendar-check me-1"></i>Đặt lịch
                            </a>
                        </div>
                    </div>
                </div>
            </ItemTemplate>
            <FooterTemplate>
                <asp:Label ID="lblTrong" runat="server" CssClass="text-center text-muted"
                    Visible='<%# rptDichVu.Items.Count == 0 %>' Text="Hiện chưa có dịch vụ nào."></asp:Label>
            </FooterTemplate>
        </asp:Repeater>
    </div>
</asp:Content>
