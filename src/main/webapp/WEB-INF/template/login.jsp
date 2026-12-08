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
            --bg: #f3f6f7; --surface: #ffffff; --ink: #15292f; --muted: #5b6e75;
            --primary: #0f766e; --primary-dark: #0a5851; --primary-soft: #e3f2f0;
            --danger: #b42318; --danger-soft: #fdeceb;
            --font: "Segoe UI", system-ui, -apple-system, "Helvetica Neue", Arial, sans-serif;
        }
        *, *::before, *::after { box-sizing: border-box; }
        body { margin: 0; min-height: 100vh; font-family: var(--font); font-size: 15px; line-height: 1.5; color: var(--ink); background: var(--primary); }
        :focus-visible { outline: 3px solid #5eb8ae; outline-offset: 2px; }
        h1 { margin: 0; line-height: 1.15; }

        /* ---------- Écran de connexion en deux panneaux (plein écran) ---------- */
        .login { min-height: 100vh; display: grid; grid-template-columns: 1fr 1fr; }

        .visual { display: grid; place-items: center; padding: 48px; background: #f4faf9; }
        .visual svg { width: 100%; max-width: 560px; height: auto; }

        .panel { display: flex; align-items: center; justify-content: center; padding: 48px 40px; background: var(--primary); color: #fff; }
        .panel-in { width: 100%; max-width: 380px; }

        .brand { display: flex; align-items: center; gap: 10px; margin-bottom: 28px; font-size: 16px; font-weight: 700; color: #d6efec; }
        .brand-mark { width: 30px; height: 30px; border-radius: 8px; background: #fff; color: var(--primary); display: grid; place-items: center; font-weight: 800; }

        .panel h1 { font-size: 40px; font-weight: 800; }
        .hint { margin: 8px 0 28px; color: #d6efec; }

        .field { display: flex; flex-direction: column; gap: 6px; }
        .field + .field { margin-top: 16px; }
        label { font-size: 14px; font-weight: 600; }
        input[type="text"], input[type="password"] {
            width: 100%; padding: 10px 12px; border: 1px solid #c3d0d4; border-radius: 8px;
            background: #fff; color: var(--ink); font: inherit;
        }
        input:focus { outline: none; border-color: #fff; box-shadow: 0 0 0 3px rgba(255, 255, 255, .45); }

        .btn-login {
            width: 100%; margin-top: 24px; padding: 10px 18px;
            border: 1px solid #fff; border-radius: 8px; background: #fff; color: var(--primary-dark);
            font: inherit; font-weight: 600; cursor: pointer; transition: background .15s;
        }
        .btn-login:hover { background: var(--primary-soft); }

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

        @media (max-width: 760px) {
            .login { grid-template-columns: 1fr; }
            .visual { display: none; }
            .panel { padding: 36px 24px; }
            .panel h1 { font-size: 34px; }
        }
        @media (prefers-reduced-motion: reduce) { * { transition: none !important; } }
    </style>
</head>
<body>
    <main class="login">

        <!-- Panneau gauche : illustration -->
        <div class="visual" aria-hidden="true">
            <svg viewBox="0 0 440 340" xmlns="http://www.w3.org/2000/svg" role="presentation">
                <circle cx="220" cy="170" r="150" fill="#e3f2f0"/>
                <circle cx="352" cy="78" r="38" fill="none" stroke="#7fc4bb" stroke-width="2" stroke-dasharray="6 6"/>
                <path d="M40 120 C 40 60, 110 40, 150 40" fill="none" stroke="#7fc4bb" stroke-width="2" stroke-dasharray="6 6"/>

                <!-- fenêtre de connexion -->
                <rect x="120" y="76" width="250" height="200" rx="14" fill="#ffffff" stroke="#b8dad5" stroke-width="2"/>
                <path d="M120 90 a14 14 0 0 1 14 -14 h222 a14 14 0 0 1 14 14 v16 h-250z" fill="#cfe6e2"/>
                <circle cx="140" cy="91" r="4" fill="#0f766e"/>
                <circle cx="154" cy="91" r="4" fill="#2fb5a6"/>
                <circle cx="168" cy="91" r="4" fill="#ffffff"/>
                <rect x="146" y="128" width="198" height="22" rx="11" fill="#e3f2f0"/>
                <rect x="146" y="162" width="198" height="22" rx="11" fill="#e3f2f0"/>
                <circle cx="162" cy="173" r="3" fill="#0f766e"/><circle cx="174" cy="173" r="3" fill="#0f766e"/><circle cx="186" cy="173" r="3" fill="#0f766e"/><circle cx="198" cy="173" r="3" fill="#0f766e"/>
                <rect x="146" y="204" width="198" height="28" rx="14" fill="#0f766e"/>
                <rect x="212" y="215" width="66" height="6" rx="3" fill="#ffffff" opacity=".85"/>

                <!-- croix médicale -->
                <circle cx="372" cy="112" r="26" fill="#2fb5a6"/>
                <rect x="366" y="98" width="12" height="28" rx="3" fill="#ffffff"/>
                <rect x="358" y="106" width="28" height="12" rx="3" fill="#ffffff"/>

                <!-- cadenas -->
                <circle cx="352" cy="270" r="28" fill="#0a5851"/>
                <rect x="340" y="268" width="24" height="18" rx="4" fill="#ffffff"/>
                <path d="M345 268 v-5 a7 7 0 0 1 14 0 v5" fill="none" stroke="#ffffff" stroke-width="3" stroke-linecap="round"/>

                <!-- médecin -->
                <circle cx="70" cy="136" r="18" fill="#f0c8a8"/>
                <path d="M52 134 a18 18 0 0 1 36 -2 q-18 -10 -36 2z" fill="#0d3b3a"/>
                <rect x="44" y="158" width="52" height="100" rx="16" fill="#ffffff" stroke="#0f766e" stroke-width="3"/>
                <rect x="65" y="176" width="10" height="26" rx="2" fill="#0f766e"/>
                <rect x="57" y="184" width="26" height="10" rx="2" fill="#0f766e"/>
                <path d="M94 180 Q112 186 126 172" fill="none" stroke="#0f766e" stroke-width="10" stroke-linecap="round"/>
                <circle cx="128" cy="170" r="6" fill="#f0c8a8"/>
                <rect x="52" y="256" width="14" height="46" rx="5" fill="#0d3b3a"/>
                <rect x="74" y="256" width="14" height="46" rx="5" fill="#0d3b3a"/>

                <!-- plante -->
                <path d="M392 302 h34 l-5 -28 h-24z" fill="#0f766e"/>
                <ellipse cx="402" cy="262" rx="7" ry="16" transform="rotate(-25 402 262)" fill="#2fb5a6"/>
                <ellipse cx="418" cy="262" rx="7" ry="16" transform="rotate(25 418 262)" fill="#0f766e"/>
                <ellipse cx="410" cy="256" rx="6" ry="16" fill="#2fb5a6"/>

                <line x1="20" y1="302" x2="420" y2="302" stroke="#b8dad5" stroke-width="2" stroke-linecap="round"/>
            </svg>
        </div>

        <!-- Panneau droit : formulaire -->
        <section class="panel">
            <div class="panel-in">
                <div class="brand"><span class="brand-mark">+</span> InfoPatient</div>
                <h1>Bienvenue&nbsp;!</h1>
                <p class="hint">Connectez-vous pour acc&eacute;der &agrave; votre espace.</p>

                <form action="${pageContext.request.contextPath}/login" method="post">
                    <div class="field">
                        <label for="username">Nom d'utilisateur</label>
                        <input type="text" id="username" name="username" placeholder="Nom d'utilisateur" value="Dr.rasolofo" autocomplete="username" required>
                    </div>
                    <div class="field">
                        <label for="password">Mot de passe</label>
                        <input type="password" id="password" name="password" placeholder="Mot de passe" value="1234" autocomplete="current-password" required>
                    </div>
                    <button type="submit" class="btn-login">Se connecter</button>
                </form>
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
    </script>
</body>
</html>
