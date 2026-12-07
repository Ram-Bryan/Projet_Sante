package service;

import org.mindrot.jbcrypt.BCrypt;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import model.Role;
import model.Utilisateur;
import repository.RoleRepository;
import repository.UtilisateurRepository;

@Service
public class AuthenticationService {

    @Autowired
    private UtilisateurRepository utilisateurRepository;

    @Autowired
    private RoleRepository roleRepository;

    public Utilisateur authenticate(Utilisateur credentials) {
        if (credentials == null || credentials.getEmail() == null
                || credentials.getMdp() == null || credentials.getEmail().isBlank()) {
            return null;
        }
        Utilisateur utilisateur = utilisateurRepository.findByEmail(credentials.getEmail().trim());
        if (utilisateur == null || !BCrypt.checkpw(credentials.getMdp(), utilisateur.getMdp())) {
            return null;
        }
        return utilisateur;
    }

    public Role findRoleById(int roleId) {
        return roleRepository.findById(roleId);
    }

    /** Raccourci : evite de dupliquer role.getLibelle().equals("admin") dans chaque controller. */
    public boolean isAdmin(Utilisateur utilisateur) {
        if (utilisateur == null) return false;
        Role role = roleRepository.findById(utilisateur.getRoleId());
        return role != null && "admin".equals(role.getLibelle());
    }
}