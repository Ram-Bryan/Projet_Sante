package controller;

import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;

import mg.itu.annotation.Auth;
import mg.itu.annotation.Controller;
import mg.itu.annotation.UrlMapping;
import mg.itu.annotation.WebAPI;
import mg.itu.model.ModelView;
import mg.itu.model.MySession;
import model.Consultation;
import model.Patient;
import model.Utilisateur;
import service.ConsultationService;
import service.PatientService;
import service.QrCodeService;

@Controller
public class ConsultationController {

    @Autowired
    private ConsultationService consultationService;

    @Autowired
    private PatientService patientService;

    @Autowired
    private QrCodeService qrCodeService;

    @WebAPI
    @UrlMapping(url = "/api/patient/consultations", method = "GET")
    public List<Consultation> findByPatientIdJson(long id) {
        return consultationService.findByPatientId(id);
    }

    @Auth(roles = { "medecin" })
    @UrlMapping(url = "/consultations/new", method = "GET")
    public ModelView createForm(String patientId, MySession session) {
        ModelView modelView = new ModelView("consultation-form");
        modelView.addAttribute("patients", patientService.findAll());
        modelView.addAttribute("patientId", patientId == null ? "" : patientId);
        modelView.addAttribute("role", session.getSession("auth-role", String.class));
        return modelView;
    }

    @Auth(roles = { "medecin" })
    @UrlMapping(url = "/consultations/create", method = "POST")
    public ModelView create(Consultation consultation, String ordonnanceJson, MySession session) {
        Long utilisateurId = session.getSession("auth-user", Long.class);
        try {
            consultationService.create(consultation, ordonnanceJson, utilisateurId == null ? 0 : utilisateurId);
            return patientDetail(consultation.getPatientId(), "La consultation a ete enregistree.", null);
        } catch (IllegalArgumentException exception) {
            ModelView modelView = new ModelView("consultation-form");
            modelView.addAttribute("patients", patientService.findAll());
            modelView.addAttribute("patientId", consultation == null ? "" : consultation.getPatientId());
            modelView.addAttribute("consultation", consultation);
            modelView.addAttribute("role", "medecin");
            modelView.addAttribute("error", exception.getMessage());
            return modelView;
        }
    }

    @Auth(roles = { "medecin" })
    @UrlMapping(url = "/consultations/update", method = "POST")
    public ModelView update(Consultation consultation, String ordonnanceJson) {
        long patientId = consultation == null ? 0 : consultation.getPatientId();
        try {
            consultationService.update(consultation, ordonnanceJson);
            return patientDetail(patientId, "La consultation et son ordonnance ont ete mises à jour.", null);
        } catch (IllegalArgumentException exception) {
            return patientDetail(patientId, null, exception.getMessage());
        }
    }

    @Auth(roles = { "medecin" })
    @UrlMapping(url = "/consultations/delete", method = "POST")
    public ModelView delete(long id, long patientId) {
        try {
            consultationService.delete(id, patientId);
            return patientDetail(patientId, "La consultation a ete supprimee.", null);
        } catch (IllegalArgumentException exception) {
            return patientDetail(patientId, null, exception.getMessage());
        }
    }

    @Auth(roles = { "medecin" })
    @UrlMapping(url = "/consultations/ordonnance/delete", method = "POST")
    public ModelView deleteOrdonnance(long consultationId, long patientId) {
        try {
            consultationService.deleteOrdonnance(consultationId, patientId);
            return patientDetail(patientId, "L'ordonnance a ete supprimee.", null);
        } catch (IllegalArgumentException exception) {
            return patientDetail(patientId, null, exception.getMessage());
        }
    }

    private ModelView patientDetail(long patientId, String message, String error) {
        Patient patient = patientService.findById(patientId);
        ModelView modelView = new ModelView("patient");
        modelView.addAttribute("patient", patient);
        modelView.addAttribute("utilisateur", patient == null ? null
                : patientService.findUtilisateurById(patient.getUtilisateurId()));
        modelView.addAttribute("sexe", patient == null ? null : patientService.findSexeById(patient.getSexeId()));
        modelView.addAttribute("qrcode", patient == null ? null : qrCodeService.findDataUri(patientId));
        modelView.addAttribute("consultations", patient == null ? List.of()
                : consultationService.findByPatientId(patientId));
        modelView.addAttribute("role", "medecin");
        modelView.addAttribute("message", message);
        modelView.addAttribute("error", error);
        return modelView;
    }
}