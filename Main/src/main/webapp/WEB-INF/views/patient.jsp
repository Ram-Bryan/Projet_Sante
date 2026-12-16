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
              if (error != null) { %><p class="alert" role="alert"><%= error %></p><% } %>
          <% if (patient != null) { %>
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
                                <% if ("medecin".equals(role)) { %>
                                    <div class="consultation-actions">
                                        <button class="button button-small edit-consultation-toggle" type="button" aria-expanded="false" disabled>Modifier</button>
                                        <form action="<%= request.getContextPath() %>/consultations/delete" method="post" onsubmit="return confirm('Supprimer définitivement cette consultation et son ordonnance ?');">
                                            <input type="hidden" name="id" value="<%= consultation.getId() %>">
                                            <input type="hidden" name="patientId" value="<%= patient.getId() %>">
                                            <button class="button button-small button-danger" type="submit">Supprimer la consultation</button>
                                        </form>
                                    </div>
                                    <div class="consultation-editor" hidden>
                                        <form action="<%= request.getContextPath() %>/consultations/update" method="post" class="consultation-edit-form">
                                            <input type="hidden" name="id" value="<%= consultation.getId() %>">
                                            <input type="hidden" name="patientId" value="<%= patient.getId() %>">
                                            <input type="hidden" name="ordonnanceJson" value="[]">
                                            <div class="edit-grid">
                                                <div><label>Date de consultation<input name="dateConsultation" type="date" required value="<%= consultation.getDateConsultation() == null ? "" : consultation.getDateConsultation().substring(0, 10) %>"></label></div>
                                                <div><label>Batiment<select name="batimentId" class="edit-building" required data-selected="<%= consultation.getBatimentId() %>"><option value="">Chargement…</option></select></label></div>
                                                <div><label>Tension (mmHg)<input name="tension" type="number" required value="<%= consultation.getTension() %>"></label></div>
                                                <div><label>Poids (kg)<input name="poids" type="number" step="any" required value="<%= consultation.getPoids() %>"></label></div>
                                                <div><label>Temperature (°C)<input name="temperature" type="number" step="any" required value="<%= consultation.getTemperature() %>"></label></div>
                                                <div><label>Frequence cardiaque (bpm)<input name="bpm" type="number" required value="<%= consultation.getBpm() %>"></label></div>
                                            </div>
                                            <div class="edit-prescription">
                                                <div class="section-heading"><div><p class="eyebrow">PRESCRIPTION</p><h4>Ordonnance et medicaments</h4></div>
                                                    <button class="button button-small add-edit-medication" type="button" disabled>+ Ajouter un medicament</button>
                                                </div>
                                                <label class="prescription-date-field">Date de l'ordonnance<input name="dateOrdonnance" type="date" value="<%= consultation.getOrdonnance() == null || consultation.getOrdonnance().getDateOrdonnance() == null ? "" : consultation.getOrdonnance().getDateOrdonnance().substring(0, 10) %>"></label>
                                                <div class="edit-medication-list">
                                                    <% if (consultation.getOrdonnance() != null) { for (OrdonnanceMedicament medicament : consultation.getOrdonnance().getMedicaments()) { %>
                                                        <div class="edit-medication-row" data-medication-id="<%= medicament.getMedicamentId() %>">
                                                            <label>Medicament<select class="edit-medication-select" required><option value="">Chargement…</option></select></label>
                                                            <label>Matin<input data-field="doseMatin" type="number" step="0.01" min="0" max="99.99" value="<%= medicament.getDoseMatin() %>" required></label>
                                                            <label>Midi<input data-field="doseMidi" type="number" step="0.01" min="0" max="99.99" value="<%= medicament.getDoseMidi() %>" required></label>
                                                            <label>Soir<input data-field="doseSoir" type="number" step="0.01" min="0" max="99.99" value="<%= medicament.getDoseSoir() %>" required></label>
                                                            <label>Duree (jours)<input data-field="dureeJours" type="number" min="1" max="365" value="<%= medicament.getDureeJours() %>" required></label>
                                                            <label class="edit-instructions">Instructions<input data-field="instructions" maxlength="255" value="<%= HtmlEscaper.escape(medicament.getInstructions()) %>"></label>
                                                            <button class="icon-button remove-edit-medication" type="button" aria-label="Retirer ce medicament" title="Retirer">×</button>
                                                        </div>
                                                    <% } } %>
                                                </div>
                                            </div>
                                            <p class="alert edit-form-error" role="alert" hidden></p>
                                            <div class="form-actions">
                                                <button class="button button-quiet cancel-consultation-edit" type="button">Annuler</button>
                                                <button class="button button-primary" type="submit">Enregistrer</button>
                                            </div>
                                        </form>
                                        <% if (consultation.getOrdonnance() != null) { %>
                                            <form class="remove-prescription-form" action="<%= request.getContextPath() %>/consultations/ordonnance/delete" method="post" onsubmit="return confirm('Supprimer cette ordonnance ?');">
                                                <input type="hidden" name="consultationId" value="<%= consultation.getId() %>">
                                                <input type="hidden" name="patientId" value="<%= patient.getId() %>">
                                                <button class="text-danger" type="submit">Supprimer toute l'ordonnance</button>
                                            </form>
                                        <% } %>
                                    </div>
                                <% } %>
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
    <% if ("medecin".equals(role)) { %>
    <script>
        (() => {
            const contextPath = '<%= request.getContextPath() %>';
            const editForms = [...document.querySelectorAll('.consultation-edit-form')];
            if (!editForms.length) return;

            const addField = (row, labelText, fieldName, value, attributes = {}) => {
                const label = document.createElement('label');
                label.textContent = labelText;
                const input = document.createElement('input');
                input.type = fieldName === 'instructions' ? 'text' : 'number';
                input.dataset.field = fieldName;
                input.value = value;
                Object.entries(attributes).forEach(([name, attributeValue]) => input.setAttribute(name, attributeValue));
                label.append(input);
                row.append(label);
            };

            const buildMedicationRow = (catalog) => {
                const row = document.createElement('div');
                row.className = 'edit-medication-row';
                const medLabel = document.createElement('label');
                medLabel.textContent = 'Medicament';
                const select = document.createElement('select');
                select.className = 'edit-medication-select';
                select.required = true;
                select.add(new Option('Selectionner un medicament', ''));
                catalog.forEach(med => select.add(new Option(med.libelle, med.id)));
                medLabel.append(select);
                row.append(medLabel);
                addField(row, 'Matin', 'doseMatin', '0', { step: '0.01', min: '0', max: '99.99', required: '' });
                addField(row, 'Midi', 'doseMidi', '0', { step: '0.01', min: '0', max: '99.99', required: '' });
                addField(row, 'Soir', 'doseSoir', '0', { step: '0.01', min: '0', max: '99.99', required: '' });
                addField(row, 'Duree (jours)', 'dureeJours', '1', { min: '1', max: '365', required: '' });
                const instructions = document.createElement('div');
                instructions.className = 'edit-instructions';
                addField(instructions, 'Instructions', 'instructions', '', { maxlength: '255' });
                row.append(instructions);
                const remove = document.createElement('button');
                remove.type = 'button';
                remove.className = 'icon-button remove-edit-medication';
                remove.setAttribute('aria-label', 'Retirer ce medicament');
                remove.title = 'Retirer';
                remove.textContent = '×';
                row.append(remove);
                return row;
            };

            Promise.all([
                fetch(contextPath + '/api/batiments', { credentials: 'same-origin' }).then(response => {
                    if (!response.ok) throw new Error('batiments');
                    return response.json();
                }),
                fetch(contextPath + '/api/medicaments', { credentials: 'same-origin' }).then(response => {
                    if (!response.ok) throw new Error('medicaments');
                    return response.json();
                })
            ]).then(([buildings, medicines]) => {
                editForms.forEach(form => {
                    const building = form.querySelector('.edit-building');
                    const selectedBuilding = building.dataset.selected;
                    building.replaceChildren(new Option('Selectionner un batiment', ''));
                    buildings.forEach(item => building.add(new Option(item.nom, item.id)));
                    building.value = selectedBuilding;

                    const list = form.querySelector('.edit-medication-list');
                    list.querySelectorAll('.edit-medication-row').forEach(row => {
                        const selectedMedicine = row.dataset.medicationId;
                        const select = row.querySelector('.edit-medication-select');
                        select.replaceChildren(new Option('Selectionner un medicament', ''));
                        medicines.forEach(item => select.add(new Option(item.libelle, item.id)));
                        select.value = selectedMedicine;
                    });
                    form.closest('.consultation-editor').querySelector('.add-edit-medication')
                        .addEventListener('click', () => list.append(buildMedicationRow(medicines)));
                    form.closest('.consultation-editor').querySelector('.add-edit-medication').disabled = medicines.length === 0;
                    list.addEventListener('click', event => {
                        if (event.target.closest('.remove-edit-medication')) {
                            event.target.closest('.edit-medication-row').remove();
                        }
                    });
                });
                document.querySelectorAll('.edit-consultation-toggle').forEach(button => button.disabled = false);
            }).catch(() => {
                editForms.forEach(form => {
                    form.querySelector('.edit-building').replaceChildren(new Option('Chargement impossible', ''));
                    form.querySelector('.add-edit-medication').disabled = true;
                });
                document.querySelectorAll('.edit-consultation-toggle').forEach(button => {
                    button.title = 'Chargement des options impossible. Actualisez la page.';
                });
            });

            document.querySelectorAll('.edit-consultation-toggle').forEach(button => {
                button.addEventListener('click', () => {
                    const editor = button.closest('.consultation-content').querySelector('.consultation-editor');
                    editor.hidden = !editor.hidden;
                    button.setAttribute('aria-expanded', String(!editor.hidden));
                    button.textContent = editor.hidden ? 'Modifier' : 'Fermer la modification';
                });
            });
            document.querySelectorAll('.cancel-consultation-edit').forEach(button => {
                button.addEventListener('click', () => {
                    const editor = button.closest('.consultation-editor');
                    editor.hidden = true;
                    const toggle = button.closest('.consultation-content').querySelector('.edit-consultation-toggle');
                    toggle.setAttribute('aria-expanded', 'false');
                    toggle.textContent = 'Modifier';
                });
            });
            editForms.forEach(form => form.addEventListener('submit', event => {
                const medicines = [...form.querySelectorAll('.edit-medication-row')].map(row => ({
                    medicamentId: Number(row.querySelector('.edit-medication-select').value),
                    doseMatin: Number(row.querySelector('[data-field="doseMatin"]').value),
                    doseMidi: Number(row.querySelector('[data-field="doseMidi"]').value),
                    doseSoir: Number(row.querySelector('[data-field="doseSoir"]').value),
                    dureeJours: Number(row.querySelector('[data-field="dureeJours"]').value),
                    instructions: row.querySelector('[data-field="instructions"]').value.trim()
                }));
                const dateOrdonnance = form.querySelector('[name="dateOrdonnance"]');
                dateOrdonnance.required = medicines.length > 0;
                const error = form.querySelector('.edit-form-error');
                const selectedIds = medicines.map(item => item.medicamentId);
                const invalidDose = medicines.some(item => item.doseMatin + item.doseMidi + item.doseSoir <= 0);
                let errorMessage = '';
                if (medicines.length && (!dateOrdonnance.value || medicines.some(item => !item.medicamentId))) {
                    errorMessage = 'Choisissez un medicament et une date d’ordonnance.';
                } else if (new Set(selectedIds).size !== selectedIds.length) {
                    errorMessage = 'Chaque medicament ne peut être ajoute qu’une fois.';
                } else if (invalidDose) {
                    errorMessage = 'Chaque ligne doit contenir au moins une dose positive.';
                }
                if (errorMessage) {
                    event.preventDefault();
                    error.textContent = errorMessage;
                    error.hidden = false;
                    error.scrollIntoView({ behavior: 'smooth', block: 'center' });
                    return;
                }
                error.hidden = true;
                form.querySelector('[name="ordonnanceJson"]').value = JSON.stringify(medicines);
            }));
        })();
    </script>
    <% } %>
        </div>
    </div>
</body>
</html>