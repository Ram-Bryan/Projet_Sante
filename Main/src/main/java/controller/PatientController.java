package controller;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.dao.DataIntegrityViolationException;

import mg.itu.annotation.Auth;
import mg.itu.annotation.Controller;
import mg.itu.annotation.UrlMapping;
import mg.itu.annotation.WebAPI;
import mg.itu.model.ModelView;
import mg.itu.model.MySession;
import model.Patient;
import model.Utilisateur;
import service.ConsultationService;
import service.PatientEventPublisher;
import service.PatientService;
import service.QrCodeService;
import java.util.List;

@Controller
public class PatientController {

    @Autowired
    private PatientService patientService;

    @Autowired
    private PatientEventPublisher patientEventPublisher;

    @Autowired
    private QrCodeService qrCodeService;

    @Autowired
    private ConsultationService consultationService;

    @WebAPI
    @UrlMapping(url = "/api/patients", method = "GET")
    public List<Patient> findAll() {
        return patientService.findAll();
    }

    @WebAPI
    @UrlMapping(url = "/api/patient", method = "GET")
    public Patient findByIdJson(long id) {
        return patientService.findById(id);
    }

    @Auth(roles = { "admin", "patient", "medecin" })
    @UrlMapping(url = "/patients", method = "GET")
    public ModelView patients(String id, MySession session) {
        String role = session.getSession("auth-role", String.class);
        Long userId = session.getSession("auth-user", Long.class);

        if (id != null && !id.isBlank()) {
            long patientId;
            try {
                patientId = Long.parseLong(id);
            } catch (NumberFormatException exception) {
                ModelView modelView = new ModelView("patient");
                modelView.addAttribute("error", "Identifiant patient invalide.");
                modelView.addAttribute("role", role);
                return modelView;
            }

            Patient patient = patientService.findById(patientId);
            if (patient == null) {
                ModelView modelView = new ModelView("patient");
                modelView.addAttribute("error", "Patient introuvable.");
                modelView.addAttribute("role", role);
                return modelView;
            }
            if ("patient".equals(role) && (userId == null || patient.getUtilisateurId() != userId)) {
                ModelView modelView = new ModelView("patient");
                modelView.addAttribute("error", "Vous ne pouvez consulter que votre propre dossier.");
                modelView.addAttribute("role", role);
                return modelView;
            }

            ModelView modelView = new ModelView("patient");
            modelView.addAttribute("patient", patient);
            modelView.addAttribute("utilisateur", patientService.findUtilisateurById(patient.getUtilisateurId()));
            modelView.addAttribute("sexe", patientService.findSexeById(patient.getSexeId()));
            modelView.addAttribute("qrcode", qrCodeService.findDataUri(patient.getId()));
            modelView.addAttribute("consultations", consultationService.findByPatientId(patient.getId()));
            modelView.addAttribute("role", role);
            return modelView;
        }

        if ("patient".equals(role)) {
            Patient patient = userId == null ? null : patientService.findByUtilisateurId(userId);
            ModelView modelView = new ModelView("patient");
            modelView.addAttribute("patient", patient);
            modelView.addAttribute("utilisateur", userId == null ? null : patientService.findUtilisateurById(userId));
            modelView.addAttribute("sexe", patient == null ? null : patientService.findSexeById(patient.getSexeId()));
            modelView.addAttribute("qrcode", patient == null ? null : qrCodeService.findDataUri(patient.getId()));
            modelView.addAttribute("consultations", patient == null ? List.of()
                    : consultationService.findByPatientId(patient.getId()));
            modelView.addAttribute("role", role);
            return modelView;
        }

        ModelView modelView = new ModelView("patients");
        modelView.addAttribute("patients", patientService.findAll());
        modelView.addAttribute("utilisateurs", patientService.findAllUtilisateurs());
        modelView.addAttribute("sexes", patientService.findAllSexes());
        modelView.addAttribute("role", role);
        return modelView;
    }

    @Auth(roles = { "admin" })
    @UrlMapping(url = "/patients/new", method = "GET")
    public ModelView createForm() {
        ModelView modelView = new ModelView("patient-form");
        modelView.addAttribute("patient", new Patient());
        modelView.addAttribute("utilisateur", new Utilisateur());
        modelView.addAttribute("sexes", patientService.findAllSexes());
        return modelView;
    }

