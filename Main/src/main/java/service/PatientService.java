package service;

import java.time.LocalDate;
import java.util.List;

import org.mindrot.jbcrypt.BCrypt;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import model.Patient;
import model.Role;
import model.Sexe;
import model.Utilisateur;
import repository.PatientRepository;
import repository.RoleRepository;
import repository.SexeRepository;
import repository.UtilisateurRepository;

@Service
public class PatientService {

    @Autowired
    private PatientRepository patientRepository;

    @Autowired
    private UtilisateurRepository utilisateurRepository;

    @Autowired
    private RoleRepository roleRepository;

    @Autowired
    private SexeRepository sexeRepository;

    public List<Patient> findAll() { return patientRepository.findAll(); }
    public Patient findById(long id) { return patientRepository.findById(id); }
    public Patient findByUtilisateurId(long id) { return patientRepository.findByUtilisateurId(id); }
    public List<Utilisateur> findAllUtilisateurs() { return utilisateurRepository.findAll(); }
    public Utilisateur findUtilisateurById(long id) { return utilisateurRepository.findById(id); }
    public List<Sexe> findAllSexes() { return sexeRepository.findAll(); }
    public Sexe findSexeById(int id) { return sexeRepository.findById(id); }

    @Transactional
    public void create(Patient patient, Utilisateur utilisateur) {
        validatePatient(patient);
        validateUtilisateur(utilisateur, true);
        Role role = roleRepository.findByLibelle("patient");
        if (role == null) {
            throw new IllegalArgumentException("Le rôle patient est introuvable.");
        }
        utilisateur.setEmail(utilisateur.getEmail().trim());
        utilisateur.setMdp(BCrypt.hashpw(utilisateur.getMdp(), BCrypt.gensalt()));
        utilisateur.setRoleId(role.getId());
        patient.setUtilisateurId(utilisateurRepository.create(utilisateur));
        patient.setId(patientRepository.create(patient));
    }

    @Transactional
    public void update(Patient patient, Utilisateur utilisateur) {
        validatePatient(patient);
        validateUtilisateur(utilisateur, false);
        Patient existingPatient = patientRepository.findById(patient.getId());
        if (existingPatient == null) {
            throw new IllegalArgumentException("Patient introuvable.");
        }
        Utilisateur existingUtilisateur = utilisateurRepository.findById(existingPatient.getUtilisateurId());
        if (existingUtilisateur == null) {
            throw new IllegalArgumentException("Compte utilisateur introuvable.");
        }

        patient.setUtilisateurId(existingPatient.getUtilisateurId());
        utilisateur.setId(existingUtilisateur.getId());
        utilisateur.setEmail(utilisateur.getEmail().trim());
        if (utilisateur.getMdp() == null || utilisateur.getMdp().isBlank()) {
            utilisateur.setMdp(existingUtilisateur.getMdp());
        } else {
            utilisateur.setMdp(BCrypt.hashpw(utilisateur.getMdp(), BCrypt.gensalt()));
        }
        utilisateur.setRoleId(existingUtilisateur.getRoleId());
        utilisateurRepository.update(utilisateur);
        patientRepository.update(patient);
    }

    @Transactional
    public void delete(long id) {
        Patient patient = patientRepository.findById(id);
        if (patient == null) {
            throw new IllegalArgumentException("Patient introuvable.");
        }
        patientRepository.delete(id);
        utilisateurRepository.delete(patient.getUtilisateurId());
    }

    private void validatePatient(Patient patient) {
        if (patient == null) {
            throw new IllegalArgumentException("Les informations du patient sont obligatoires.");
        }
        patient.setNom(clean(patient.getNom()));
        patient.setPrenom(clean(patient.getPrenom()));
        patient.setTelephone(clean(patient.getTelephone()));
        patient.setAdresse(clean(patient.getAdresse()));
        if (patient.getNom().isEmpty() || patient.getNom().length() > 100
                || patient.getPrenom().isEmpty() || patient.getPrenom().length() > 100) {
            throw new IllegalArgumentException("Le nom et le prenom sont obligatoires (100 caracteres maximum).");
        }
        if (patient.getDateNaissance() == null || patient.getDateNaissance().isAfter(LocalDate.now())) {
            throw new IllegalArgumentException("La date de naissance est invalide.");
        }
        if (patient.getSexeId() <= 0) {
            throw new IllegalArgumentException("Veuillez selectionner un sexe.");
        }
        if (patient.getTelephone().length() > 20) {
            throw new IllegalArgumentException("Le numero de telephone ne peut pas depasser 20 caracteres.");
        }
    }

    private void validateUtilisateur(Utilisateur utilisateur, boolean creating) {
        if (utilisateur == null) {
            throw new IllegalArgumentException("Les informations du compte sont obligatoires.");
        }
        utilisateur.setEmail(clean(utilisateur.getEmail()));
        if (!utilisateur.getEmail().matches("^[^\\s@]+@[^\\s@]+\\.[^\\s@]+$")) {
            throw new IllegalArgumentException("Veuillez saisir une adresse e-mail valide.");
        }
        if (creating && utilisateur.getMdp() == null) {
            throw new IllegalArgumentException("Le mot de passe est obligatoire.");
        }
    }

    private String clean(String value) { return value == null ? "" : value.trim(); }
}