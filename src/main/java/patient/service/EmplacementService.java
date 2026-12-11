package patient.service;

import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import patient.entity.Emplacement;
import patient.repository.EmplacementRepository;

@Service
public class EmplacementService {

    private final EmplacementRepository emplacementRepository;

    @Autowired
    public EmplacementService(EmplacementRepository emplacementRepository) {
        this.emplacementRepository = emplacementRepository;
    }

    public List<Emplacement> getAll() {
        return emplacementRepository.findAll();
    }

    public Emplacement getById(Integer id) {
        return emplacementRepository.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("Emplacement introuvable : " + id));
    }

    @Transactional
    public void save(Emplacement emplacement) {
        valider(emplacement);
        emplacementRepository.save(emplacement);
    }

    @Transactional
    public void update(Integer id, Emplacement emplacementModifie) {
        Emplacement emplacement = getById(id);
        valider(emplacementModifie);
        emplacement.setLibelle(emplacementModifie.getLibelle());
        emplacementRepository.save(emplacement);
    }

    @Transactional
    public void delete(Integer id) {
        if (!emplacementRepository.existsById(id)) {
            throw new IllegalArgumentException("Emplacement introuvable : " + id);
        }
        emplacementRepository.deleteById(id);
    }

    private void valider(Emplacement emplacement) {
        if (emplacement.getLibelle() == null || emplacement.getLibelle().isBlank()) {
            throw new IllegalArgumentException("Le libellé de l'emplacement ne peut pas être vide.");
        }
    }
}
