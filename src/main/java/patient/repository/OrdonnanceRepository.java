package patient.repository;

import java.util.List;
import java.util.Optional;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import patient.entity.Ordonnance;

public interface OrdonnanceRepository extends JpaRepository<Ordonnance, Integer> {

    Optional<Ordonnance> findByConsultation_Id(Integer consultationId);

    @Query("SELECT o FROM Ordonnance o JOIN FETCH o.consultation c "
            + "JOIN FETCH c.patient JOIN FETCH c.docteur JOIN FETCH c.emplacement "
            + "WHERE c.patient.id = :patientId ORDER BY c.dateHeure DESC")
    List<Ordonnance> findAllWithConsultationDetailsByPatientId(@Param("patientId") Integer patientId);

    @Query("SELECT o FROM Ordonnance o JOIN FETCH o.consultation c "
            + "JOIN FETCH c.patient JOIN FETCH c.docteur JOIN FETCH c.emplacement "
            + "WHERE o.id = :ordonnanceId")
    Optional<Ordonnance> findWithConsultationDetailsById(@Param("ordonnanceId") Integer ordonnanceId);
}
