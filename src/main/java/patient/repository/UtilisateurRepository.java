package patient.repository;

import java.util.Optional;

import org.springframework.data.jpa.repository.JpaRepository;

import patient.entity.Patient;
import patient.entity.Utilisateur;

public interface UtilisateurRepository extends JpaRepository<Utilisateur, Integer> {
    Optional<Utilisateur> findByUsername(String username);
    void deleteByPatient(Patient patient);
}
