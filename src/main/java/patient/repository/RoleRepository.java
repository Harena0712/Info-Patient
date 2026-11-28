package patient.repository;

import org.springframework.data.jpa.repository.JpaRepository;

import patient.entity.Role;

public interface RoleRepository extends JpaRepository<Role, Integer> {
    
}
