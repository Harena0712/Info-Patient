package patient.service;

import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import patient.entity.Consultation;
import patient.repository.ConsultationRepository;

@Service
public class ConsultationService {

    private final ConsultationRepository consultationRepository;

    @Autowired
    public ConsultationService(ConsultationRepository consultationRepository) {
        this.consultationRepository = consultationRepository;
    }

    public List<Consultation> getAll() {
        return consultationRepository.findAll();
    }

    public Consultation getById(Integer id) {
        return consultationRepository.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("Consultation introuvable : " + id));
    }

    @Transactional
    public void save(Consultation consultation) {
        valider(consultation);
        consultationRepository.save(consultation);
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
    }
}
