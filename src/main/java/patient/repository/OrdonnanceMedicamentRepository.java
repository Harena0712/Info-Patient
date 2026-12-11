package patient.repository;

import java.util.List;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import patient.entity.OrdonnanceMedicament;

public interface OrdonnanceMedicamentRepository extends JpaRepository<OrdonnanceMedicament, Integer> {

    @Query("SELECT om FROM OrdonnanceMedicament om JOIN FETCH om.medicament "
            + "WHERE om.ordonnance.id = :ordonnanceId")
    List<OrdonnanceMedicament> findAllWithMedicamentByOrdonnanceId(@Param("ordonnanceId") Integer ordonnanceId);
}
