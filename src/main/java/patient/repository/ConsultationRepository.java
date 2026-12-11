package patient.repository;

import org.springframework.data.jpa.repository.JpaRepository;

import patient.entity.Consultation;

public interface ConsultationRepository extends JpaRepository<Consultation, Integer> {
}
