<%@ page import="java.util.List,model.Patient" %>
<%
Object selectedPatientIdValue = request.getAttribute("patientId");
String selectedPatientId = selectedPatientIdValue == null ? "" : selectedPatientIdValue.toString();
List<Patient> patients = (List<Patient>) request.getAttribute("patients");
String error = (String) request.getAttribute("error");
%>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Nouvelle consultation | Sante</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/health.css">
</head>
<body>
    <header class="topbar">
        <a class="brand" href="<%= request.getContextPath() %>/patients"><span class="brand-mark">+</span> Sante</a>
        <div class="topbar-actions"><span class="role-label">Espace medecin</span>
            <form action="<%= request.getContextPath() %>/logout" method="post"><button class="button button-quiet" type="submit">Deconnexion</button></form>
        </div>
    </header>
    <main class="content-shell narrow-shell">
        <a class="back-link" href="<%= request.getContextPath() %>/patients">Retour aux patients</a>
        <div class="page-heading"><div><p class="eyebrow">NOUVEAU SUIVI</p><h1>Consultation</h1></div></div>
        <% if (error != null) { %><p class="alert" role="alert"><%= error %></p><% } %>
        <form class="patient-form consultation-form" action="<%= request.getContextPath() %>/consultations/create" method="post" id="consultation-form">
            <section class="form-section">
                <h2>Patient et consultation</h2>
                <div class="form-grid">
                    <div class="full-width">
                        <label for="patientId">Patient</label>
                        <select id="patientId" name="patientId" required>
                            <option value="">Selectionner un patient</option>
                            <% if (patients != null) { for (Patient patient : patients) { %>
                                <option value="<%= patient.getId() %>" <%= selectedPatientId.equals(String.valueOf(patient.getId())) ? "selected" : "" %>><%= patient.getPrenom() %> <%= patient.getNom() %></option>
                            <% } } %>
                        </select>
                    </div>
                    <div>
                        <label for="batiment">Batiment</label>
                        <input id="batiment" name="batiment" maxlength="100" required>
                    </div>
                </div>
            </section>
            <section class="form-section">
                <h2>Constantes vitales</h2>
                <div class="form-grid">
                    <div><label for="tension">Tension (mmHg)</label><input id="tension" name="tension" type="number" min="30" max="300" required></div>
                    <div><label for="bpm">Frequence cardiaque (bpm)</label><input id="bpm" name="bpm" type="number" min="20" max="250" required></div>
                    <div><label for="poids">Poids (kg)</label><input id="poids" name="poids" type="number" min="1" max="500" step="0.01" required></div>
                    <div><label for="temperature">Temperature (°C)</label><input id="temperature" name="temperature" type="number" min="30" max="45" step="0.1" required></div>
                </div>
            </section>
            <section class="form-section prescription-editor">
                <div class="section-heading">
                    <div><p class="eyebrow">OPTIONNELLE</p><h2>Ordonnance</h2></div>
                    <button class="button button-small" type="button" id="add-medication">+ Ajouter un medicament</button>
                </div>
                <p class="muted">Sans medicament ajoute, la consultation sera enregistree sans ordonnance.</p>
                <div id="medication-list" class="medication-list" aria-live="polite"></div>
                <input type="hidden" name="ordonnanceJson" id="ordonnanceJson" value="[]">
            </section>
            <div class="form-actions">
                <a class="button" href="<%= request.getContextPath() %>/patients">Annuler</a>
                <button class="button button-primary" type="submit">Enregistrer la consultation</button>
            </div>
        </form>
    </main>
    <template id="medication-template">
        <fieldset class="medication-row">
            <legend>Medicament</legend>
            <button class="icon-button remove-medication" type="button" aria-label="Retirer ce medicament" title="Retirer">×</button>
            <div class="medication-fields">
                <div class="medication-name"><label>Nom du medicament</label><input data-field="medicament" maxlength="150" autocomplete="off"></div>
                <div><label>Matin</label><input data-field="doseMatin" type="number" min="0" max="99.99" step="0.25" value="0"></div>
                <div><label>Midi</label><input data-field="doseMidi" type="number" min="0" max="99.99" step="0.25" value="0"></div>
                <div><label>Soir</label><input data-field="doseSoir" type="number" min="0" max="99.99" step="0.25" value="0"></div>
                <div><label>Duree (jours)</label><input data-field="dureeJours" type="number" min="1" max="365" value="1"></div>
                <div class="medication-name"><label>Instructions</label><input data-field="instructions" maxlength="255" placeholder="Ex. apres le repas"></div>
            </div>
        </fieldset>
    </template>
    <script>
        const medicationList = document.getElementById('medication-list');
        const medicationTemplate = document.getElementById('medication-template');
        document.getElementById('add-medication').addEventListener('click', () => {
            medicationList.append(medicationTemplate.content.cloneNode(true));
        });
        medicationList.addEventListener('click', event => {
            if (event.target.closest('.remove-medication')) {
                event.target.closest('.medication-row').remove();
            }
        });
        document.getElementById('consultation-form').addEventListener('submit', () => {
            const medicaments = [...medicationList.querySelectorAll('.medication-row')]
                .map(row => Object.fromEntries([...row.querySelectorAll('[data-field]')]
                    .map(input => [input.dataset.field, input.type === 'number'
                        ? Number(input.value || 0)
                        : input.value.trim()])))
                .filter(medicament => medicament.medicament !== '');
            document.getElementById('ordonnanceJson').value = JSON.stringify(medicaments);
        });
    </script>
</body>
</html>