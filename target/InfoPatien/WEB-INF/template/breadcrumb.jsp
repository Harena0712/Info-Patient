<%@ page contentType="text/html; charset=UTF-8" %>
<%--
    Fil d'Ariane réutilisable (inclus dans toutes les pages sauf login).

    Usage dans une page, AVANT l'include :
        request.setAttribute("breadcrumbPage", "patient-detail");
        request.setAttribute("breadcrumbPatientId", patient.getId());   // optionnel (consultation-create)
    Puis :
        <%@ include file="/WEB-INF/template/breadcrumb.jsp" %>
    Feuille de style incluse côté serveur depuis /WEB-INF/template/css/breadcrumb.css.

    Pour ajouter une page : ajouter un "case" dans le bloc ci-dessous (libellé, url ; url = null => page courante).
--%>
<%
    String bcPage = (String) request.getAttribute("breadcrumbPage");
    Object bcPatientId = request.getAttribute("breadcrumbPatientId");
    String bcCtx = request.getContextPath();

    String bcListeUrl = bcCtx + "/medecin/liste-patients";
    String bcFicheUrl = null;
    if (bcPatientId != null) {
        bcFicheUrl = bcCtx + "/medecin/fiche-patient?utilisateurId="
                + java.net.URLEncoder.encode(String.valueOf(bcPatientId), "UTF-8");
    }

    // Chaque élément : { libellé, url }. Le dernier élément est la page courante (url ignorée).
    String[][] bcItems = new String[0][];
    if ("medecin-dashboard".equals(bcPage) || "patient-dashboard".equals(bcPage)) {
        bcItems = new String[][] { { "Tableau de bord", null } };
    } else if ("patient-list".equals(bcPage)) {
        bcItems = new String[][] { { "Liste des patients", null } };
    } else if ("patient-create".equals(bcPage)) {
        bcItems = new String[][] { { "Liste des patients", bcListeUrl }, { "Saisir un patient", null } };
    } else if ("patient-detail".equals(bcPage)) {
        bcItems = new String[][] { { "Liste des patients", bcListeUrl }, { "Fiche patient", null } };
    } else if ("consultation-create".equals(bcPage)) {
        bcItems = new String[][] { { "Liste des patients", bcListeUrl }, { "Fiche patient", bcFicheUrl }, { "Nouvelle consultation", null } };
    }
%>
<% if (bcItems.length > 0) { %>
<header class="breadcrumb-bar">
    <nav class="breadcrumb" aria-label="Fil d&rsquo;Ariane">
        <ol class="breadcrumb-list">
            <% for (int i = 0; i < bcItems.length; i++) {
                   boolean last = (i == bcItems.length - 1);
                   String label = bcItems[i][0];
                   String url = bcItems[i][1];
                   int num = i + 1;
            %>
                <% if (last) { %>
                    <li class="breadcrumb-item is-current" aria-current="page">
                        <span class="breadcrumb-num" aria-hidden="true"><%= num %></span>
                        <span class="breadcrumb-label"><%= label %></span>
                    </li>
                <% } else if (url != null) { %>
                    <li class="breadcrumb-item">
                        <a href="<%= url %>">
                            <span class="breadcrumb-num" aria-hidden="true"><%= num %></span>
                            <span class="breadcrumb-label"><%= label %></span>
                        </a>
                    </li>
                <% } else { %>
                    <li class="breadcrumb-item">
                        <span class="breadcrumb-num" aria-hidden="true"><%= num %></span>
                        <span class="breadcrumb-label"><%= label %></span>
                    </li>
                <% } %>
            <% } %>
        </ol>
    </nav>
</header>
<% } %>
