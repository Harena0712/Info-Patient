package patient.repository;

import java.util.Optional;

import org.springframework.data.jpa.repository.JpaRepository;

import patient.entity.Patient;

public interface PatientRepository extends JpaRepository<Patient, Integer> {
    Optional<Patient> findByNomAndPrenom(String nom, String prenom);
}
