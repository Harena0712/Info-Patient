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
}
