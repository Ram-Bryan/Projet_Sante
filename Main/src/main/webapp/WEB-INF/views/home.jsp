<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%
String role = (String) request.getAttribute("role");
boolean doctor = "medecin".equals(role);
int patientCount = (Integer) request.getAttribute("patientCount");
int medicationCount = (Integer) request.getAttribute("medicationCount");
%>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Accueil | Sante</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/health.css">
</head>
<body>
    <div class="application-shell">
        <jsp:include page="./sidebar.jsp" />
        <div class="application-content">
            <header class="topbar">
                <span class="role-label"><%= doctor ? "Espace medecin" : "Administration" %></span>
                <form action="<%= request.getContextPath() %>/logout" method="post"><button class="button button-quiet" type="submit">Deconnexion</button></form>
            </header>
            <main class="content-shell">
                <div class="page-heading"><div><p class="eyebrow"><%= doctor ? "SUIVI MeDICAL" : "GESTION DU CABINET" %></p><h1>Accueil</h1></div></div>
                <section class="home-overview">
                    <div><span class="overview-label">Patients</span><strong><%= patientCount %></strong><a href="<%= request.getContextPath() %>/patients">Ouvrir les dossiers</a></div>
                    <div><span class="overview-label">Medicaments</span><strong><%= medicationCount %></strong><a href="<%= request.getContextPath() %>/medicaments">Gerer le catalogue</a></div>
                </section>
                <section class="home-actions" aria-label="Actions rapides">
                    <% if (doctor) { %>
                        <a class="button button-primary" href="<%= request.getContextPath() %>/consultations/new">+ Nouvelle consultation</a>
                        <a class="button" href="<%= request.getContextPath() %>/patients">Choisir un patient</a>
                    <% } else { %>
                        <a class="button button-primary" href="<%= request.getContextPath() %>/patients/new">+ Nouveau patient</a>
                        <a class="button" href="<%= request.getContextPath() %>/medecins/new">+ Nouveau medecin</a>
                    <% } %>
                </section>
            </main>
        </div>
    </div>
</body>
</html>