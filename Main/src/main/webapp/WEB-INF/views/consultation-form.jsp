<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List,java.time.LocalDate,model.Patient,model.Consultation" %>
<%
Object selectedPatientIdValue = request.getAttribute("patientId");
String selectedPatientId = selectedPatientIdValue == null ? "" : selectedPatientIdValue.toString();
List<Patient> patients = (List<Patient>) request.getAttribute("patients");
Consultation consultation = (Consultation) request.getAttribute("consultation");
String today = LocalDate.now().toString();
String consultationDate = consultation == null || consultation.getDateConsultation() == null
    || consultation.getDateConsultation().isBlank() ? today : consultation.getDateConsultation();
String ordonnanceDate = consultation == null || consultation.getDateOrdonnance() == null
    || consultation.getDateOrdonnance().isBlank() ? today : consultation.getDateOrdonnance();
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
    <div class="application-shell">
        <jsp:include page="./sidebar.jsp" />
        <div class="application-content">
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
                        <select id="patientId" name="patientId">
                            <option value="">Selectionner un patient</option>
                            <% if (patients != null) { for (Patient patient : patients) { %>
                                <option value="<%= patient.getId() %>" <%= selectedPatientId.equals(String.valueOf(patient.getId())) ? "selected" : "" %>><%= patient.getPrenom() %> <%= patient.getNom() %></option>
                            <% } } %>
                        </select>
                    </div>
                    <div><label for="dateConsultation">Date de consultation</label><input id="dateConsultation" name="dateConsultation" type="date" required value="<%= consultationDate %>"></div>
                    <div>
                        <label for="batiment">Batiment</label>
                        <select id="batiment" name="batimentId" disabled>
                            <option value="">Chargement des batiments...</option>
                        </select>
                        <small id="building-status" role="status"></small>
                    </div>
                </div>
            </section>
            <section class="form-section">
                <h2>Constantes vitales</h2>
                <div class="form-grid">
                    <div><label for="tension">Tension (mmHg)</label><input id="tension" name="tension" type="number"></div>
                    <div><label for="bpm">Frequence cardiaque (bpm)</label><input id="bpm" name="bpm" type="number"></div>
                    <div><label for="poids">Poids (kg)</label><input id="poids" name="poids" type="number" step="any"></div>
                    <div><label for="temperature">Temperature (°C)</label><input id="temperature" name="temperature" type="number" step="any"></div>
                </div>
            </section>
            <section class="form-section prescription-editor">
                <div class="section-heading">
                    <div><p class="eyebrow">OPTIONNELLE</p><h2>Ordonnance</h2></div>
                    <button class="button button-small" type="button" id="add-medication">+ Ajouter un medicament</button>
                </div>
                <p class="muted">Sans medicament ajoute, la consultation sera enregistree sans ordonnance. <a href="<%= request.getContextPath() %>/medicaments">Gerer le catalogue</a></p>
                <div><label for="dateOrdonnance">Date de l'ordonnance</label><input id="dateOrdonnance" name="dateOrdonnance" type="date" value="<%= ordonnanceDate %>"></div>
                <small id="medication-status" role="status"></small>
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
                <div class="medication-name"><label>Medicament<select data-field="medicamentId"><option value="">Selectionner un medicament</option></select></label></div>
                <div><label>Matin<input data-field="doseMatin" type="number" step="any" value="0"></label></div>
                <div><label>Midi<input data-field="doseMidi" type="number" step="any" value="0"></label></div>
                <div><label>Soir<input data-field="doseSoir" type="number" step="any" value="0"></label></div>
                <div><label>Duree (jours)<input data-field="dureeJours" type="number" value="1"></label></div>
                <div class="medication-name"><label>Instructions<input data-field="instructions" maxlength="255" placeholder="Ex. apres le repas"></label></div>
            </div>
        </fieldset>
    </template>
    <script>
        const contextPath = '<%= request.getContextPath() %>';
        const medicationList = document.getElementById('medication-list');
        const medicationTemplate = document.getElementById('medication-template');
        const addMedicationButton = document.getElementById('add-medication');
        const buildingSelect = document.getElementById('batiment');
        let medicationCatalog = [];

        async function fetchReference(url) {
            const response = await fetch(contextPath + url, { credentials: 'same-origin' });
            if (!response.ok) throw new Error('HTTP ' + response.status);
            return response.json();
        }

        function addMedicationRow() {
            const row = medicationTemplate.content.cloneNode(true);
            const select = row.querySelector('[data-field="medicamentId"]');
            medicationCatalog.forEach(medicament => {
                const option = document.createElement('option');
                option.value = medicament.id;
                option.textContent = medicament.libelle;
                option.title = medicament.description || medicament.libelle;
                select.append(option);
            });
            medicationList.append(row);
        }

        async function loadReferences() {
            try {
                const batiments = await fetchReference('/api/batiments');
                buildingSelect.replaceChildren(new Option('Selectionner un batiment', ''));
                batiments.forEach(batiment => buildingSelect.add(new Option(batiment.nom, batiment.id)));
                buildingSelect.disabled = false;
            } catch (error) {
                document.getElementById('building-status').textContent = 'Impossible de charger les batiments.';
            }

            try {
                medicationCatalog = await fetchReference('/api/medicaments');
                addMedicationButton.disabled = false;
                if (medicationCatalog.length === 0) {
                    addMedicationButton.disabled = true;
                    document.getElementById('medication-status').textContent = 'Ajoutez d’abord un medicament au catalogue.';
                }
            } catch (error) {
                addMedicationButton.disabled = true;
                document.getElementById('medication-status').textContent = 'Impossible de charger les medicaments.';
            }
        }

        addMedicationButton.disabled = true;
        addMedicationButton.addEventListener('click', addMedicationRow);
        medicationList.addEventListener('click', event => {
            if (event.target.closest('.remove-medication')) {
                event.target.closest('.medication-row').remove();
            }
        });
        document.getElementById('consultation-form').addEventListener('submit', () => {
            const medicaments = [...medicationList.querySelectorAll('.medication-row')]
                .map(row => Object.fromEntries([...row.querySelectorAll('[data-field]')]
                    .map(input => [input.dataset.field, input.type === 'number' || input.dataset.field === 'medicamentId'
                        ? Number(input.value || 0)
                        : input.value.trim()])))
                .filter(medicament => medicament.medicamentId > 0);
            document.getElementById('ordonnanceJson').value = JSON.stringify(medicaments);
        });
        loadReferences();
    </script>
        </div>
    </div>
</body>
</html>