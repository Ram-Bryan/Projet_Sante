<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%
String sidebarRole = (String) request.getAttribute("role");
if (sidebarRole == null) sidebarRole = "admin";
String currentPath = request.getRequestURI().substring(request.getContextPath().length());
%>
<aside class="app-sidebar">
    <a class="sidebar-brand" href="<%= request.getContextPath() %>/home"><span class="brand-mark">+</span><span>Sante</span></a>
    <p class="sidebar-caption"><%= "medecin".equals(sidebarRole) ? "ESPACE MÉDICAL" : "ADMINISTRATION" %></p>
    <nav class="sidebar-nav" aria-label="Navigation principale">
        <a class="sidebar-link <%= currentPath.endsWith("/home") ? "active" : "" %>" href="<%= request.getContextPath() %>/home"><span aria-hidden="true">⌂</span>Accueil</a>
        <a class="sidebar-link <%= currentPath.endsWith("/patients") ? "active" : "" %>" href="<%= request.getContextPath() %>/patients"><span aria-hidden="true">＋</span>Patients</a>
        <a class="sidebar-link <%= currentPath.contains("/medicaments") ? "active" : "" %>" href="<%= request.getContextPath() %>/medicaments"><span aria-hidden="true">▤</span>Médicaments</a>
    </nav>
    <% if ("medecin".equals(sidebarRole)) { %>
        <a class="sidebar-action" href="<%= request.getContextPath() %>/consultations/new">+ Nouvelle consultation</a>
    <% } %>
</aside>