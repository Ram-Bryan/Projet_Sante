<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="model.Medicament,util.HtmlEscaper" %>
<%
Medicament medicament = (Medicament) request.getAttribute("medicament");
String role = (String) request.getAttribute("role");
String error = (String) request.getAttribute("error");
boolean editing = medicament != null && medicament.getId() > 0;
%>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title><%= editing ? "Modifier" : "Nouveau" %> medicament | Sante</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/health.css">
</head>
<body>
    <div class="application-shell">
        <jsp:include page="./sidebar.jsp" />
        <div class="application-content">
            <header class="topbar"><span class="role-label"><%= "medecin".equals(role) ? "Espace medecin" : "Administration" %></span>
                <form action="<%= request.getContextPath() %>/logout" method="post"><button class="button button-quiet" type="submit">Deconnexion</button></form>
            </header>
            <main class="content-shell narrow-shell">
                <a class="back-link" href="<%= request.getContextPath() %>/medicaments">Retour au catalogue</a>
                <div class="page-heading"><div><p class="eyebrow">CATALOGUE DE SOINS</p><h1><%= editing ? "Modifier le medicament" : "Nouveau medicament" %></h1></div></div>
                <% if (error != null) { %><p class="alert" role="alert"><%= HtmlEscaper.escape(error) %></p><% } %>
                <form class="patient-form" action="<%= request.getContextPath() %>/medicaments/<%= editing ? "update" : "create" %>" method="post">
                    <% if (editing) { %><input type="hidden" name="id" value="<%= medicament.getId() %>"><% } %>
                    <div class="form-grid">
                        <div class="full-width"><label for="libelle">Nom du medicament</label><input id="libelle" name="libelle" maxlength="150" required value="<%= HtmlEscaper.escape(medicament.getLibelle()) %>"></div>
                        <div class="full-width"><label for="description">Description</label><textarea id="description" name="description" rows="4" maxlength="65535"><%= HtmlEscaper.escape(medicament.getDescription()) %></textarea></div>
                    </div>
                    <div class="form-actions"><a class="button" href="<%= request.getContextPath() %>/medicaments">Annuler</a><button class="button button-primary" type="submit"><%= editing ? "Enregistrer" : "Ajouter le medicament" %></button></div>
                </form>
            </main>
        </div>
    </div>
</body>
</html>