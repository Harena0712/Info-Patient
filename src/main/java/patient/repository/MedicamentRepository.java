package patient.repository;

import org.springframework.data.jpa.repository.JpaRepository;

import patient.entity.Medicament;

public interface MedicamentRepository extends JpaRepository<Medicament, Integer> {
}
