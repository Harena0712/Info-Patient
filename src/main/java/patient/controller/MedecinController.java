package patient.controller;

import java.util.List;
import java.nio.file.Path;
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.DirectoryNotEmptyException;

import definition.Auth;
import service.ModelAndView;
import definition.Controller;
import definition.UrlMapping;
import service.SpringContextHolder;

import patient.entity.*;
import patient.service.*;
import patient.session.Session;
// import patient.utils.QrCodeLauncher;
import patient.utils.QrProducer;



@Controller
public class MedecinController {

    private static final Path CDN_PATIENT_DIR = Path.of("/usr/local/cdn/patient");

    @Auth(roles = { "medecin" })
    @UrlMapping(url = "medecin/liste-patients", methode = "GET")
    public ModelAndView listePatient(Session session) {
        PatientService patientService = SpringContextHolder.getBean(PatientService.class);
        List<Patient> patients = patientService.getAll();

        ModelAndView mv = new ModelAndView("medecin/listePatients");
        mv.addObject("patients", patients);
        mv.addObject("utilisateur", session.get("utilisateur"));
        mv.addObject("role", session.get("role"));

        return mv;
    }

    @Auth(roles = { "medecin" })
    @UrlMapping(url = "medecin/formulaire-patient", methode = "GET")
    public ModelAndView formulairePatient(Session session) {
        ModelAndView mv = new ModelAndView("medecin/formulairePatient");
        mv.addObject("utilisateur", session.get("utilisateur"));
        mv.addObject("role", session.get("role"));

        return mv;
    }

    @Auth(roles = { "medecin" })
    @UrlMapping(url = "medecin/save-patient", methode = "POST")
    public ModelAndView savePatient(Patient patient, Session session) {
        PatientService patientService = SpringContextHolder.getBean(PatientService.class);
        UtilisateurService utilisateurService = SpringContextHolder.getBean(UtilisateurService.class);
        RoleService roleService = SpringContextHolder.getBean(RoleService.class);
        
        ModelAndView mv = new ModelAndView();
        mv.addObject("utilisateur", session.get("utilisateur"));
        mv.addObject("role", session.get("role"));

        try {
            patientService.save(patient);
            // QrCodeLauncher.lancerEnArrierePlan();
            QrProducer.demanderQrCode(patient.getId());

            Utilisateur u = new Utilisateur(patient.getPrenom(), "1234",  roleService.getByLibelle("patient"), patientService.getByNomAndPrenom(patient.getNom(), patient.getPrenom()));
            utilisateurService.save(u);

            List<Patient> patients = patientService.getAll();

            mv.setViewName("medecin/listePatients");
            mv.addObject("succes", "Patient enregister!");
            mv.addObject("patients", patients);

        } catch (Exception e) {
            mv.setViewName("medecin/formulairePatient");
            mv.addObject("erreur", "Erreur lors de l'enregistrement");
            
        }

        return mv;
    }

    @Auth(roles = { "medecin" })
    @UrlMapping(url = "medecin/fiche-patient", methode = "GET")
    public ModelAndView fichePatient(int utilisateurId, Session session) {
        PatientService patientService = SpringContextHolder.getBean(PatientService.class);
        Patient patient = patientService.getById(utilisateurId);

        ModelAndView mv = new ModelAndView("medecin/fichePatient");
        mv.addObject("patient", patient);
        mv.addObject("utilisateur", session.get("utilisateur"));
        mv.addObject("role", session.get("role"));
        return mv;
    }

    @Auth(roles = { "medecin" })
    @UrlMapping(url = "medecin/suppresion-patient", methode = "POST")
    public ModelAndView supprimePatient(int patientId, Session session) {
        PatientService patientService = SpringContextHolder.getBean(PatientService.class);                                                                                                                            

        patientService.delete(patientId);
        supprimerQrCode(patientId);

        List<Patient> patients = patientService.getAll();

        ModelAndView mv = new ModelAndView("medecin/listePatients");
        mv.addObject("patients", patients);
        mv.addObject("succes", "Suppression du patient reussi!");
        mv.addObject("utilisateur", session.get("utilisateur"));
        mv.addObject("role", session.get("role"));
        return mv;
    }

    private void supprimerQrCode(int patientId) {
        Path dossierPatient = CDN_PATIENT_DIR.resolve(String.valueOf(patientId));
        Path dossierQr = dossierPatient.resolve("qrcode");
        Path fichierQr = dossierQr.resolve(patientId + "-qrcode.jpeg");

        try {
            Files.deleteIfExists(fichierQr);
            Files.deleteIfExists(dossierQr);       // seulement s'il est vide
            Files.deleteIfExists(dossierPatient);  // seulement s'il est vide
        } catch (DirectoryNotEmptyException e) {
            // D'autres fichiers sont présents dans le dossier : on les laisse
        } catch (IOException e) {
            // La suppression du patient a réussi, on ne bloque pas l'utilisateur
            System.err.println("QR code non supprimé pour le patient " + patientId + " : " + e.getMessage());
        }
    }

    @Auth(roles = { "medecin" })
    @UrlMapping(url = "medecin/modifier-patient", methode = "POST")
    public ModelAndView modificationPatient(Patient patient, Session session) {
        PatientService patientService = SpringContextHolder.getBean(PatientService.class);
        ModelAndView mv = new ModelAndView();

        try {
            patientService.update(patient.getId(),  patient);

            mv.setViewName("medecin/fichePatient");
            mv.addObject("patient", patient);

        } catch (Exception e) {
            mv.setViewName("medecin/formulairePatient");
            mv.addObject("erreur", "Erreur lors du modification");
            mv.addObject("utilisateur", session.get("utilisateur"));
            mv.addObject("role", session.get("role"));

        }
        return mv;

    }

}
