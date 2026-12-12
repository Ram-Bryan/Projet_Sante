package service;

import org.mindrot.jbcrypt.BCrypt;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import model.Medecin;
import model.Role;
import model.Utilisateur;
import repository.MedecinRepository;
import repository.RoleRepository;
import repository.UtilisateurRepository;

@Service
public class MedecinService {

    @Autowired
    private MedecinRepository medecinRepository;

    @Autowired
    private UtilisateurRepository utilisateurRepository;

    @Autowired
    private RoleRepository roleRepository;

    @Transactional
    public void create(Medecin medecin, Utilisateur utilisateur) {
        if (medecin == null || utilisateur == null) {
            throw new IllegalArgumentException("Les informations du medecin et du compte sont obligatoires.");
        }
        medecin.setNom(clean(medecin.getNom()));
        medecin.setPrenom(clean(medecin.getPrenom()));
        utilisateur.setEmail(clean(utilisateur.getEmail()));
        if (medecin.getNom().isEmpty() || medecin.getNom().length() > 100
                || medecin.getPrenom().isEmpty() || medecin.getPrenom().length() > 100) {
            throw new IllegalArgumentException("Le nom et le prenom sont obligatoires (100 caracteres maximum).");
        }
        if (!utilisateur.getEmail().matches("^[^\\s@]+@[^\\s@]+\\.[^\\s@]+$")) {
            throw new IllegalArgumentException("Veuillez saisir une adresse e-mail valide.");
        }
        if (utilisateur.getMdp() == null || utilisateur.getMdp().length() < 8) {
            throw new IllegalArgumentException("Le mot de passe doit contenir au moins 8 caracteres.");
        }
        Role role = roleRepository.findByLibelle("medecin");
        if (role == null) {
            throw new IllegalArgumentException("Le rôle medecin est introuvable. Executez le script du sprint 4.");
        }

        utilisateur.setRoleId(role.getId());
        utilisateur.setMdp(BCrypt.hashpw(utilisateur.getMdp(), BCrypt.gensalt()));
        try {
            medecin.setUtilisateurId(utilisateurRepository.create(utilisateur));
            medecinRepository.create(medecin);
        } catch (DataIntegrityViolationException exception) {
            throw new IllegalArgumentException("Cette adresse e-mail est dejà utilisee.");
        }
    }

    private String clean(String value) {
        return value == null ? "" : value.trim();
    }
}