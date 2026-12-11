package patient.repository;

import java.util.List;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import patient.entity.Consultation;

public interface ConsultationRepository extends JpaRepository<Consultation, Integer> {

    @Query("SELECT c FROM Consultation c JOIN FETCH c.emplacement "
            + "JOIN FETCH c.docteur JOIN FETCH c.patient "
            + "WHERE c.patient.id = :patientId ORDER BY c.dateHeure DESC")
    List<Consultation> findAllWithDetailsByPatientId(@Param("patientId") Integer patientId);
}
