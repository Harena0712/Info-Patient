package patient.web;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;

@WebServlet("/patient/*")
public class PatientQrRedirectServlet extends HttpServlet {

    private static final int FICHE_PORT = 8090;

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        String info = req.getPathInfo();                  // "/16"
        if (info == null || !info.matches("/\\d{1,9}")) {
            resp.sendError(HttpServletResponse.SC_NOT_FOUND, "Patient introuvable");
            return;
        }
        String id = info.substring(1);

        String cible = req.getScheme() + "://" + req.getServerName()
                     + ":" + FICHE_PORT + "/fiche.php?id=" + id;
        resp.sendRedirect(cible);
    }
}