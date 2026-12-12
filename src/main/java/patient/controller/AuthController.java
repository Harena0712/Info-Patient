package patient.controller;

import java.util.List;

import definition.Controller;
import definition.UrlMapping;
import service.ModelAndView;
import service.SpringContextHolder;

import patient.entity.*;
import patient.service.*;
import patient.session.Session;
// import patient.utils.QrCodeLauncher;

@Controller
public class AuthController {

    @UrlMapping(url = "", methode = "GET")
    public ModelAndView loginForm() {
        // QrCodeLauncher.lancerEnArrierePlan();
        return new ModelAndView("login");
    }

    @UrlMapping(url = "login", methode = "GET")
    public ModelAndView loginPage() {
        return new ModelAndView("login");
    }

    @UrlMapping(url = "login", methode = "POST")
    public ModelAndView login(String username, String password, Session session) {
        UtilisateurService utilisateurService = SpringContextHolder.getBean(UtilisateurService.class);
        RoleService roleService = SpringContextHolder.getBean(RoleService.class);
        PatientService patientService = SpringContextHolder.getBean(PatientService.class);

        Utilisateur u = utilisateurService.getByUsername(username);

        if (u != null) {
            Role role = roleService.getById(u.getRole().getId());
            if (password.equals(u.getPassword())) {
                session.add("utilisateur", u.getUsername());
                session.add("role", role.getLibelle());

                ModelAndView mv = new ModelAndView();
                mv.addObject("utilisateur", session.get("utilisateur"));
                mv.addObject("role", session.get("role"));

                if (session.get("role").equals("medecin")) {
                    List<Patient> patients = patientService.getAll();

                    mv.setViewName("medecin/dashboard");
                    mv.addObject("succes", "Connection reussi!");
                    mv.addObject("patients", patients);
                }

                if (session.get("role").equals("patient")) {
                    List<Patient> patients = patientService.getAll();

                    mv.setViewName("medecin/dashboard");
                    mv.addObject("succes", "Connection Patient!");
                    mv.addObject("patients", patients);
                }
                return mv;
            }
        }

        ModelAndView mv = new ModelAndView("login");
        mv.addObject("erreur", "Identifiants incorrects");
        return mv;
    }

    @UrlMapping(url = "logout", methode = "GET")
    public ModelAndView logout(Session session) {
        session.remove("utilisateur");
        session.remove("role");
        return new ModelAndView("login");
    }
}
