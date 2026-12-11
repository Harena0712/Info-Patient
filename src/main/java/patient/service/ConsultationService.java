package patient.service;

import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import patient.entity.Consultation;
import patient.entity.Ordonnance;
import patient.entity.OrdonnanceMedicament;
import patient.repository.ConsultationRepository;

@Service
public class ConsultationService {

    private final ConsultationRepository consultationRepository;
    private final OrdonnanceService ordonnanceService;
    private final OrdonnanceMedicamentService ordonnanceMedicamentService;

    @Autowired
    public ConsultationService(ConsultationRepository consultationRepository,
            OrdonnanceService ordonnanceService, OrdonnanceMedicamentService ordonnanceMedicamentService) {
        this.consultationRepository = consultationRepository;
        this.ordonnanceService = ordonnanceService;
        this.ordonnanceMedicamentService = ordonnanceMedicamentService;
    }

    public List<Consultation> getAll() {
        return consultationRepository.findAll();
    }

    public Consultation getById(Integer id) {
        return consultationRepository.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("Consultation introuvable : " + id));
    }

    public List<Consultation> getByPatientId(Integer patientId) {
        return consultationRepository.findAllWithDetailsByPatientId(patientId);
    }

    @Transactional
    public void save(Consultation consultation) {
        valider(consultation);
        consultationRepository.save(consultation);
    }

    @Transactional
    public void saveComplete(Consultation consultation, Ordonnance ordonnance,
            List<OrdonnanceMedicament> ordonnanceMedicaments) {
        valider(consultation);
        if (ordonnance == null) {
            throw new IllegalArgumentException("L'ordonnance de la consultation est obligatoire.");
        }
        if (ordonnanceMedicaments == null || ordonnanceMedicaments.isEmpty()) {
            throw new IllegalArgumentException("Ajoutez au moins un médicament à l'ordonnance.");
        }

        consultationRepository.save(consultation);
        ordonnance.setConsultation(consultation);
        ordonnanceService.save(ordonnance);
        for (OrdonnanceMedicament ordonnanceMedicament : ordonnanceMedicaments) {
            if (ordonnanceMedicament == null) {
                throw new IllegalArgumentException("Une ligne de médicament est invalide.");
            }
            ordonnanceMedicament.setOrdonnance(ordonnance);
            ordonnanceMedicamentService.save(ordonnanceMedicament);
        }
    }

    @Transactional
    public void update(Integer id, Consultation consultationModifiee) {
        Consultation consultation = getById(id);
        valider(consultationModifiee);
        consultation.setEmplacement(consultationModifiee.getEmplacement());
        consultation.setDocteur(consultationModifiee.getDocteur());
        consultation.setPatient(consultationModifiee.getPatient());
        consultationRepository.save(consultation);
    }

    @Transactional
    public void delete(Integer id) {
        if (!consultationRepository.existsById(id)) {
            throw new IllegalArgumentException("Consultation introuvable : " + id);
        }
        consultationRepository.deleteById(id);
    }

    private void valider(Consultation consultation) {
        if (consultation.getEmplacement() == null) {
            throw new IllegalArgumentException("L'emplacement de la consultation est obligatoire.");
        }
        if (consultation.getDocteur() == null) {
            throw new IllegalArgumentException("Le docteur de la consultation est obligatoire.");
        }
        if (consultation.getPatient() == null) {
            throw new IllegalArgumentException("Le patient de la consultation est obligatoire.");
        }
        if (consultation.getDateHeure() == null) {
            throw new IllegalArgumentException("La date et l'heure de la consultation sont obligatoires.");
        }
    }
}
