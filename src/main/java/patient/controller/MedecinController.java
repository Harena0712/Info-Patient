package patient.controller;

import java.util.List;

import definition.Auth;
import definition.Controller;
import definition.UrlMapping;
import service.ModelAndView;
import service.SpringContextHolder;

import patient.entity.*;
import patient.service.*;

@Controller
public class MedecinController {

    @Auth(roles = { "medecin" })
    @UrlMapping(url = "medecin/liste-patients", methode = "GET")
    public ModelAndView listePatient() {
        PatientService patientService = SpringContextHolder.getBean(PatientService.class);
        List<Patient> patients = patientService.getAll();

        ModelAndView mv = new ModelAndView("medecin/listePatients");
        mv.addObject("patients", patients);
        return mv;
    }

    @Auth(roles = { "medecin" })
    @UrlMapping(url = "medecin/formulaire-patient", methode = "GET")
    public ModelAndView formulairePatient() {
        ModelAndView mv = new ModelAndView("medecin/formulairePatient");
        return mv;
    }

    @Auth(roles = { "medecin" })
    @UrlMapping(url = "medecin/save-patient", methode = "POST")
    public ModelAndView formulairePatient(Patient patient) {
        PatientService patientService = SpringContextHolder.getBean(PatientService.class);
        
        ModelAndView mv = new ModelAndView();
        try {
            patientService.save(patient);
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
    public ModelAndView fichePatient(int utilisateurId) {
        PatientService patientService = SpringContextHolder.getBean(PatientService.class);
        Patient patient = patientService.getById(utilisateurId);

        ModelAndView mv = new ModelAndView("medecin/fichePatient");
        mv.addObject("patient", patient);
        return mv;
    }

    @Auth(roles = { "medecin" })
    @UrlMapping(url = "medecin/suppresion-patient", methode = "POST")
    public ModelAndView supprimePatient(int patientId) {
        PatientService patientService = SpringContextHolder.getBean(PatientService.class);
        patientService.delete(patientId);
        List<Patient> patients = patientService.getAll();

        ModelAndView mv = new ModelAndView("medecin/listePatients");
        mv.addObject("patients", patients);
        mv.addObject("succes", "Suppression du patient reussi!");
        return mv;
    }

    @Auth(roles = { "medecin" })
    @UrlMapping(url = "medecin/modifier-patient", methode = "POST")
    public ModelAndView modificationPatient(Patient patient) {
        PatientService patientService = SpringContextHolder.getBean(PatientService.class);
        ModelAndView mv = new ModelAndView();

        try {
            patientService.update(patient.getId(),  patient);

            mv.setViewName("medecin/fichePatient");
            mv.addObject("patient", patient);

        } catch (Exception e) {
            mv.setViewName("medecin/formulairePatient");
            mv.addObject("erreur", "Erreur lors du modification");
        }

        return mv;
    }

    

}
