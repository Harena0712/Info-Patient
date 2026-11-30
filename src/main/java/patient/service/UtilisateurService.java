package patient.service;

import org.springframework.stereotype.Service;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.transaction.annotation.Transactional;

import patient.entity.Utilisateur;
import patient.repository.UtilisateurRepository;

import java.util.List;

@Service
public class UtilisateurService {
    private final UtilisateurRepository utilisateurRepository;
    private final PasswordEncoder passwordEncoder;

    @Autowired
    public UtilisateurService(UtilisateurRepository utilisateurRepository,
            PasswordEncoder passwordEncoder) {
        this.utilisateurRepository = utilisateurRepository;
        this.passwordEncoder = passwordEncoder;
    }

    public List<Utilisateur> getAll() {
        return utilisateurRepository.findAll();
    }

    public void save(Utilisateur utilisateur) {
        if (utilisateur.getUsername() == null || utilisateur.getUsername().isBlank()) {
            throw new IllegalArgumentException("Le nom de l'utilisateur ne peut pas être vide.");
        }
        if (utilisateur.getPassword() == null || utilisateur.getPassword().isBlank()) {
            throw new IllegalArgumentException("Le mot de passe de l'utilisateur ne peut pas être vide.");
        }
        // utilisateur.setPassword(passwordEncoder.encode(utilisateur.getPassword()));
        utilisateurRepository.save(utilisateur);
    }

    @Transactional
    public void update(Integer id, Utilisateur utilisateurModifie) {
        Utilisateur utilisateur = utilisateurRepository.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("Utilisateur introuvable : " + id));

        if (utilisateurModifie.getUsername() == null || utilisateurModifie.getUsername().isBlank()) {
            throw new IllegalArgumentException("Le nom de l'utilisateur ne peut pas être vide.");
        }

        utilisateur.setUsername(utilisateurModifie.getUsername());

        if (utilisateurModifie.getPassword() != null && !utilisateurModifie.getPassword().isBlank()) {
            utilisateur.setPassword(passwordEncoder.encode(utilisateur.getPassword()));
        }

        utilisateurRepository.save(utilisateur);
    }

    @Transactional
    public void delete(Integer id) {
        if (!utilisateurRepository.existsById(id)) {
            throw new IllegalArgumentException("Utilisateur introuvable : " + id);
        }
        utilisateurRepository.deleteById(id);
    }

    public Utilisateur getByUsername(String username) {
        return utilisateurRepository.findByUsername(username)
                .orElseThrow(() -> new IllegalArgumentException("Utilisateur introuvable : " + username));
    }

}