<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List,model.Consultation,model.OrdonnanceMedicament,model.Patient,model.Utilisateur,model.Sexe,util.HtmlEscaper" %>
<%
Patient patient = (Patient) request.getAttribute("patient");
Utilisateur utilisateur = (Utilisateur) request.getAttribute("utilisateur");
Sexe sexe = (Sexe) request.getAttribute("sexe");
String role = (String) request.getAttribute("role");
boolean staff = "admin".equals(role) || "medecin".equals(role);
List<Consultation> consultations = (List<Consultation>) request.getAttribute("consultations");
String message = (String) request.getAttribute("message");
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
    <div class="application-shell <%= staff ? "" : "patient-shell" %>">
        <% if (staff) { %><jsp:include page="./sidebar.jsp" /><% } %>
        <div class="application-content">
    <header class="topbar">
        <a class="brand" href="<%= request.getContextPath() %>/patients"><span class="brand-mark">+</span> Sante</a>
        <div class="topbar-actions"><span class="role-label"><%= "admin".equals(role) ? "Administration" : "medecin".equals(role) ? "Espace medecin" : "Espace patient" %></span>
            <form action="<%= request.getContextPath() %>/logout" method="post"><button class="button button-quiet" type="submit">Deconnexion</button></form>
        </div>
    </header>
    <main class="content-shell narrow-shell">
        <div class="page-heading"><div><p class="eyebrow">DOSSIER PATIENT</p><h1><%= "patient".equals(role) ? "Mon dossier" : "Dossier patient" %></h1></div></div>
        <% if (message != null) { %><p class="notice"><%= message %></p><% } %>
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
                <% if ("medecin".equals(role)) { %>
                    <a class="button button-primary consultation-create-link" href="<%= request.getContextPath() %>/consultations/new?patientId=<%= patient.getId() %>">+ Nouvelle consultation</a>
                <% } %>
                <% String qrcode = (String) request.getAttribute("qrcode"); %>
                <div class="qrcode-section">
                    <h3>QR code du dossier</h3>
                    <% if (qrcode != null) { %>
                        <img class="qrcode-image" src="<%= qrcode %>" alt="QR code du patient <%= patient.getPrenom() %> <%= patient.getNom() %>">
                    <% } else { %>
                        <p class="muted">Le QR code n'a pas encore ete genere.</p>
                    <% } %>
                </div>
                <section class="history-section" aria-labelledby="history-title">
                    <div class="history-heading"><div><p class="eyebrow">SUIVI MEDICAL</p><h3 id="history-title">Consultations</h3></div><span class="record-count"><%= consultations == null ? 0 : consultations.size() %></span></div>
                    <% if (consultations == null || consultations.isEmpty()) { %>
                        <p class="empty-state">Aucune consultation enregistree.</p>
                    <% } else { for (Consultation consultation : consultations) { %>
                        <details class="consultation-entry">
                            <summary><span><strong><%= consultation.getDateConsultation() %></strong><small><%= consultation.getBatiment() %> · Dr <%= consultation.getMedecinNom() %></small></span><span class="consultation-vitals"><%= consultation.getTension() %> mmHg · <%= consultation.getBpm() %> bpm</span></summary>
                            <div class="consultation-content">
                                <dl class="vitals-grid">
                                    <div><dt>Poids</dt><dd><%= consultation.getPoids() %> kg</dd></div>
                                    <div><dt>Temperature</dt><dd><%= consultation.getTemperature() %> °C</dd></div>
                                    <div><dt>Frequence cardiaque</dt><dd><%= consultation.getBpm() %> bpm</dd></div>
                                    <div><dt>Tension</dt><dd><%= consultation.getTension() %> mmHg</dd></div>
                                </dl>
                                <% if (consultation.getOrdonnance() == null) { %>
                                    <p class="muted prescription-empty">Aucune ordonnance pour cette consultation.</p>
                                <% } else { %>
                                    <div class="prescription-block">
                                        <h4>Ordonnance du <%= consultation.getOrdonnance().getDateOrdonnance() %></h4>
                                        <ul class="prescription-list">
                                            <% for (OrdonnanceMedicament medicament : consultation.getOrdonnance().getMedicaments()) { %>
                                                <li>
                                                    <strong><%= HtmlEscaper.escape(medicament.getMedicament()) %></strong>
                                                    <span>Matin <%= medicament.getDoseMatin() %> · Midi <%= medicament.getDoseMidi() %> · Soir <%= medicament.getDoseSoir() %></span>
                                                    <small><%= medicament.getDureeJours() %> jour(s)<%= medicament.getInstructions() == null || medicament.getInstructions().isBlank() ? "" : " · " + HtmlEscaper.escape(medicament.getInstructions()) %></small>
                                                </li>
                                            <% } %>
                                        </ul>
                                    </div>
                                <% } %>
                            </div>
                        </details>
                    <% } } %>
                </section>
            </section>
        <% } else { %>
            <p class="alert">Aucun dossier patient n'est associe à ce compte. Contactez l'administration.</p>
        <% } %>
        <% if ("admin".equals(role) || "medecin".equals(role)) { %><p><a class="back-link" href="<%= request.getContextPath() %>/patients">Retour aux patients</a></p><% } %>
    </main>
        </div>
    </div>
</body>
</html>