package patient.repository;

import java.util.Optional;

import org.springframework.data.jpa.repository.JpaRepository;

import patient.entity.Role;

public interface RoleRepository extends JpaRepository<Role, Integer> {
    Optional<Role> findByLibelle(String libelle);
}
