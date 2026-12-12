<%@ page contentType="text/html; charset=UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="patient.entity.Patient" %>
<%
    String succes = (String) request.getAttribute("succes");
    String utilisateur = (String) request.getAttribute("utilisateur");
    String role = (String) request.getAttribute("role");
    List<Patient> patients = (List<Patient>) request.getAttribute("patients");
    request.setAttribute("breadcrumbPage", "patient-dashboard");
%>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <style><%@ include file="/WEB-INF/template/css/breadcrumb.css" %></style>
    <title>Tableau de bord</title>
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

        .table-wrap { overflow-x: auto; }
        table { width: 100%; border-collapse: collapse; }
        th, td { padding: 14px 24px; text-align: left; border-bottom: 1px solid var(--line); vertical-align: middle; }
        thead td { background: #f7fafa; color: var(--muted); font-size: 13px; font-weight: 600; }
        tbody tr:last-child td { border-bottom: 0; }
        tbody tr:hover { background: #f7fafa; }
        td a { font-weight: 600; }
        .empty { text-align: center; color: var(--muted); padding: 32px 24px; }
    </style>
</head>
<body>
<div class="layout">
    <aside class="sidebar">
        <div class="brand"><span class="brand-mark">+</span> InfoPatient</div>
        <nav class="nav">
            <p class="nav-title">Patients</p>
                <a class="nav-link" href="listePatient.jsp">Liste des patients</a>
                <a class="nav-link" href="formulairePatient.jsp">Saisir un patient</a>
        </nav>
        <div class="side-bottom">
            <div class="side-user">
                <strong><%= utilisateur %></strong>
                <span class="badge"><%= role %></span>
            </div>
            <a class="btn-logout" href="${pageContext.request.contextPath}/logout">Se d&eacute;connecter</a>
        </div>
    </aside>
    <main class="main">
        <%@ include file="/WEB-INF/template/breadcrumb.jsp" %>
        <div class="wrap">
            <h1 class="page-title">Tableau de bord</h1>
            <section class="card">
                <div class="card-head">
                    <h2>Patients</h2>
                </div>
                <div class="table-wrap">
                    <table>
                        <thead>
                            <tr>
                                <td>Nom et pr&eacute;nom</td>
                                <td>Sexe</td>
                                <td>Date et lieu de naissance</td>
                                <td>Nationalit&eacute;</td>
                            </tr>
                        </thead>
                        <tbody>
                        <% if (patients == null || patients.isEmpty()) { %>
                            <tr><td colspan="4" class="empty">Aucun patient &agrave; afficher.</td></tr>
                        <% } else { %>
                            <% for (Patient p : patients) { %>
                                <tr>
                                    <td><%= p.getNom() %> <%= p.getPrenom() %></td>
                                    <td><%= p.getSexe() %></td>
                                    <td><%= p.getDateNaissance() %> &agrave; <%= p.getLieuNaissance() %></td>
                                    <td><%= p.getNationalite() %></td>
                                </tr>
                            <% } %>
                        <% } %>
                        </tbody>
                    </table>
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
</body>
</html>
