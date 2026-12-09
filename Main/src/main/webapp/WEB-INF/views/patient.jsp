<%@ page import="model.Patient,model.Utilisateur,model.Sexe" %>
<%
Patient patient = (Patient) request.getAttribute("patient");
Utilisateur utilisateur = (Utilisateur) request.getAttribute("utilisateur");
Sexe sexe = (Sexe) request.getAttribute("sexe");
String role = (String) request.getAttribute("role");
%>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Dossier patient | Sante</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/health.css">
</head>
<body>
    <header class="topbar">
        <a class="brand" href="<%= request.getContextPath() %>/patients"><span class="brand-mark">+</span> Sante</a>
        <div class="topbar-actions"><span class="role-label"><%= "admin".equals(role) ? "Administration" : "Espace patient" %></span>
            <form action="<%= request.getContextPath() %>/logout" method="post"><button class="button button-quiet" type="submit">Deconnexion</button></form>
        </div>
    </header>
    <main class="content-shell narrow-shell">
        <div class="page-heading"><div><p class="eyebrow">DOSSIER PATIENT</p><h1><%= "admin".equals(role) ? "Dossier patient" : "Mon dossier" %></h1></div></div>
        <% String error = (String) request.getAttribute("error");
           if (error != null) { %>
            <p class="alert"><%= error %></p>
        <% } else if (patient != null) { %>
            <section class="detail-panel">
                <div class="detail-heading"><div class="avatar-mark"><%= patient.getPrenom() == null || patient.getPrenom().isEmpty() ? "?" : patient.getPrenom().substring(0, 1).toUpperCase() %></div><div><h2><%= patient.getPrenom() %> <%= patient.getNom() %></h2><p class="muted">Dossier patient</p></div></div>
                <dl class="detail-grid">
                    <div><dt>Date de naissance</dt><dd><%= patient.getDateNaissance() %></dd></div>
                    <div><dt>Sexe</dt><dd><%= sexe == null ? "" : sexe.getLibelle() %></dd></div>
                    <div><dt>E-mail</dt><dd><%= utilisateur == null ? "" : utilisateur.getEmail() %></dd></div>
                    <div><dt>Telephone</dt><dd><%= patient.getTelephone() == null ? "" : patient.getTelephone() %></dd></div>
                    <div class="full-width"><dt>Adresse</dt><dd><%= patient.getAdresse() == null ? "" : patient.getAdresse() %></dd></div>
                </dl>
                <% String qrcode = (String) request.getAttribute("qrcode"); %>
                <div class="qrcode-section">
                    <h3>QR code du dossier</h3>
                    <% if (qrcode != null) { %>
                        <img class="qrcode-image" src="<%= qrcode %>" alt="QR code du patient <%= patient.getPrenom() %> <%= patient.getNom() %>">
                    <% } else { %>
                        <p class="muted">Le QR code n'a pas encore été généré.</p>
                    <% } %>
                </div>
            </section>
        <% } else { %>
            <p class="alert">Aucun dossier patient n'est associe à ce compte. Contactez l'administration.</p>
        <% } %>
        <% if ("admin".equals(role)) { %><p><a class="back-link" href="<%= request.getContextPath() %>/patients">Retour aux patients</a></p><% } %>
    </main>
</body>
</html>