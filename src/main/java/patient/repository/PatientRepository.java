package patient.repository;

import org.springframework.data.jpa.repository.JpaRepository;

import patient.entity.Patient;

public interface PatientRepository extends JpaRepository<Patient, Integer> {
    
}
