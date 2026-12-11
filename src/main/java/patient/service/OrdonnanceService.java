package patient.service;

import java.util.Optional;

import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import patient.entity.Ordonnance;
import patient.repository.OrdonnanceRepository;

@Service
public class OrdonnanceService {

    private final OrdonnanceRepository ordonnanceRepository;

    @Autowired
    public OrdonnanceService(OrdonnanceRepository ordonnanceRepository) {
        this.ordonnanceRepository = ordonnanceRepository;
    }

    public List<Ordonnance> getAll() {
        return ordonnanceRepository.findAll();
    }

    public List<Ordonnance> getByPatientId(Integer patientId) {
        return ordonnanceRepository.findAllWithConsultationDetailsByPatientId(patientId);
    }

    public Ordonnance getById(Integer id) {
        return ordonnanceRepository.findWithConsultationDetailsById(id)
                .orElseThrow(() -> new IllegalArgumentException("Ordonnance introuvable : " + id));
    }

    public Optional<Ordonnance> findByConsultationId(Integer consultationId) {
        return ordonnanceRepository.findByConsultation_Id(consultationId);
    }

    @Transactional
    public void save(Ordonnance ordonnance) {
        valider(ordonnance);
        ordonnanceRepository.save(ordonnance);
    }

    @Transactional
    public void update(Integer id, Ordonnance ordonnanceModifiee) {
        Ordonnance ordonnance = getById(id);
        valider(ordonnanceModifiee);
        ordonnance.setConsultation(ordonnanceModifiee.getConsultation());
        ordonnance.setTemperature(ordonnanceModifiee.getTemperature());
        ordonnance.setPoids(ordonnanceModifiee.getPoids());
        ordonnance.setPulsation(ordonnanceModifiee.getPulsation());
        ordonnance.setTensionSystolique(ordonnanceModifiee.getTensionSystolique());
        ordonnance.setTensionDiastolique(ordonnanceModifiee.getTensionDiastolique());
        ordonnanceRepository.save(ordonnance);
    }

    @Transactional
    public void delete(Integer id) {
        if (!ordonnanceRepository.existsById(id)) {
            throw new IllegalArgumentException("Ordonnance introuvable : " + id);
        }
        ordonnanceRepository.deleteById(id);
    }

    private void valider(Ordonnance ordonnance) {
        if (ordonnance.getConsultation() == null) {
            throw new IllegalArgumentException("La consultation de l'ordonnance est obligatoire.");
        }
        if (ordonnance.getTemperature() == null || ordonnance.getTemperature().signum() <= 0) {
            throw new IllegalArgumentException("La température doit être supérieure à zéro.");
        }
        if (ordonnance.getPoids() == null || ordonnance.getPoids().signum() <= 0) {
            throw new IllegalArgumentException("Le poids doit être supérieur à zéro.");
        }
        if (ordonnance.getPulsation() == null || ordonnance.getPulsation() <= 0) {
            throw new IllegalArgumentException("La pulsation doit être supérieure à zéro.");
        }
        if (ordonnance.getTensionSystolique() == null || ordonnance.getTensionSystolique() <= 0) {
            throw new IllegalArgumentException("La tension systolique doit être supérieure à zéro.");
        }
        if (ordonnance.getTensionDiastolique() == null || ordonnance.getTensionDiastolique() <= 0) {
            throw new IllegalArgumentException("La tension diastolique doit être supérieure à zéro.");
        }
    }
}
