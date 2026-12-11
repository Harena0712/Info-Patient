package patient.service;

import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import patient.entity.OrdonnanceMedicament;
import patient.repository.OrdonnanceMedicamentRepository;

@Service
public class OrdonnanceMedicamentService {

    private final OrdonnanceMedicamentRepository ordonnanceMedicamentRepository;

    @Autowired
    public OrdonnanceMedicamentService(OrdonnanceMedicamentRepository ordonnanceMedicamentRepository) {
        this.ordonnanceMedicamentRepository = ordonnanceMedicamentRepository;
    }

    public List<OrdonnanceMedicament> getAll() {
        return ordonnanceMedicamentRepository.findAll();
    }

    public OrdonnanceMedicament getById(Integer id) {
        return ordonnanceMedicamentRepository.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("Médicament d'ordonnance introuvable : " + id));
    }

    public List<OrdonnanceMedicament> getByOrdonnanceId(Integer ordonnanceId) {
        return ordonnanceMedicamentRepository.findAllWithMedicamentByOrdonnanceId(ordonnanceId);
    }

    @Transactional
    public void save(OrdonnanceMedicament ordonnanceMedicament) {
        valider(ordonnanceMedicament);
        ordonnanceMedicamentRepository.save(ordonnanceMedicament);
    }

    @Transactional
    public void update(Integer id, OrdonnanceMedicament ordonnanceMedicamentModifie) {
        OrdonnanceMedicament ordonnanceMedicament = getById(id);
        valider(ordonnanceMedicamentModifie);
        ordonnanceMedicament.setOrdonnance(ordonnanceMedicamentModifie.getOrdonnance());
        ordonnanceMedicament.setMedicament(ordonnanceMedicamentModifie.getMedicament());
        ordonnanceMedicament.setDoseMatin(ordonnanceMedicamentModifie.getDoseMatin());
        ordonnanceMedicament.setDoseMidi(ordonnanceMedicamentModifie.getDoseMidi());
        ordonnanceMedicament.setDoseSoir(ordonnanceMedicamentModifie.getDoseSoir());
        ordonnanceMedicament.setDureeJours(ordonnanceMedicamentModifie.getDureeJours());
        ordonnanceMedicamentRepository.save(ordonnanceMedicament);
    }

    @Transactional
    public void delete(Integer id) {
        if (!ordonnanceMedicamentRepository.existsById(id)) {
            throw new IllegalArgumentException("Médicament d'ordonnance introuvable : " + id);
        }
        ordonnanceMedicamentRepository.deleteById(id);
    }

    private void valider(OrdonnanceMedicament ordonnanceMedicament) {
        if (ordonnanceMedicament.getOrdonnance() == null) {
            throw new IllegalArgumentException("L'ordonnance est obligatoire.");
        }
        if (ordonnanceMedicament.getMedicament() == null) {
            throw new IllegalArgumentException("Le médicament est obligatoire.");
        }
        Integer doseMatin = ordonnanceMedicament.getDoseMatin();
        Integer doseMidi = ordonnanceMedicament.getDoseMidi();
        Integer doseSoir = ordonnanceMedicament.getDoseSoir();
        if (doseMatin == null || doseMatin < 0
                || doseMidi == null || doseMidi < 0
                || doseSoir == null || doseSoir < 0) {
            throw new IllegalArgumentException("Les doses ne peuvent pas être négatives ou nulles.");
        }
        if (doseMatin == 0 && doseMidi == 0 && doseSoir == 0) {
            throw new IllegalArgumentException("Au moins une dose doit être supérieure à zéro.");
        }
        if (ordonnanceMedicament.getDureeJours() == null || ordonnanceMedicament.getDureeJours() <= 0) {
            throw new IllegalArgumentException("La durée doit être supérieure à zéro.");
        }
    }
}
