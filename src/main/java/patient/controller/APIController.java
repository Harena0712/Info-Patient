package patient.controller;

import java.util.ArrayList;
import java.util.List;

import definition.Controller;
import definition.UrlMapping;
import definition.JSON;
import service.SpringContextHolder;

import patient.entity.*;
import patient.service.*;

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
}
