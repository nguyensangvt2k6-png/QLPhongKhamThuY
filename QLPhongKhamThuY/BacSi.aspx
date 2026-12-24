<%@ Page Title="Bác sĩ" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="BacSi.aspx.cs" Inherits="QLPhongKhamThuY.BacSi" %>
<asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="server">
    <style>
        .bs-card { border: 1px solid #e2e8f0; border-radius: 12px; transition: transform .2s, box-shadow .2s; }
        .bs-card:hover { transform: translateY(-4px); box-shadow: 0 8px 20px rgba(15,118,110,.12); }
        .bs-avatar { width: 100px; height: 100px; object-fit: cover; border-radius: 50%; }
        .bs-icon { display: inline-flex; justify-content: center; align-items: center; width: 100px; height: 100px; border-radius: 50%; background: #ccfbf1; color: #0f766e; font-size: 2.5rem; }
    </style>
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="text-center mb-4">
        <h2 class="fw-bold" style="color:#0f766e;"><i class="fa-solid fa-user-doctor me-2"></i>Đội ngũ bác sĩ</h2>
        <p class="text-muted mb-0">Bác sĩ và chuyên khoa tại PetCare Clinic</p>
    </div>
    <asp:SqlDataSource ID="dsBacSi" runat="server"
        ConnectionString="<%$ ConnectionStrings:QLPhongKhamThuY %>"
        SelectCommand="SELECT b.MaBS, b.TenBS, b.ChuyenMon, b.SDT, b.HinhAnh, k.TenKhoa FROM BacSi b INNER JOIN ChuyenKhoa k ON b.MaKhoa = k.MaKhoa ORDER BY b.MaBS">
    </asp:SqlDataSource>
    <div class="row g-4">
        <asp:Repeater ID="rptBacSi" runat="server" DataSourceID="dsBacSi">
            <ItemTemplate>
                <div class="col-12 col-md-6 col-lg-4">
                    <div class="card bs-card h-100 text-center">
                        <div class="card-body d-flex flex-column align-items-center">
                            <div class="mb-3">
                                <asp:Image ID="imgBacSi" runat="server" CssClass="bs-avatar" AlternateText="Ảnh bác sĩ"
                                    ImageUrl='<%# GetImageUrl(Eval("HinhAnh")) %>' Visible='<%# GetImageUrl(Eval("HinhAnh")) != "" %>' />
                                <asp:PlaceHolder ID="phIcon" runat="server" Visible='<%# GetImageUrl(Eval("HinhAnh")) == "" %>'>
                                    <span class="bs-icon"><i class="fa-solid fa-user-doctor" aria-hidden="true"></i></span>
                                </asp:PlaceHolder>
                            </div>
                            <h5 class="fw-bold"><%#: Eval("TenBS") %></h5>
                            <span class="badge rounded-pill bg-light text-success mb-3"><%#: Eval("TenKhoa") %></span>
                            <p class="text-muted flex-grow-1"><%#: Eval("ChuyenMon") %></p>
                            <p class="small"><i class="fa-solid fa-phone me-1"></i><%#: Eval("SDT") %></p>
                            <a href="DatLich.aspx" class="btn btn-success w-100"><i class="fa-solid fa-calendar-check me-1"></i>Đặt lịch khám</a>
                        </div>
                    </div>
                </div>
            </ItemTemplate>
            <FooterTemplate>
                <asp:Label ID="lblTrong" runat="server" CssClass="text-center text-muted"
                    Visible='<%# rptBacSi.Items.Count == 0 %>' Text="Hiện chưa có bác sĩ nào." />
            </FooterTemplate>
        </asp:Repeater>
    </div>
</asp:Content>
