package patient.repository;

import org.springframework.data.jpa.repository.JpaRepository;

import patient.entity.OrdonnanceMedicament;

public interface OrdonnanceMedicamentRepository extends JpaRepository<OrdonnanceMedicament, Integer> {
}
