package patient.service;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import patient.entity.Role;
import patient.repository.RoleRepository;

import java.util.List;

@Service
public class RoleService {

    private final RoleRepository roleRepository;

    @Autowired
    public RoleService(RoleRepository roleRepository) {
        this.roleRepository = roleRepository;
    }

    public List<Role> getAll() {
        return roleRepository.findAll();
    }

    public Role getById(Integer id) {
        return roleRepository.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("Rôle introuvable : " + id));
    }

    @Transactional
    public void save(Role role) {
        if (role.getLibelle() == null || role.getLibelle().isBlank()) {
            throw new IllegalArgumentException("Le libellé du rôle ne peut pas être vide.");
        }
        roleRepository.save(role);
    }

    @Transactional
    public void update(Integer id, Role roleModifie) {
        Role role = getById(id);

        if (roleModifie.getLibelle() == null || roleModifie.getLibelle().isBlank()) {
            throw new IllegalArgumentException("Le libellé du rôle ne peut pas être vide.");
        }

        role.setLibelle(roleModifie.getLibelle());
        roleRepository.save(role);
    }

    @Transactional
    public void delete(Integer id) {
        if (!roleRepository.existsById(id)) {
            throw new IllegalArgumentException("Rôle introuvable : " + id);
        }
        roleRepository.deleteById(id);
    }

    public Role getByLibelle(String libelle) {
        return roleRepository.findByLibelle(libelle)
                .orElseThrow(() -> new IllegalArgumentException("Rôle introuvable : " + libelle));
    }
}