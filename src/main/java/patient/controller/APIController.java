package patient.controller;

import java.util.ArrayList;
import java.util.List;

import definition.Controller;
import definition.UrlMapping;
import definition.JSON;
import service.SpringContextHolder;

import patient.entity.*;
import patient.service.*;
import patient.dto.*;

@Controller
public class APIController {
    
    @JSON
    @UrlMapping(url = "api/QRcode-patient", methode = "GET")
    public List<Integer> getAllPatient() {
        PatientService patientService = SpringContextHolder.getBean(PatientService.class);
        List<Patient> patients = patientService.getAll();

        List<Integer> patientIds = new ArrayList<>();
        for(Patient p : patients) {
            patientIds.add(p.getId());
        }

        return patientIds;
    }
       
    @JSON
    @UrlMapping(url = "api/fiche-patient", methode = "GET")
    public PatientFicheDTO getPatientById(int id) {
        PatientService patientService = SpringContextHolder.getBean(PatientService.class);
        Patient patient = patientService.getById(id);

        PatientFicheDTO pf = new PatientFicheDTO();
        pf.setId(patient.getId());
        pf.setNom(patient.getNom());
        pf.setPrenom(patient.getPrenom());
        pf.setSexe(patient.getSexe());
        pf.setDateNaissance(patient.getDateNaissance().toString());
        pf.setLieuNaissance(patient.getLieuNaissance());
        pf.setNationalite(patient.getNationalite());

        return pf;
    }

    @JSON
    @UrlMapping(url = "api/ordonnances-patient", methode = "GET")
    public List<OrdonnanceDTO> getOrdonnancesByPatientId(int patientId) {
        OrdonnanceService ordonnanceService = SpringContextHolder.getBean(OrdonnanceService.class);
        OrdonnanceMedicamentService ordonnanceMedicamentService =
                SpringContextHolder.getBean(OrdonnanceMedicamentService.class);

        List<OrdonnanceDTO> resultats = new ArrayList<>();
        for (Ordonnance ordonnance : ordonnanceService.getByPatientId(patientId)) {
            resultats.add(creerOrdonnanceDTO(ordonnance, ordonnanceMedicamentService));
        }
        return resultats;
    }

    @JSON
    @UrlMapping(url = "api/ordonnance-detail", methode = "GET")
    public OrdonnanceDTO getOrdonnanceDetail(int id) {
        OrdonnanceService ordonnanceService = SpringContextHolder.getBean(OrdonnanceService.class);
        OrdonnanceMedicamentService ordonnanceMedicamentService =
                SpringContextHolder.getBean(OrdonnanceMedicamentService.class);
        return creerOrdonnanceDTO(ordonnanceService.getById(id), ordonnanceMedicamentService);
    }

    private OrdonnanceDTO creerOrdonnanceDTO(Ordonnance ordonnance,
            OrdonnanceMedicamentService ordonnanceMedicamentService) {
        Consultation consultation = ordonnance.getConsultation();
        Patient patient = consultation.getPatient();
        Utilisateur docteur = consultation.getDocteur();
        Emplacement emplacement = consultation.getEmplacement();

        OrdonnanceDTO dto = new OrdonnanceDTO();
        dto.setId(ordonnance.getId());
        dto.setIdConsultation(consultation.getId());
        dto.setDateHeure(consultation.getDateHeure() == null ? null : consultation.getDateHeure().toString());
        dto.setIdPatient(patient.getId());
        dto.setNomPatient(patient.getNom());
        dto.setPrenomPatient(patient.getPrenom());
        dto.setIdDocteur(docteur.getId());
        dto.setNomDocteur(docteur.getUsername());
        dto.setIdEmplacement(emplacement.getId());
        dto.setEmplacement(emplacement.getLibelle());
        dto.setTemperature(ordonnance.getTemperature());
        dto.setPoids(ordonnance.getPoids());
        dto.setPulsation(ordonnance.getPulsation());
        dto.setTensionSystolique(ordonnance.getTensionSystolique());
        dto.setTensionDiastolique(ordonnance.getTensionDiastolique());

        List<OrdonnanceMedicamentDTO> medicaments = new ArrayList<>();
        for (OrdonnanceMedicament item : ordonnanceMedicamentService.getByOrdonnanceId(ordonnance.getId())) {
            OrdonnanceMedicamentDTO medicamentDTO = new OrdonnanceMedicamentDTO();
            medicamentDTO.setId(item.getId());
            medicamentDTO.setIdMedicament(item.getMedicament().getId());
            medicamentDTO.setLibelleMedicament(item.getMedicament().getLibelle());
            medicamentDTO.setDoseMatin(item.getDoseMatin());
            medicamentDTO.setDoseMidi(item.getDoseMidi());
            medicamentDTO.setDoseSoir(item.getDoseSoir());
            medicamentDTO.setDureeJours(item.getDureeJours());
            medicaments.add(medicamentDTO);
        }
        dto.setMedicaments(medicaments);
        return dto;
    }
}
