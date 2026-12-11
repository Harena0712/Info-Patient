package patient.repository;

import java.util.Optional;

import org.springframework.data.jpa.repository.JpaRepository;

import patient.entity.Ordonnance;

public interface OrdonnanceRepository extends JpaRepository<Ordonnance, Integer> {

    Optional<Ordonnance> findByConsultation_Id(Integer consultationId);
}
