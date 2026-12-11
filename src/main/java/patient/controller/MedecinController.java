package patient.controller;

import java.util.List;
import java.util.ArrayList;
import java.math.BigDecimal;
import java.time.LocalDateTime;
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
    public ModelAndView fichePatient(int utilisateurId, Integer consultationId, Session session) {
        PatientService patientService = SpringContextHolder.getBean(PatientService.class);
        ConsultationService consultationService = SpringContextHolder.getBean(ConsultationService.class);
        OrdonnanceService ordonnanceService = SpringContextHolder.getBean(OrdonnanceService.class);
        OrdonnanceMedicamentService ordonnanceMedicamentService =
                SpringContextHolder.getBean(OrdonnanceMedicamentService.class);
        Patient patient = patientService.getById(utilisateurId);
        List<Consultation> consultations = consultationService.getByPatientId(utilisateurId);

        ModelAndView mv = new ModelAndView("medecin/fichePatient");
        mv.addObject("patient", patient);
        mv.addObject("consultations", consultations);
        mv.addObject("utilisateur", session.get("utilisateur"));
        mv.addObject("role", session.get("role"));

        if (consultationId != null) {
            Consultation consultation = consultations.stream()
                    .filter(item -> consultationId.equals(item.getId()))
                    .findFirst()
                    .orElseThrow(() -> new IllegalArgumentException(
                            "La consultation demandée n'appartient pas à ce patient."));
            mv.addObject("consultationSelectionnee", consultation);

            ordonnanceService.findByConsultationId(consultationId).ifPresentOrElse(ordonnance -> {
                mv.addObject("ordonnance", ordonnance);
                mv.addObject("ordonnanceMedicaments",
                        ordonnanceMedicamentService.getByOrdonnanceId(ordonnance.getId()));
            }, () -> {
                mv.addObject("ordonnance", null);
                mv.addObject("ordonnanceMedicaments", List.of());
            });
        }
        return mv;
    }

    @Auth(roles = { "medecin" })
    @UrlMapping(url = "medecin/formulaire-consultation", methode = "GET")
    public ModelAndView formulaireConsultation(int patientId, Session session) {
        PatientService patientService = SpringContextHolder.getBean(PatientService.class);
        EmplacementService emplacementService = SpringContextHolder.getBean(EmplacementService.class);
        MedicamentService medicamentService = SpringContextHolder.getBean(MedicamentService.class);

        ModelAndView mv = new ModelAndView("medecin/formulaireConsultation");
        mv.addObject("patient", patientService.getById(patientId));
        mv.addObject("emplacements", emplacementService.getAll());
        mv.addObject("medicaments", medicamentService.getAll());
        mv.addObject("dateHeureInitiale", LocalDateTime.now().withSecond(0).withNano(0));
        mv.addObject("utilisateur", session.get("utilisateur"));
        mv.addObject("role", session.get("role"));
        mv.addObject("medecinActivePage", "fiche");
        return mv;
    }

    @Auth(roles = { "medecin" })
    @UrlMapping(url = "medecin/save-consultation", methode = "POST")
    public ModelAndView saveConsultation(int patientId, int emplacementId, LocalDateTime dateHeure,
            String temperature, String poids, int pulsation, int tensionSystolique, int tensionDiastolique,
            String lignesMedicaments, Session session) {
        PatientService patientService = SpringContextHolder.getBean(PatientService.class);
        EmplacementService emplacementService = SpringContextHolder.getBean(EmplacementService.class);
        UtilisateurService utilisateurService = SpringContextHolder.getBean(UtilisateurService.class);
        ConsultationService consultationService = SpringContextHolder.getBean(ConsultationService.class);
        MedicamentService medicamentService = SpringContextHolder.getBean(MedicamentService.class);

        try {
            Patient patient = patientService.getById(patientId);
            Emplacement emplacement = emplacementService.getById(emplacementId);
            Utilisateur docteur = utilisateurService.getByUsername((String) session.get("utilisateur"));
            Consultation consultation = new Consultation(emplacement, docteur, patient);
            consultation.setDateHeure(dateHeure);

            Ordonnance ordonnance = new Ordonnance(consultation,
                    decimal(temperature, "La température"), decimal(poids, "Le poids"), pulsation,
                    tensionSystolique, tensionDiastolique);
            List<OrdonnanceMedicament> ordonnanceMedicaments =
                    lireOrdonnanceMedicaments(lignesMedicaments, medicamentService);

            consultationService.saveComplete(consultation, ordonnance, ordonnanceMedicaments);

            ModelAndView mv = fichePatient(patientId, null, session);
            mv.addObject("succes", "Consultation et ordonnance enregistrées.");
            return mv;
        } catch (NumberFormatException e) {
            ModelAndView mv = formulaireConsultation(patientId, session);
            mv.addObject("erreur", "Les valeurs numériques du formulaire sont invalides.");
            return mv;
        } catch (IllegalArgumentException e) {
            ModelAndView mv = formulaireConsultation(patientId, session);
            mv.addObject("erreur", e.getMessage());
            return mv;
        }
    }

    private BigDecimal decimal(String valeur, String champ) {
        if (valeur == null || valeur.isBlank()) {
            throw new IllegalArgumentException(champ + " est obligatoire.");
        }
        try {
            return new BigDecimal(valeur);
        } catch (NumberFormatException e) {
            throw new IllegalArgumentException(champ + " doit être une valeur numérique valide.", e);
        }
    }

    private List<OrdonnanceMedicament> lireOrdonnanceMedicaments(String lignes,
            MedicamentService medicamentService) {
        if (lignes == null || lignes.isBlank()) {
            throw new IllegalArgumentException("Ajoutez au moins un médicament à l'ordonnance.");
        }

        List<OrdonnanceMedicament> resultat = new ArrayList<>();
        try {
            for (String ligne : lignes.split(";")) {
                String[] valeurs = ligne.split(":", -1);
                if (valeurs.length != 5) {
                    throw new IllegalArgumentException("Une ligne de médicament est invalide.");
                }
                Integer medicamentId = Integer.valueOf(valeurs[0]);
                Integer doseMatin = Integer.valueOf(valeurs[1]);
                Integer doseMidi = Integer.valueOf(valeurs[2]);
                Integer doseSoir = Integer.valueOf(valeurs[3]);
                Integer dureeJours = Integer.valueOf(valeurs[4]);
                resultat.add(new OrdonnanceMedicament(null, medicamentService.getById(medicamentId),
                        doseMatin, doseMidi, doseSoir, dureeJours));
            }
        } catch (NumberFormatException e) {
            throw new IllegalArgumentException("Les valeurs des médicaments prescrits sont invalides.", e);
        }
        return resultat;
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

            return fichePatient(patient.getId(), null, session);

        } catch (Exception e) {
            mv.setViewName("medecin/formulairePatient");
            mv.addObject("erreur", "Erreur lors du modification");
            mv.addObject("utilisateur", session.get("utilisateur"));
            mv.addObject("role", session.get("role"));

        }
        return mv;

    }

}
