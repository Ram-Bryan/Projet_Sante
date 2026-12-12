<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List,model.Patient,model.Utilisateur,model.Sexe" %>
<%

Patient patient = (Patient) request.getAttribute("patient");
Utilisateur utilisateur = (Utilisateur) request.getAttribute("utilisateur");
List<Sexe> sexes = (List<Sexe>) request.getAttribute("sexes");
boolean editing = patient != null && patient.getId() > 0;
String error = (String) request.getAttribute("error");
String action = editing ? "/patients/update" : "/patients/create";

%>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title><%= editing ? "Modifier" : "Nouveau" %> patient | Sante</title>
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
        <a class="back-link" href="<%= request.getContextPath() %>/patients">← Retour aux patients</a>
        <div class="page-heading"><div><p class="eyebrow">DOSSIER PATIENT</p><h1><%= editing ? "Modifier le patient" : "Nouveau patient" %></h1></div></div>
        <% if (error != null) { %><p class="alert" role="alert"><%= error %></p><% } %>
        <form action="<%= request.getContextPath() + action %>" method="post" class="patient-form">
            <% if (editing) { %><input type="hidden" name="id" value="<%= patient.getId() %>"><% } %>
            <div class="form-grid">
                <div><label for="prenom">Prenom</label><input id="prenom" name="prenom" maxlength="100" required value="<%= patient.getPrenom() == null ? "" : patient.getPrenom() %>"></div>
                <div><label for="nom">Nom</label><input id="nom" name="nom" maxlength="100" required value="<%= patient.getNom() == null ? "" : patient.getNom() %>"></div>
                <div><label for="dateNaissance">Date de naissance</label><input id="dateNaissance" name="dateNaissance" type="date" required value="<%= patient.getDateNaissance() == null ? "" : patient.getDateNaissance() %>"></div>
                <div><label for="sexeId">Sexe</label><select id="sexeId" name="sexeId" required>
                    <option value="">Selectionner</option>
                    <% if (sexes != null) { for (Sexe sexe : sexes) { %>
                    <option value="<%= sexe.getId() %>" <%= patient.getSexeId() == sexe.getId() ? "selected" : "" %>><%= sexe.getLibelle() %></option>
                    <% } } %>
                </select></div>
                <div><label for="email">Adresse e-mail</label><input id="email" name="email" type="email" maxlength="190" autocomplete="off" required value="<%= utilisateur == null || utilisateur.getEmail() == null ? "" : utilisateur.getEmail() %>"></div>
                <div><label for="telephone">Telephone</label><input id="telephone" name="telephone" maxlength="20" value="<%= patient.getTelephone() == null ? "" : patient.getTelephone() %>"></div>
                <div class="full-width"><label for="adresse">Adresse</label><textarea id="adresse" name="adresse" rows="3"><%= patient.getAdresse() == null ? "" : patient.getAdresse() %></textarea></div>
                <div class="full-width"><label for="mdp"><%= editing ? "Nouveau mot de passe (facultatif)" : "Mot de passe" %></label><input id="mdp" name="mdp" type="password" autocomplete="new-password" <%= editing ? "" : "required" %>><small><%= editing ? "Laissez vide pour conserver le mot de passe actuel." : "Mot de passe du compte patient." %></small></div>
            </div>
            <div class="form-actions"><a class="button button-quiet" href="<%= request.getContextPath() %>/patients">Annuler</a><button class="button button-primary" type="submit"><%= editing ? "Enregistrer" : "Creer le patient" %></button></div>
        </form>
    </main>
        </div>
    </div>
</body>
</html>