<%@ page contentType="text/html; charset=UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="patient.entity.Patient" %>
<%
    List<Patient> patients = (List<Patient>) request.getAttribute("patients");
    String succes = (String) request.getAttribute("succes");
    request.setAttribute("medecinActivePage", "liste");
    request.setAttribute("breadcrumbPage", "patient-list");
%>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <style><%@ include file="/WEB-INF/template/css/breadcrumb.css" %></style>
    <title>Liste des patients</title>
    <style>
        :root {
            --bg: #f3f6f7; --surface: #ffffff; --ink: #15292f; --muted: #5b6e75; --line: #dce5e8;
            --primary: #0f766e; --primary-dark: #0a5851; --primary-soft: #e3f2f0;
            --danger: #b42318; --danger-soft: #fdeceb; --success: #17703f; --success-soft: #e6f4ec;
            --radius: 10px;
            --font: "Segoe UI", system-ui, -apple-system, "Helvetica Neue", Arial, sans-serif;
        }
        *, *::before, *::after { box-sizing: border-box; }
        body { margin: 0; min-height: 100vh; display: flex; flex-direction: column; font-family: var(--font); font-size: 15px; line-height: 1.5; color: var(--ink); background: var(--bg); }
        a { color: var(--primary); text-decoration: none; }
        a:hover { text-decoration: underline; }
        :focus-visible { outline: 3px solid #5eb8ae; outline-offset: 2px; }
        h1, h2 { margin: 0; line-height: 1.25; }

        .btn { display: inline-block; padding: 10px 18px; border: 1px solid var(--primary); border-radius: 8px; background: var(--primary); color: #fff; font: inherit; font-weight: 600; cursor: pointer; transition: background .15s, border-color .15s; }
        .btn:hover { background: var(--primary-dark); border-color: var(--primary-dark); text-decoration: none; }
        .btn-secondary { background: var(--surface); color: var(--primary-dark); }
        .btn-secondary:hover { background: var(--primary-soft); color: var(--primary-dark); border-color: var(--primary); }
        .btn-danger { background: var(--surface); color: var(--danger); border-color: #e3a6a1; }
        .btn-danger:hover { background: var(--danger); border-color: var(--danger); color: #fff; }

        dialog.popup { border: 0; border-radius: 14px; padding: 0; width: min(420px, calc(100vw - 32px)); color: var(--ink); box-shadow: 0 20px 50px rgba(13, 59, 58, .35); }
        dialog.popup::backdrop { background: rgba(13, 40, 40, .5); }
        .popup-body { display: flex; align-items: flex-start; gap: 14px; padding: 24px 24px 8px; }
        .popup-icon { width: 36px; height: 36px; flex-shrink: 0; display: grid; place-items: center; border-radius: 50%; font-weight: 700; }
        .popup-success .popup-icon { background: var(--success-soft); color: var(--success); }
        .popup-error .popup-icon { background: var(--danger-soft); color: var(--danger); }
        .popup-title { margin: 0 0 4px; font-size: 17px; font-weight: 700; }
        .popup-text { margin: 0; color: var(--muted); }
        .popup-actions { display: flex; justify-content: flex-end; padding: 16px 24px 24px; margin: 0; }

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
        .wrap { width: 100%; max-width: 1000px; margin: 0 auto; padding: 32px 24px; }
        .page-title { font-size: 22px; margin-bottom: 20px; }
        @media (max-width: 860px) {
            .layout { grid-template-columns: 1fr; }
            .sidebar { position: static; height: auto; flex-direction: row; flex-wrap: wrap; align-items: center; gap: 12px; padding: 14px 16px; }
            .nav { flex-direction: row; flex-wrap: wrap; }
            .nav-title { display: none; }
            .side-bottom { margin-top: 0; margin-left: auto; flex-direction: row; align-items: center; }
            .btn-logout { width: auto; }
            .wrap { padding-left: 16px; padding-right: 16px; }
        }
        @media (prefers-reduced-motion: reduce) { * { transition: none !important; } }

        .card { background: var(--surface); border: 1px solid var(--line); border-radius: var(--radius); overflow: hidden; }
        .card-head { display: flex; align-items: center; justify-content: space-between; gap: 12px; padding: 18px 24px; border-bottom: 1px solid var(--line); }
        .card-head h2 { font-size: 17px; }
        .card-body { padding: 24px; }

        .patient-controls { display: grid; grid-template-columns: minmax(220px, 1fr) minmax(160px, 220px); gap: 16px; padding: 18px 24px; border-bottom: 1px solid var(--line); }
        .patient-control { display: flex; flex-direction: column; gap: 6px; }
        .patient-control label { font-size: 13px; font-weight: 600; }
        .patient-control input, .patient-control select { width: 100%; padding: 10px 12px; border: 1px solid #c3d0d4; border-radius: 8px; background: #fff; color: var(--ink); font: inherit; }
        .patient-control input:focus, .patient-control select:focus { outline: none; border-color: var(--primary); box-shadow: 0 0 0 3px rgba(15, 118, 110, .2); }
        .table-wrap { overflow-x: auto; }
        table { width: 100%; border-collapse: collapse; }
        th, td { padding: 14px 24px; text-align: left; border-bottom: 1px solid var(--line); vertical-align: middle; }
        thead th, thead td { background: #f7fafa; color: var(--muted); font-size: 13px; font-weight: 600; }
        tbody tr:last-child td { border-bottom: 0; }
        tbody tr:hover { background: #f7fafa; }
        td a { font-weight: 600; }
        .empty { text-align: center; color: var(--muted); padding: 32px 24px; }
        .patient-pagination { display: flex; flex-wrap: wrap; align-items: center; justify-content: space-between; gap: 12px; padding: 16px 24px; }
        .patient-results-count { margin: 0; color: var(--muted); font-size: 13px; }
        .pagination-controls, .page-numbers { display: flex; align-items: center; gap: 6px; }
        .pagination-controls button { min-height: 36px; padding: 6px 12px; border: 1px solid var(--line); border-radius: 7px; background: var(--surface); color: var(--ink); font: inherit; cursor: pointer; }
        .pagination-controls button:hover:not(:disabled) { border-color: var(--primary); color: var(--primary-dark); }
        .pagination-controls button:disabled { opacity: .5; cursor: not-allowed; }
        .pagination-controls .page-number[aria-current="page"] { border-color: var(--primary); background: var(--primary); color: #fff; font-weight: 600; }
        @media (max-width: 640px) {
            .patient-controls { grid-template-columns: 1fr; padding: 16px; }
            .patient-pagination { align-items: flex-start; padding: 16px; }
            .pagination-controls { flex-wrap: wrap; }
        }
    </style>
</head>
<body>
<div class="layout">
    <%@ include file="sidebar.jsp" %>
    <main class="main">
        <%@ include file="/WEB-INF/template/breadcrumb.jsp" %>
        <div class="wrap">
            <h1 class="page-title">Liste des patients</h1>
            <section class="card">
                <div class="card-head">
                    <h2>Patients enregistr&eacute;s</h2>
                    <a class="btn" href="${pageContext.request.contextPath}/medecin/formulaire-patient">Saisir un patient</a>
                </div>
                <div class="patient-controls" id="patient-controls" hidden>
                    <div class="patient-control">
                        <label for="patient-search">Rechercher un patient</label>
                        <input type="search" id="patient-search" aria-controls="patients-table"
                            placeholder="Nom, pr&eacute;nom, lieu, nationalit&eacute;...">
                    </div>
                    <div class="patient-control">
                        <label for="patient-sex-filter">Filtrer par sexe</label>
                        <select id="patient-sex-filter" aria-controls="patients-table">
                            <option value="">Tous les sexes</option>
                            <option value="M">Masculin</option>
                            <option value="F">F&eacute;minin</option>
                        </select>
                    </div>
                </div>
                <div class="table-wrap">
                    <table id="patients-table">
                        <thead>
                            <tr>
                                <th scope="col">Nom et pr&eacute;nom</th>
                                <th scope="col">Sexe</th>
                                <th scope="col">Date et lieu de naissance</th>
                                <th scope="col">Nationalit&eacute;</th>
                            </tr>
                        </thead>
                        <tbody id="patients-body">
                        <% if (patients == null || patients.isEmpty()) { %>
                            <tr><td colspan="4" class="empty">Aucun patient &agrave; afficher.</td></tr>
                        <% } else { %>
                            <% for (Patient p : patients) { %>
                                <tr class="patient-row">
                                    <td><a href="${pageContext.request.contextPath}/medecin/fiche-patient?utilisateurId=<%= p.getId() %>"><%= p.getNom() %> <%= p.getPrenom() %></a></td>
                                    <td><%= p.getSexe() %></td>
                                    <td><%= p.getDateNaissance() %> &agrave; <%= p.getLieuNaissance() %></td>
                                    <td><%= p.getNationalite() %></td>
                                </tr>
                            <% } %>
                        <% } %>
                            <tr id="no-patient-results" hidden>
                                <td colspan="4" class="empty">Aucun patient ne correspond aux crit&egrave;res.</td>
                            </tr>
                        </tbody>
                    </table>
                </div>
                <div class="patient-pagination" id="patient-pagination" hidden>
                    <p class="patient-results-count" id="patient-results-count" aria-live="polite"></p>
                    <nav class="pagination-controls" id="pagination-controls" aria-label="Pagination des patients">
                        <button type="button" id="previous-page">&lsaquo; Pr&eacute;c&eacute;dent</button>
                        <div class="page-numbers" id="page-numbers"></div>
                        <button type="button" id="next-page">Suivant &rsaquo;</button>
                    </nav>
                </div>
            </section>
        </div>
    </main>
</div>
    <% if (succes != null) { %>
        <dialog class="popup popup-success">
            <div class="popup-body">
                <div class="popup-icon">&#10003;</div>
                <div>
                    <p class="popup-title">Succ&egrave;s</p>
                    <p class="popup-text"><%= succes %></p>
                </div>
            </div>
            <form method="dialog" class="popup-actions"><button type="submit" class="btn">OK</button></form>
        </dialog>
    <% } %>
    <script>
        document.querySelectorAll('dialog.popup').forEach(function (d) {
            d.showModal();
            d.addEventListener('click', function (e) { if (e.target === d) { d.close(); } });
        });
    </script>
    <script>
        (function () {
            var search = document.getElementById('patient-search');
            var sexFilter = document.getElementById('patient-sex-filter');
            var controls = document.getElementById('patient-controls');
            var pagination = document.getElementById('patient-pagination');
            var paginationControls = document.getElementById('pagination-controls');
            var resultsCount = document.getElementById('patient-results-count');
            var pageNumbers = document.getElementById('page-numbers');
            var emptyResults = document.getElementById('no-patient-results');
            var rows = Array.prototype.slice.call(document.querySelectorAll('#patients-body .patient-row'));
            var pageSize = 10;
            var currentPage = 1;

            if (rows.length === 0) {
                return;
            }

            controls.hidden = false;
            pagination.hidden = false;

            function render() {
                var query = search.value.trim().toLocaleLowerCase('fr');
                var selectedSex = sexFilter.value;
                var filteredRows = rows.filter(function (row) {
                    var rowText = row.textContent.toLocaleLowerCase('fr');
                    var rowSex = row.cells[1].textContent.trim().toUpperCase();
                    return rowText.indexOf(query) !== -1 && (!selectedSex || rowSex === selectedSex);
                });
                var pageCount = Math.max(1, Math.ceil(filteredRows.length / pageSize));
                currentPage = Math.min(currentPage, pageCount);

                rows.forEach(function (row) { row.hidden = true; });
                var firstIndex = (currentPage - 1) * pageSize;
                var visibleRows = filteredRows.slice(firstIndex, firstIndex + pageSize);
                visibleRows.forEach(function (row) { row.hidden = false; });

                emptyResults.hidden = filteredRows.length !== 0;
                paginationControls.hidden = filteredRows.length === 0;
                resultsCount.textContent = filteredRows.length === 0
                    ? 'Aucun patient ne correspond aux critères.'
                    : 'Affichage de ' + (firstIndex + 1) + ' à ' +
                        (firstIndex + visibleRows.length) + ' sur ' + filteredRows.length + ' patient(s)';

                while (pageNumbers.firstChild) {
                    pageNumbers.removeChild(pageNumbers.firstChild);
                }
                var firstPage = Math.max(1, currentPage - 2);
                var lastPage = Math.min(pageCount, firstPage + 4);
                firstPage = Math.max(1, lastPage - 4);
                for (var page = firstPage; page <= lastPage; page++) {
                    var button = document.createElement('button');
                    button.type = 'button';
                    button.className = 'page-number';
                    button.textContent = page;
                    button.setAttribute('aria-label', 'Page ' + page);
                    if (page === currentPage) {
                        button.setAttribute('aria-current', 'page');
                    }
                    button.addEventListener('click', function (event) {
                        currentPage = Number(event.currentTarget.textContent);
                        render();
                    });
                    pageNumbers.appendChild(button);
                }

                document.getElementById('previous-page').disabled = currentPage === 1;
                document.getElementById('next-page').disabled = currentPage === pageCount;
            }

            search.addEventListener('input', function () {
                currentPage = 1;
                render();
            });
            sexFilter.addEventListener('change', function () {
                currentPage = 1;
                render();
            });
            document.getElementById('previous-page').addEventListener('click', function () {
                currentPage--;
                render();
            });
            document.getElementById('next-page').addEventListener('click', function () {
                currentPage++;
                render();
            });
            render();
        })();
    </script>
</body>
</html>
