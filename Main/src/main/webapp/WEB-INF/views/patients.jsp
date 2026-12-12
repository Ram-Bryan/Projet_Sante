<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List,model.Patient,model.Utilisateur,model.Sexe" %>
<%
    String message = (String) request.getAttribute("message");
    List<Patient> patients = (List<Patient>) request.getAttribute("patients");
    List<Utilisateur> utilisateurs = (List<Utilisateur>) request.getAttribute("utilisateurs");
    List<Sexe> sexes = (List<Sexe>) request.getAttribute("sexes");
    String role = (String) request.getAttribute("role");
    boolean admin = role == null || "admin".equals(role);
%>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Patients | Sante</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/health.css">
</head>
<body>
    <div class="application-shell">
        <jsp:include page="./sidebar.jsp" />
        <div class="application-content">
    <header class="topbar">
        <a class="brand" href="<%= request.getContextPath() %>/patients"><span class="brand-mark">+</span> Sante</a>
        <div class="topbar-actions"><span class="role-label"><%= admin ? "Administration" : "Espace medecin" %></span>
            <form action="<%= request.getContextPath() %>/logout" method="post"><button class="button button-quiet" type="submit">Deconnexion</button></form>
        </div>
    </header>
    <main class="content-shell">
        <div class="page-heading">
            <div><p class="eyebrow"><%= admin ? "GESTION DES DOSSIERS" : "SUIVI MEDICAL" %></p><h1><%= admin ? "Patients" : "Choisir un patient" %></h1></div>
            <% if (admin) { %>
                <div class="row-actions"><a class="button" href="<%= request.getContextPath() %>/medecins/new">+ Nouveau medecin</a><a class="button button-primary" href="<%= request.getContextPath() %>/patients/new">+ Nouveau patient</a></div>
            <% } else { %>
                <a class="button button-primary" href="<%= request.getContextPath() %>/consultations/new">+ Nouvelle consultation</a>
            <% } %>
        </div>
        <% if (message != null) { %><p class="notice"><%= message %></p><% } %>
        <section class="table-wrap" aria-label="Liste des patients">
            <table>
                <thead><tr><th>Patient</th><th>Date de naissance</th><th>Sexe</th><th>E-mail</th><th>Telephone</th><th>Actions</th></tr></thead>
                <tbody>
                <% if (patients == null || patients.isEmpty()) { %>
                    <tr><td class="empty-state" colspan="6">Aucun patient enregistre.</td></tr>
                <% } else { for (Patient patient : patients) {
                       Utilisateur utilisateur = null;
                       Sexe sexe = null;
                       for (Utilisateur item : utilisateurs) {
                           if (item.getId() == patient.getUtilisateurId()) utilisateur = item;
                       }
                       for (Sexe item : sexes) {
                           if (item.getId() == patient.getSexeId()) sexe = item;
                       } %>
                    <tr>
                        <td><strong><%= patient.getPrenom() == null ? "" : patient.getPrenom() %> <%= patient.getNom() == null ? "" : patient.getNom() %></strong></td>
                        <td><%= patient.getDateNaissance() %></td>
                        <td><%= sexe == null ? "" : sexe.getLibelle() %></td>
                        <td><%= utilisateur == null ? "" : utilisateur.getEmail() %></td>
                        <td><%= patient.getTelephone() == null ? "" : patient.getTelephone() %></td>
                        <td class="row-actions">
                            <a class="button button-small" href="<%= request.getContextPath() %>/patients?id=<%= patient.getId() %>"><%= admin ? "Voir" : "Ouvrir le dossier" %></a>
                            <% if (admin) { %>
                                <a class="button button-small" href="<%= request.getContextPath() %>/patients/edit?id=<%= patient.getId() %>">Modifier</a>
                                <form action="<%= request.getContextPath() %>/patients/delete" method="post" onsubmit="return confirm('Supprimer ce patient et son compte ?');">
                                    <input type="hidden" name="id" value="<%= patient.getId() %>">
                                    <button class="button button-small button-danger" type="submit">Supprimer</button>
                                </form>
                            <% } %>
                        </td>
                    </tr>
                <% } } %>
                </tbody>
            </table>
        </section>
        <p class="record-count"><%= patients == null ? 0 : patients.size() %> dossier(s)</p>
    </main>
        </div>
    </div>
</body>
</html>