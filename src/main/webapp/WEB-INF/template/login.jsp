<%@ page contentType="text/html; charset=UTF-8" %>
<%
    String erreur = (String) request.getAttribute("erreur");
%>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Connexion</title>
    <style>
        :root {
            --bg: #f4f7f8; --surface: #ffffff; --ink: #0d3b3a; --muted: #5b6e75; --line: #d5e0e3;
            --primary: #0f766e; --primary-dark: #0a5851; --primary-soft: #e3f2f0;
            --deep: #0d3b3a; --accent: #2fb5a6;
            --danger: #b42318; --danger-soft: #fdeceb;
            --font: "Segoe UI", system-ui, -apple-system, "Helvetica Neue", Arial, sans-serif;
        }
        *, *::before, *::after { box-sizing: border-box; }
        body { margin: 0; min-height: 100vh; font-family: var(--font); font-size: 15px; line-height: 1.5; color: var(--ink); background: var(--bg); }
        :focus-visible { outline: 3px solid #5eb8ae; outline-offset: 2px; }
        h1, h2, p { margin: 0; }

        .login { min-height: 100vh; display: grid; grid-template-columns: 1fr 1fr; }

        /* ---------- Panneau gauche ---------- */
        .hero { position: relative; overflow: hidden; display: flex; flex-direction: column; justify-content: space-between; padding: 40px; background: var(--deep); color: #fff; }
        .hero .circle { position: absolute; border-radius: 50%; background: rgba(47, 181, 166, .22); pointer-events: none; }
        .hero .c1 { width: 420px; height: 420px; top: -210px; left: -120px; }
        .hero .c2 { width: 300px; height: 300px; right: -60px; bottom: 150px; background: rgba(47, 181, 166, .16); }
        .hero .c3 { width: 380px; height: 380px; right: -30px; bottom: -150px; background: rgba(255, 255, 255, .10); }
        .hero .c4 { width: 120px; height: 120px; left: -40px; bottom: 170px; background: rgba(255, 255, 255, .10); }
        .hero > *:not(.circle) { position: relative; z-index: 1; }

        .brand { display: flex; align-items: center; gap: 12px; }
        .brand-mark { width: 42px; height: 42px; border-radius: 50%; background: #fff; color: var(--primary); display: grid; place-items: center; font-size: 24px; font-weight: 800; border: 3px solid #cfe9e5; }
        .brand-name { font-size: 18px; font-weight: 600; line-height: 1.2; }
        .brand-sub { font-size: 13px; color: #b9d6d3; }

        .hero-text h2 { font-size: clamp(32px, 3.6vw, 46px); font-weight: 500; line-height: 1.2; }
        .hero-text h2 em { font-style: normal; color: var(--accent); }
        .hero-text p { margin-top: 18px; max-width: 440px; font-size: 14px; color: #cfe4e2; }
        .hero-foot { font-size: 13px; color: #b9d6d3; }

        /* ---------- Panneau droit ---------- */
        .panel { display: flex; align-items: center; justify-content: center; padding: 48px 32px; background: var(--bg); }
        .panel-in { width: 100%; max-width: 360px; }
        .panel h1 { font-size: 28px; font-weight: 700; line-height: 1.2; }
        .hint { margin: 6px 0 28px; font-size: 13px; color: var(--muted); }

        .field + .field { margin-top: 18px; }
        .field-row { display: flex; align-items: baseline; justify-content: space-between; gap: 8px; margin-bottom: 6px; }
        label { font-size: 13px; font-weight: 600; }
        .forgot { font-size: 12px; color: var(--primary); text-decoration: none; }
        .forgot:hover { text-decoration: underline; }

        .input-wrap { position: relative; }
        input[type="text"], input[type="password"] {
            width: 100%; padding: 12px 14px; border: 1px solid var(--line); border-radius: 12px;
            background: #fff; color: var(--ink); font: inherit; transition: border-color .15s, box-shadow .15s;
        }
        input::placeholder { color: #8a9ba1; }
        input:focus { outline: none; border-color: var(--primary); box-shadow: 0 0 0 3px rgba(15, 118, 110, .18); }
        .input-wrap input[type="password"], .input-wrap input.has-toggle { padding-right: 44px; }
        .toggle-pwd { position: absolute; top: 50%; right: 8px; transform: translateY(-50%); width: 32px; height: 32px; display: grid; place-items: center; border: 0; border-radius: 8px; background: transparent; color: #6b7f86; cursor: pointer; }
        .toggle-pwd:hover { background: var(--primary-soft); color: var(--primary-dark); }
        .toggle-pwd .eye-off { display: none; }
        .toggle-pwd[aria-pressed="true"] .eye { display: none; }
        .toggle-pwd[aria-pressed="true"] .eye-off { display: block; }

        .remember { display: flex; align-items: center; gap: 8px; margin-top: 16px; font-size: 13px; font-weight: 600; cursor: pointer; }
        .remember input { width: 16px; height: 16px; margin: 0; accent-color: var(--primary); }

        .btn-login { width: 100%; margin-top: 20px; padding: 13px 18px; border: 0; border-radius: 12px; background: var(--deep); color: #fff; font: inherit; font-weight: 600; cursor: pointer; transition: background .15s; }
        .btn-login:hover { background: var(--primary); }
        .reserved { margin-top: 18px; text-align: center; font-size: 12px; color: var(--muted); }

        /* ---------- Popup (messages d'erreur) ---------- */
        dialog.popup { border: 0; border-radius: 14px; padding: 0; width: min(420px, calc(100vw - 32px)); color: var(--ink); box-shadow: 0 20px 50px rgba(13, 59, 58, .35); }
        dialog.popup::backdrop { background: rgba(13, 40, 40, .5); }
        .popup-body { display: flex; align-items: flex-start; gap: 14px; padding: 24px 24px 8px; }
        .popup-icon { width: 36px; height: 36px; flex-shrink: 0; display: grid; place-items: center; border-radius: 50%; font-weight: 700; background: var(--danger-soft); color: var(--danger); }
        .popup-title { margin: 0 0 4px; font-size: 17px; font-weight: 700; }
        .popup-text { margin: 0; color: var(--muted); }
        .popup-actions { display: flex; justify-content: flex-end; padding: 16px 24px 24px; margin: 0; }
        .popup-actions .btn { padding: 10px 22px; border: 0; border-radius: 8px; background: var(--primary); color: #fff; font: inherit; font-weight: 600; cursor: pointer; }
        .popup-actions .btn:hover { background: var(--primary-dark); }

        @media (max-width: 860px) {
            .login { grid-template-columns: 1fr; }
            .hero { padding: 28px 24px 32px; gap: 28px; }
            .hero-foot { display: none; }
            .hero-text h2 { font-size: 30px; }
            .panel { padding: 36px 24px 48px; }
        }
        @media (prefers-reduced-motion: reduce) { * { transition: none !important; } }
    </style>
</head>
<body>
    <main class="login">

        <!-- Panneau gauche : présentation -->
        <section class="hero" aria-label="Présentation">
            <span class="circle c1" aria-hidden="true"></span>
            <span class="circle c2" aria-hidden="true"></span>
            <span class="circle c3" aria-hidden="true"></span>
            <span class="circle c4" aria-hidden="true"></span>

            <div class="brand">
                <span class="brand-mark" aria-hidden="true">+</span>
                <div>
                    <div class="brand-name">InfoPatient</div>
                    <div class="brand-sub">Plateforme m&eacute;dicale</div>
                </div>
            </div>

            <div class="hero-text">
                <h2>G&eacute;rez vos <em>patients</em> en toute simplicit&eacute;</h2>
                <p>Consultez les dossiers, enregistrez de nouveaux patients et suivez les consultations depuis un seul tableau de bord.</p>
            </div>

            <div class="hero-foot">&copy; 2026 &middot; Tous droits r&eacute;serv&eacute;s</div>
        </section>

        <!-- Panneau droit : formulaire -->
        <section class="panel">
            <div class="panel-in">
                <h1>Connexion</h1>
                <p class="hint">Entrez vos identifiants pour acc&eacute;der au tableau de bord</p>

                <form action="${pageContext.request.contextPath}/login" method="post">
                    <div class="field">
                        <div class="field-row"><label for="username">Nom d'utilisateur</label></div>
                        <input type="text" id="username" name="username" placeholder="Nom d'utilisateur" value="Dr.rasolofo" autocomplete="username" required>
                    </div>
                    <div class="field">
                        <div class="field-row">
                            <label for="password">Mot de passe</label>
                            <a class="forgot" href="#">Mot de passe oubli&eacute; ?</a>
                        </div>
                        <div class="input-wrap">
                            <input type="password" id="password" name="password" placeholder="Mot de passe" value="1234" autocomplete="current-password" required>
                            <button type="button" class="toggle-pwd" id="togglePwd" aria-label="Afficher le mot de passe" aria-pressed="false" aria-controls="password">
                                <svg class="eye" width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M1 12s4-7 11-7 11 7 11 7-4 7-11 7S1 12 1 12z"/><circle cx="12" cy="12" r="3"/></svg>
                                <svg class="eye-off" width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M17.9 17.9A10.9 10.9 0 0 1 12 19C5 19 1 12 1 12a18.5 18.5 0 0 1 5.1-5.9M9.9 4.2A10.7 10.7 0 0 1 12 4c7 0 11 8 11 8a18.5 18.5 0 0 1-2.2 3.2M1 1l22 22"/><path d="M14.1 14.1a3 3 0 1 1-4.2-4.2"/></svg>
                            </button>
                        </div>
                    </div>

                    <label class="remember"><input type="checkbox" name="remember" value="1"> Se souvenir de moi</label>

                    <button type="submit" class="btn-login">Se connecter</button>
                </form>
                <p class="reserved">Acc&egrave;s r&eacute;serv&eacute; au personnel m&eacute;dical</p>
            </div>
        </section>
    </main>

    <% if (erreur != null) { %>
        <dialog class="popup">
            <div class="popup-body">
                <div class="popup-icon">!</div>
                <div>
                    <p class="popup-title">Connexion impossible</p>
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
        (function () {
            var btn = document.getElementById('togglePwd'), input = document.getElementById('password');
            btn.addEventListener('click', function () {
                var show = input.type === 'password';
                input.type = show ? 'text' : 'password';
                btn.setAttribute('aria-pressed', show ? 'true' : 'false');
                btn.setAttribute('aria-label', show ? 'Masquer le mot de passe' : 'Afficher le mot de passe');
            });
        })();
    </script>
</body>
</html>
