<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="model.Medecin,model.Utilisateur" %>
<%
Medecin medecin = (Medecin) request.getAttribute("medecin");
Utilisateur utilisateur = (Utilisateur) request.getAttribute("utilisateur");
String error = (String) request.getAttribute("error");
%>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Nouveau medecin | Sante</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/health.css">
</head>
<body>
    <div class="application-shell">
        <jsp:include page="./sidebar.jsp" />
        <div class="application-content">
    <header class="topbar">
        <a class="brand" href="<%= request.getContextPath() %>/patients"><span class="brand-mark">+</span> Sante</a>
        <div class="topbar-actions"><span class="role-label">Administration</span>
            <form action="<%= request.getContextPath() %>/logout" method="post"><button class="button button-quiet" type="submit">Deconnexion</button></form>
        </div>
    </header>
    <main class="content-shell narrow-shell">
        <a class="back-link" href="<%= request.getContextPath() %>/patients">Retour aux patients</a>
        <div class="page-heading"><div><p class="eyebrow">GESTION DES ACCeS</p><h1>Nouveau medecin</h1></div></div>
        <% if (error != null) { %><p class="alert" role="alert"><%= error %></p><% } %>
        <form class="patient-form" action="<%= request.getContextPath() %>/medecins/create" method="post">
            <div class="form-grid">
                <div><label for="prenom">Prenom</label><input id="prenom" name="prenom" maxlength="100" required value="<%= medecin.getPrenom() == null ? "" : medecin.getPrenom() %>"></div>
                <div><label for="nom">Nom</label><input id="nom" name="nom" maxlength="100" required value="<%= medecin.getNom() == null ? "" : medecin.getNom() %>"></div>
                <div class="full-width"><label for="email">Adresse e-mail</label><input id="email" name="email" type="email" maxlength="190" required value="<%= utilisateur.getEmail() == null ? "" : utilisateur.getEmail() %>"></div>
                <div class="full-width"><label for="mdp">Mot de passe temporaire</label><input id="mdp" name="mdp" type="password" minlength="8" autocomplete="new-password" required><small>8 caracteres minimum</small></div>
            </div>
            <div class="form-actions"><a class="button" href="<%= request.getContextPath() %>/patients">Annuler</a><button class="button button-primary" type="submit">Creer le compte</button></div>
        </form>
    </main>
        </div>
    </div>
</body>
</html>