<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List,model.Medicament,util.HtmlEscaper" %>
<%
List<Medicament> medicaments = (List<Medicament>) request.getAttribute("medicaments");
String role = (String) request.getAttribute("role");
String message = (String) request.getAttribute("message");
String error = (String) request.getAttribute("error");
%>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Medicaments | Sante</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/health.css">
</head>
<body>
    <div class="application-shell">
        <jsp:include page="./sidebar.jsp" />
        <div class="application-content">
            <header class="topbar"><span class="role-label"><%= "medecin".equals(role) ? "Espace medecin" : "Administration" %></span>
                <form action="<%= request.getContextPath() %>/logout" method="post"><button class="button button-quiet" type="submit">Deconnexion</button></form>
            </header>
            <main class="content-shell">
                <div class="page-heading"><div><p class="eyebrow">CATALOGUE DE SOINS</p><h1>Medicaments</h1></div><a class="button button-primary" href="<%= request.getContextPath() %>/medicaments/new">+ Nouveau medicament</a></div>
                <% if (message != null) { %><p class="notice"><%= HtmlEscaper.escape(message) %></p><% } %>
                <% if (error != null) { %><p class="alert" role="alert"><%= HtmlEscaper.escape(error) %></p><% } %>
                <section class="table-wrap" aria-label="Catalogue des medicaments">
                    <table>
                        <thead><tr><th>Libelle</th><th>Description</th><th>Actions</th></tr></thead>
                        <tbody>
                        <% if (medicaments == null || medicaments.isEmpty()) { %>
                            <tr><td class="empty-state" colspan="3">Aucun medicament enregistre.</td></tr>
                        <% } else { for (Medicament medicament : medicaments) { %>
                            <tr>
                                <td><strong><%= HtmlEscaper.escape(medicament.getLibelle()) %></strong></td>
                                <td class="medicine-description"><%= HtmlEscaper.escape(medicament.getDescription()) %></td>
                                <td class="row-actions">
                                    <a class="button button-small" href="<%= request.getContextPath() %>/medicaments/edit?id=<%= medicament.getId() %>">Modifier</a>
                                    <form action="<%= request.getContextPath() %>/medicaments/delete" method="post" onsubmit="return confirm('Supprimer ce medicament du catalogue ?');">
                                        <input type="hidden" name="id" value="<%= medicament.getId() %>">
                                        <button class="button button-small button-danger" type="submit">Supprimer</button>
                                    </form>
                                </td>
                            </tr>
                        <% } } %>
                        </tbody>
                    </table>
                </section>
                <p class="record-count"><%= medicaments == null ? 0 : medicaments.size() %> medicament(s)</p>
            </main>
        </div>
    </div>
</body>
</html>