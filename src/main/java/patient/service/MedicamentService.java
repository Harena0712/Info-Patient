package patient.service;

import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import patient.entity.Medicament;
import patient.repository.MedicamentRepository;

@Service
public class MedicamentService {

    private final MedicamentRepository medicamentRepository;

    @Autowired
    public MedicamentService(MedicamentRepository medicamentRepository) {
        this.medicamentRepository = medicamentRepository;
    }

    public List<Medicament> getAll() {
        return medicamentRepository.findAll();
    }

    public Medicament getById(Integer id) {
        return medicamentRepository.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("Médicament introuvable : " + id));
    }

    @Transactional
    public void save(Medicament medicament) {
        valider(medicament);
        medicamentRepository.save(medicament);
    }

    @Transactional
    public void update(Integer id, Medicament medicamentModifie) {
        Medicament medicament = getById(id);
        valider(medicamentModifie);
        medicament.setLibelle(medicamentModifie.getLibelle());
        medicamentRepository.save(medicament);
    }

    @Transactional
    public void delete(Integer id) {
        if (!medicamentRepository.existsById(id)) {
            throw new IllegalArgumentException("Médicament introuvable : " + id);
        }
        medicamentRepository.deleteById(id);
    }

    private void valider(Medicament medicament) {
        if (medicament.getLibelle() == null || medicament.getLibelle().isBlank()) {
            throw new IllegalArgumentException("Le libellé du médicament ne peut pas être vide.");
        }
    }
}
