package patient.service;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import patient.entity.Patient;
// import patient.entity.Utilisateur;
import patient.repository.PatientRepository;
import patient.repository.UtilisateurRepository;

import java.time.LocalDate;
import java.util.List;

@Service
public class PatientService {

    private final UtilisateurRepository utilisateurRepository;
    private final PatientRepository patientRepository;

    @Autowired
    public PatientService(UtilisateurRepository utilisateurRepository, PatientRepository patientRepository) {
        this.utilisateurRepository = utilisateurRepository;
        this.patientRepository = patientRepository;
    }

    public List<Patient> getAll() {
        return patientRepository.findAll();
    }

    public Patient getById(Integer id) {
        return patientRepository.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("Patient introuvable : " + id));
    }

    public Patient getByNomAndPrenom(String nom, String prenom) {
        return patientRepository.findByNomAndPrenom(nom, prenom)
                .orElseThrow(() -> new IllegalArgumentException("Patient introuvable : " + nom + " " + prenom));
    }

    @Transactional
    public void save(Patient patient) {
        valider(patient);
        patientRepository.save(patient);
    }

    @Transactional
    public void update(Integer id, Patient patientModifie) {
        Patient patient = getById(id);

        valider(patientModifie);

        patient.setNom(patientModifie.getNom());
        patient.setPrenom(patientModifie.getPrenom());
        patient.setSexe(patientModifie.getSexe());
        patient.setDateNaissance(patientModifie.getDateNaissance());
        patient.setLieuNaissance(patientModifie.getLieuNaissance());
        patient.setNationalite(patientModifie.getNationalite());

        patientRepository.save(patient);
    }

    // @Transactional
    // public void delete(Integer id) {
    //     if (!patientRepository.existsById(id)) {
    //         throw new IllegalArgumentException("Patient introuvable : " + id);
    //     }
    //     patientRepository.deleteById(id);
    // }

    @Transactional
    public void delete(int patientId) {
        Patient patient = patientRepository.findById(patientId)
            .orElseThrow(() -> new IllegalArgumentException("Patient introuvable : " + patientId));

        utilisateurRepository.deleteByPatient(patient);   // 1. l'utilisateur d'abord
        patientRepository.delete(patient);                // 2. puis le patient
    }

    private void valider(Patient patient) {
        if (patient.getNom() == null || patient.getNom().isBlank()) {
            throw new IllegalArgumentException("Le nom du patient ne peut pas être vide.");
        }
        if (patient.getPrenom() == null || patient.getPrenom().isBlank()) {
            throw new IllegalArgumentException("Le prénom du patient ne peut pas être vide.");
        }
        if (patient.getSexe() == null || patient.getSexe().isBlank()) {
            throw new IllegalArgumentException("Le sexe du patient ne peut pas être vide.");
        }
        if (patient.getDateNaissance() == null) {
            throw new IllegalArgumentException("La date de naissance est obligatoire.");
        }
        if (patient.getDateNaissance().isAfter(LocalDate.now())) {
            throw new IllegalArgumentException("La date de naissance ne peut pas être dans le futur.");
        }
        if (patient.getLieuNaissance() == null || patient.getLieuNaissance().isBlank()) {
            throw new IllegalArgumentException("Le lieu de naissance ne peut pas être vide.");
        }
        if (patient.getNationalite() == null || patient.getNationalite().isBlank()) {
            throw new IllegalArgumentException("La nationalité ne peut pas être vide.");
        }
    }
}