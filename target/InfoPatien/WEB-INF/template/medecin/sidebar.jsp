<%
    String sidebarActivePage = (String) request.getAttribute("medecinActivePage");
    String sidebarUtilisateur = (String) request.getAttribute("utilisateur");
    String sidebarRole = (String) request.getAttribute("role");
%>
<aside class="sidebar">
    <div class="brand"><span class="brand-mark">+</span> InfoPatient</div>
    <nav class="nav">
        <p class="nav-title">Patients</p>
        <a class="nav-link<%= "liste".equals(sidebarActivePage) ? " active" : "" %>" href="${pageContext.request.contextPath}/medecin/liste-patients">Liste des patients</a>
        <a class="nav-link<%= "formulaire".equals(sidebarActivePage) ? " active" : "" %>" href="${pageContext.request.contextPath}/medecin/formulaire-patient">Saisir un patient</a>
    </nav>
    <div class="side-bottom">
        <% if (sidebarUtilisateur != null && sidebarRole != null) { %>
            <div class="side-user">
                <strong><%= sidebarUtilisateur %></strong>
                <span class="badge"><%= sidebarRole %></span>
            </div>
        <% } %>
        <a class="btn-logout" href="${pageContext.request.contextPath}/logout">Se d&eacute;connecter</a>
    </div>
</aside>
