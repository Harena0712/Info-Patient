<%@ page contentType="text/html; charset=UTF-8" %>
<%
    String erreur = (String) request.getAttribute("erreur");
%>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Saisir un patient</title>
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

        .form-grid { display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 20px; }
        .field { display: flex; flex-direction: column; gap: 6px; }
        label { font-size: 14px; font-weight: 600; }
        input[type="text"], input[type="password"], input[type="date"], select { width: 100%; padding: 10px 12px; border: 1px solid #c3d0d4; border-radius: 8px; background: #fff; color: var(--ink); font: inherit; }
        input:focus, select:focus { outline: none; border-color: var(--primary); box-shadow: 0 0 0 3px rgba(15, 118, 110, .2); }
        .actions { display: flex; flex-wrap: wrap; gap: 12px; margin-top: 24px; }
        @media (max-width: 700px) { .form-grid { grid-template-columns: 1fr; } }
    </style>
</head>
<body>
<div class="layout">
    <aside class="sidebar">
        <div class="brand"><span class="brand-mark">+</span> InfoPatient</div>
        <nav class="nav">
            <p class="nav-title">Patients</p>
                <a class="nav-link" href="${pageContext.request.contextPath}/medecin/liste-patients">Liste des patients</a>
                <a class="nav-link active" href="${pageContext.request.contextPath}/medecin/formulaire-patient">Saisir un patient</a>
        </nav>
        <div class="side-bottom">
            <a class="btn-logout" href="${pageContext.request.contextPath}/logout">Se d&eacute;connecter</a>
        </div>
    </aside>
    <main class="main">
        <div class="wrap">
            <h1 class="page-title">Saisir un patient</h1>
            <section class="card">
                <div class="card-head"><h2>Informations du patient</h2></div>
                <form class="card-body" action="${pageContext.request.contextPath}/medecin/save-patient" method="post">
                    <div class="form-grid">
                        <div class="field">
                            <label for="nom">Nom</label>
                            <input type="text" id="nom" name="patient.nom" placeholder="Nom" required>
                        </div>
                        <div class="field">
                            <label for="prenom">Pr&eacute;nom</label>
                            <input type="text" id="prenom" name="patient.prenom" placeholder="Pr&eacute;nom" required>
                        </div>
                        <div class="field">
                            <label for="sexe">Sexe</label>
                            <select id="sexe" name="patient.sexe">
                                <option value="M">M</option>
                                <option value="F">F</option>
                            </select>
                        </div>
                        <div class="field">
                            <label for="dateNaissance">Date de naissance</label>
                            <input type="date" id="dateNaissance" name="patient.dateNaissance" required>
                        </div>
                        <div class="field">
                            <label for="lieuNaissance">Lieu de naissance</label>
                            <input type="text" id="lieuNaissance" name="patient.lieuNaissance" placeholder="Lieu de naissance" required>
                        </div>
                        <div class="field">
                            <label for="nationalite">Nationalit&eacute;</label>
                            <input type="text" id="nationalite" name="patient.nationalite" placeholder="Nationalit&eacute;" required>
                        </div>
                    </div>
                    <div class="actions">
                        <button type="submit" class="btn">Enregistrer</button>
                        <a class="btn btn-secondary" href="${pageContext.request.contextPath}/medecin/liste-patients">Annuler</a>
                    </div>
                </form>
            </section>
        </div>
    </main>
</div>
    <% if (erreur != null) { %>
        <dialog class="popup popup-error">
            <div class="popup-body">
                <div class="popup-icon">!</div>
                <div>
                    <p class="popup-title">Erreur</p>
                    <p class="popup-text"><%= erreur %></p>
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
