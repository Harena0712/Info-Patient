package patient.repository;

import org.springframework.data.jpa.repository.JpaRepository;

import patient.entity.Ordonnance;

public interface OrdonnanceRepository extends JpaRepository<Ordonnance, Integer> {
}
