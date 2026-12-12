<%@ page contentType="text/html; charset=UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="java.time.LocalDateTime" %>
<%@ page import="java.time.format.DateTimeFormatter" %>
<%@ page import="patient.entity.Emplacement" %>
<%@ page import="patient.entity.Medicament" %>
<%@ page import="patient.entity.Patient" %>
<%
    Patient patient = (Patient) request.getAttribute("patient");
    List<Emplacement> emplacements = (List<Emplacement>) request.getAttribute("emplacements");
    List<Medicament> medicaments = (List<Medicament>) request.getAttribute("medicaments");
    LocalDateTime dateHeureInitiale = (LocalDateTime) request.getAttribute("dateHeureInitiale");
    if (dateHeureInitiale == null) {
        dateHeureInitiale = LocalDateTime.now().withSecond(0).withNano(0);
    }
    String erreur = (String) request.getAttribute("erreur");
    request.setAttribute("medecinActivePage", "fiche");
    request.setAttribute("breadcrumbPage", "consultation-create");
    request.setAttribute("breadcrumbPatientId", patient.getId());
%>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <style><%@ include file="/WEB-INF/template/css/breadcrumb.css" %></style>
    <title>Nouvelle consultation</title>
    <style>
        :root {
            --bg: #f3f6f7; --surface: #ffffff; --ink: #15292f; --muted: #5b6e75; --line: #dce5e8;
            --primary: #0f766e; --primary-dark: #0a5851; --primary-soft: #e3f2f0; --danger: #b42318;
            --radius: 10px; --font: "Segoe UI", system-ui, -apple-system, "Helvetica Neue", Arial, sans-serif;
        }
        *, *::before, *::after { box-sizing: border-box; }
        body { margin: 0; min-height: 100vh; display: flex; flex-direction: column; font-family: var(--font); font-size: 15px; line-height: 1.5; color: var(--ink); background: var(--bg); }
        a { color: var(--primary); text-decoration: none; }
        a:hover { text-decoration: underline; }
        :focus-visible { outline: 3px solid #5eb8ae; outline-offset: 2px; }
        .layout { flex: 1; display: grid; grid-template-columns: 248px minmax(0, 1fr); min-height: 100vh; }
        .sidebar { position: sticky; top: 0; height: 100vh; display: flex; flex-direction: column; gap: 28px; padding: 24px 16px; background: #0d3b3a; color: #cfe4e2; }
        .brand { display: flex; align-items: center; gap: 10px; padding: 0 8px; font-size: 18px; font-weight: 700; color: #fff; }
        .brand-mark { width: 32px; height: 32px; border-radius: 8px; background: #2fb5a6; color: #0d3b3a; display: grid; place-items: center; font-weight: 800; }
        .nav { display: flex; flex-direction: column; gap: 4px; }
        .nav-title { margin: 0 8px 6px; font-size: 13px; color: #8fb3b0; }
        .nav-link { display: block; padding: 10px 12px; border-radius: 8px; color: #cfe4e2; font-weight: 500; }
        .nav-link:hover { background: rgba(255, 255, 255, .08); text-decoration: none; }
        .nav-link.active { background: #fff; color: var(--primary-dark); font-weight: 600; }
        .side-bottom { margin-top: auto; display: flex; flex-direction: column; gap: 12px; }
        .side-user { padding: 12px; border-radius: 8px; background: rgba(255, 255, 255, .07); font-size: 14px; display: flex; align-items: center; justify-content: space-between; gap: 8px; }
        .side-user strong { color: #fff; font-weight: 600; overflow-wrap: anywhere; }
        .badge { display: inline-block; padding: 2px 10px; border-radius: 999px; background: var(--primary-soft); color: var(--primary-dark); font-size: 13px; font-weight: 600; }
        .btn-logout { display: block; width: 100%; padding: 10px 12px; border: 1px solid rgba(255, 255, 255, .35); border-radius: 8px; background: transparent; color: #ffd9d6; font-weight: 600; text-align: center; }
        .btn-logout:hover { background: var(--danger); border-color: var(--danger); color: #fff; text-decoration: none; }
        .main { min-width: 0; }
        .wrap { width: 100%; max-width: 800px; margin: 0 auto; padding: 32px 24px; }
        h1 { margin: 0 0 20px; font-size: 22px; line-height: 1.25; }
        .card { background: var(--surface); border: 1px solid var(--line); border-radius: var(--radius); overflow: hidden; }
        .card-head { padding: 18px 24px; border-bottom: 1px solid var(--line); font-size: 17px; font-weight: 700; }
        .card-body { padding: 24px; }
        .section-title { margin: 28px 0 16px; font-size: 17px; }
        .field-grid { display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 16px; }
        .field { display: flex; flex-direction: column; gap: 6px; margin-bottom: 16px; }
        label { font-size: 14px; font-weight: 600; }
        input, select { width: 100%; padding: 10px 12px; border: 1px solid #c3d0d4; border-radius: 8px; background: #fff; color: var(--ink); font: inherit; }
        input:focus, select:focus { outline: none; border-color: var(--primary); box-shadow: 0 0 0 3px rgba(15, 118, 110, .2); }
        .patient-name { margin: 0 0 20px; color: var(--muted); }
        .error { margin: 0 0 20px; color: var(--danger); }
        .actions { display: flex; flex-wrap: wrap; gap: 12px; }
        .medicine-row { display: grid; grid-template-columns: repeat(3, minmax(0, 1fr)); gap: 12px; margin: 12px 0; padding: 16px; border: 1px solid var(--line); border-radius: 8px; }
        .medicine-row .medicine-select { grid-column: span 2; }
        .remove-medicine { align-self: end; margin-bottom: 16px; }
        .btn { display: inline-block; padding: 10px 18px; border: 1px solid var(--primary); border-radius: 8px; background: var(--primary); color: #fff; font: inherit; font-weight: 600; cursor: pointer; }
        .btn:hover { background: var(--primary-dark); border-color: var(--primary-dark); text-decoration: none; }
        .btn-secondary { background: var(--surface); color: var(--primary-dark); }
        .btn-secondary:hover { background: var(--primary-soft); color: var(--primary-dark); }
        .btn-danger { background: var(--surface); color: var(--danger); border-color: #e3a6a1; }
        .btn-danger:hover { background: var(--danger); color: #fff; }
        .btn:disabled { opacity: .55; cursor: not-allowed; }
        @media (max-width: 700px) { .field-grid, .medicine-row { grid-template-columns: 1fr; } .medicine-row .medicine-select { grid-column: auto; } }
        @media (max-width: 860px) {
            .layout { grid-template-columns: 1fr; }
            .sidebar { position: static; height: auto; flex-direction: row; flex-wrap: wrap; align-items: center; gap: 12px; padding: 14px 16px; }
            .nav { flex-direction: row; flex-wrap: wrap; }
            .nav-title { display: none; }
            .side-bottom { margin-top: 0; margin-left: auto; flex-direction: row; align-items: center; }
            .btn-logout { width: auto; }
            .wrap { padding-left: 16px; padding-right: 16px; }
        }
    </style>
</head>
<body>
<div class="layout">
    <%@ include file="sidebar.jsp" %>
    <main class="main">
        <%@ include file="/WEB-INF/template/breadcrumb.jsp" %>
        <div class="wrap">
            <h1>Nouvelle consultation</h1>
            <section class="card">
                <div class="card-head">Patient : <%= patient.getNom() %> <%= patient.getPrenom() %></div>
                <form class="card-body" id="consultation-form" action="${pageContext.request.contextPath}/medecin/save-consultation" method="post">
                    <input type="hidden" name="patientId" value="<%= patient.getId() %>">
                    <input type="hidden" name="lignesMedicaments" id="lignesMedicaments">
                    <p class="patient-name">Le médecin connecté sera associé automatiquement à cette consultation.</p>
                    <% if (erreur != null) { %>
                        <p class="error"><%= erreur %></p>
                    <% } %>

                    <h2 class="section-title">Consultation</h2>
                    <div class="field-grid">
                        <div class="field">
                            <label for="emplacementId">Emplacement</label>
                            <select id="emplacementId" name="emplacementId" required>
                                <option value="">Choisir un emplacement</option>
                                <% if (emplacements != null) { %>
                                    <% for (Emplacement emplacement : emplacements) { %>
                                        <option value="<%= emplacement.getId() %>"><%= emplacement.getLibelle() %></option>
                                    <% } %>
                                <% } %>
                            </select>
                        </div>
                        <div class="field">
                            <label for="dateHeure">Date et heure</label>
                            <input type="datetime-local" id="dateHeure" name="dateHeure"
                                value="<%= dateHeureInitiale.format(DateTimeFormatter.ofPattern("yyyy-MM-dd'T'HH:mm")) %>" required>
                        </div>
                    </div>

                    <h2 class="section-title">Constantes de l'ordonnance</h2>
                    <div class="field-grid">
                        <div class="field">
                            <label for="temperature">Temp&eacute;rature</label>
                            <input type="number" id="temperature" name="temperature" min="0.1" max="999.9" step="0.1" required>
                        </div>
                        <div class="field">
                            <label for="poids">Poids</label>
                            <input type="number" id="poids" name="poids" min="0.01" max="999.99" step="0.01" required>
                        </div>
                        <div class="field">
                            <label for="pulsation">Pulsation</label>
                            <input type="number" id="pulsation" name="pulsation" min="1" step="1" required>
                        </div>
                        <div class="field">
                            <label for="tensionSystolique">Tension systolique</label>
                            <input type="number" id="tensionSystolique" name="tensionSystolique" min="1" step="1" required>
                        </div>
                        <div class="field">
                            <label for="tensionDiastolique">Tension diastolique</label>
                            <input type="number" id="tensionDiastolique" name="tensionDiastolique" min="1" step="1" required>
                        </div>
                    </div>

                    <h2 class="section-title">M&eacute;dicaments prescrits</h2>
                    <div id="medicament-list"></div>
                    <template id="medicament-template">
                        <div class="medicine-row">
                            <div class="field medicine-select">
                                <label>M&eacute;dicament</label>
                                <select class="medicament-id" required>
                                    <option value="">Choisir un m&eacute;dicament</option>
                                    <% if (medicaments != null) { %>
                                        <% for (Medicament medicament : medicaments) { %>
                                            <option value="<%= medicament.getId() %>"><%= medicament.getLibelle() %></option>
                                        <% } %>
                                    <% } %>
                                </select>
                            </div>
                            <div class="field">
                                <label>Dose matin</label>
                                <input class="dose-matin" type="number" min="0" step="1" value="0" required>
                            </div>
                            <div class="field">
                                <label>Dose midi</label>
                                <input class="dose-midi" type="number" min="0" step="1" value="0" required>
                            </div>
                            <div class="field">
                                <label>Dose soir</label>
                                <input class="dose-soir" type="number" min="0" step="1" value="0" required>
                            </div>
                            <div class="field">
                                <label>Dur&eacute;e (jours)</label>
                                <input class="duree-jours" type="number" min="1" step="1" value="1" required>
                            </div>
                            <button type="button" class="btn btn-danger remove-medicine">Retirer</button>
                        </div>
                    </template>
                    <div class="actions" style="margin: 12px 0 24px;">
                        <button type="button" class="btn btn-secondary" id="add-medicament"
                            <%= medicaments == null || medicaments.isEmpty() ? "disabled" : "" %>>Ajouter un m&eacute;dicament</button>
                    </div>

                    <div class="actions">
                        <button type="submit" class="btn"
                            <%= emplacements == null || emplacements.isEmpty() || medicaments == null || medicaments.isEmpty() ? "disabled" : "" %>>
                            Enregistrer la consultation</button>
                        <a class="btn btn-secondary" href="${pageContext.request.contextPath}/medecin/fiche-patient?utilisateurId=<%= patient.getId() %>">Annuler</a>
                    </div>
                </form>
            </section>
        </div>
    </main>
</div>
<script>
    (function () {
        var form = document.getElementById('consultation-form');
        var rows = document.getElementById('medicament-list');
        var template = document.getElementById('medicament-template');

        function ajouterMedicament() {
            rows.appendChild(template.content.cloneNode(true));
        }

        document.getElementById('add-medicament').addEventListener('click', ajouterMedicament);
        rows.addEventListener('click', function (event) {
            if (event.target.classList.contains('remove-medicine') && rows.children.length > 1) {
                event.target.closest('.medicine-row').remove();
            }
        });
        form.addEventListener('submit', function (event) {
            var lignes = [];
            var valides = true;
            rows.querySelectorAll('.medicine-row').forEach(function (row) {
                var doses = [
                    row.querySelector('.dose-matin'),
                    row.querySelector('.dose-midi'),
                    row.querySelector('.dose-soir')
                ];
                doses.forEach(function (dose) { dose.setCustomValidity(''); });
                if (doses.every(function (dose) { return Number(dose.value) === 0; })) {
                    doses[0].setCustomValidity('Indiquez au moins une dose supérieure à zéro.');
                    doses[0].reportValidity();
                    valides = false;
                }
                lignes.push([
                    row.querySelector('.medicament-id').value,
                    doses[0].value,
                    doses[1].value,
                    doses[2].value,
                    row.querySelector('.duree-jours').value
                ].join(':'));
            });
            if (!valides || lignes.length === 0) {
                event.preventDefault();
                return;
            }
            document.getElementById('lignesMedicaments').value = lignes.join(';');
        });
        ajouterMedicament();
    })();
</script>
</body>
</html>