    @Auth(roles = { "admin" })
    @UrlMapping(url = "/patients/create", method = "POST")
    public ModelView create(Patient patient, Utilisateur utilisateur) {
        try {
            patientService.create(patient, utilisateur);

            if (patient.getId() != 0) {
                patientEventPublisher.publishPatientCreated(patient.getId());
            }

            ModelView modelView = new ModelView("patients");
            modelView.addAttribute("patients", patientService.findAll());
            modelView.addAttribute("utilisateurs", patientService.findAllUtilisateurs());
            modelView.addAttribute("sexes", patientService.findAllSexes());
            modelView.addAttribute("message", "Le patient a ete cree.");
            return modelView;
        } catch (IllegalArgumentException | DataIntegrityViolationException exception) {
            ModelView modelView = new ModelView("patient-form");
            modelView.addAttribute("patient", patient);
            modelView.addAttribute("utilisateur", utilisateur);
            modelView.addAttribute("sexes", patientService.findAllSexes());
            modelView.addAttribute("error", exception instanceof IllegalArgumentException
                    ? exception.getMessage()
                    : "Cet e-mail est dejà utilise ou les informations ne sont pas valides.");
            return modelView;
        }
    }

    @Auth(roles = { "admin" })
    @UrlMapping(url = "/patients/edit", method = "GET")
    public ModelView editForm(long id) {
        Patient patient = patientService.findById(id);
        if (patient == null) {
            ModelView modelView = new ModelView("patients");
            modelView.addAttribute("patients", patientService.findAll());
            modelView.addAttribute("utilisateurs", patientService.findAllUtilisateurs());
            modelView.addAttribute("sexes", patientService.findAllSexes());
            modelView.addAttribute("message", "Patient introuvable.");
            return modelView;
        }
        ModelView modelView = new ModelView("patient-form");
        modelView.addAttribute("patient", patient);
        modelView.addAttribute("utilisateur", patientService.findUtilisateurById(patient.getUtilisateurId()));
        modelView.addAttribute("sexes", patientService.findAllSexes());
        return modelView;
    }

    @Auth(roles = { "admin" })
    @UrlMapping(url = "/patients/update", method = "POST")
    public ModelView update(Patient patient, Utilisateur utilisateur) {
        try {
            patientService.update(patient, utilisateur);
            ModelView modelView = new ModelView("patients");
            modelView.addAttribute("patients", patientService.findAll());
            modelView.addAttribute("utilisateurs", patientService.findAllUtilisateurs());
            modelView.addAttribute("sexes", patientService.findAllSexes());
            modelView.addAttribute("message", "Les informations du patient ont ete mises à jour.");
            return modelView;
        } catch (IllegalArgumentException | DataIntegrityViolationException exception) {
            ModelView modelView = new ModelView("patient-form");
            modelView.addAttribute("patient", patient);
            modelView.addAttribute("utilisateur", utilisateur);
            modelView.addAttribute("sexes", patientService.findAllSexes());
            modelView.addAttribute("error", exception instanceof IllegalArgumentException
                    ? exception.getMessage()
                    : "Cet e-mail est dejà utilise ou les informations ne sont pas valides.");
            return modelView;
        }
    }

    @Auth(roles = { "admin" })
    @UrlMapping(url = "/patients/delete", method = "POST")
    public ModelView delete(long id) {
        try {
            patientService.delete(id);
            ModelView modelView = new ModelView("patients");
            modelView.addAttribute("patients", patientService.findAll());
            modelView.addAttribute("utilisateurs", patientService.findAllUtilisateurs());
            modelView.addAttribute("sexes", patientService.findAllSexes());
            modelView.addAttribute("message", "Le patient et son compte ont ete supprimes.");
            return modelView;
        } catch (IllegalArgumentException exception) {
            ModelView modelView = new ModelView("patients");
            modelView.addAttribute("patients", patientService.findAll());
            modelView.addAttribute("utilisateurs", patientService.findAllUtilisateurs());
            modelView.addAttribute("sexes", patientService.findAllSexes());
            modelView.addAttribute("message", exception.getMessage());
            return modelView;
        }
    }

}