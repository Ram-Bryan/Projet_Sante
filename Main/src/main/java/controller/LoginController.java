package controller;

import org.springframework.beans.factory.annotation.Autowired;

import mg.itu.annotation.Controller;
import mg.itu.annotation.UrlMapping;
import mg.itu.model.ModelView;
import mg.itu.model.MySession;
import model.Patient;
import model.Role;
import model.Sexe;
import model.Utilisateur;
import service.AuthenticationService;
import service.PatientService;
import service.QrCodeService;

@Controller
public class LoginController {

    @Autowired
    private AuthenticationService authenticationService;

    @Autowired
    private PatientService patientService;

    @Autowired
    private QrCodeService qrCodeService;

    @UrlMapping(url = "/", method = "GET")
    public ModelView home() { return new ModelView("login"); }

    @UrlMapping(url = "/login", method = "GET")
    public ModelView loginPage() { return new ModelView("login"); }

    @UrlMapping(url = "/login", method = "POST")
    public ModelView login(Utilisateur credentials, MySession session) {
        Utilisateur utilisateur = authenticationService.authenticate(credentials);
        if (utilisateur == null) {
            ModelView modelView = new ModelView("login");
            modelView.addAttribute("error", "E-mail ou mot de passe incorrect.");
            modelView.addAttribute("email", credentials == null ? "" : credentials.getEmail());
            return modelView;
        }

        Role role = authenticationService.findRoleById(utilisateur.getRoleId());
        session.addSession("auth-user", utilisateur.getId());
        session.addSession("auth-role", role.getLibelle());

        if ("admin".equals(role.getLibelle())) {
            ModelView modelView = new ModelView("patients");
            modelView.addAttribute("patients", patientService.findAll());
            modelView.addAttribute("utilisateurs", patientService.findAllUtilisateurs());
            modelView.addAttribute("sexes", patientService.findAllSexes());
            modelView.addAttribute("role", role.getLibelle());
            return modelView;
        }
        if ("patient".equals(role.getLibelle())) {
            Patient patient = patientService.findByUtilisateurId(utilisateur.getId());
            ModelView modelView = new ModelView("patient");
            modelView.addAttribute("patient", patient);
            modelView.addAttribute("utilisateur", utilisateur);
            modelView.addAttribute("sexe", patient == null ? null : patientService.findSexeById(patient.getSexeId()));
            modelView.addAttribute("qrcode", patient == null ? null : qrCodeService.findDataUri(patient.getId()));
            modelView.addAttribute("role", role.getLibelle());
            return modelView;
        }
        if ("medecin".equals(role.getLibelle())) {
            ModelView modelView = new ModelView("patients");
            modelView.addAttribute("patients", patientService.findAll());
            modelView.addAttribute("utilisateurs", patientService.findAllUtilisateurs());
            modelView.addAttribute("sexes", patientService.findAllSexes());
            modelView.addAttribute("role", role.getLibelle());
            return modelView;
        }
        if ("medecin".equals(role.getLibelle())) {
            ModelView modelView = new ModelView("patients");
            modelView.addAttribute("patients", patientService.findAll());
            modelView.addAttribute("utilisateurs", patientService.findAllUtilisateurs());
            modelView.addAttribute("sexes", patientService.findAllSexes());
            modelView.addAttribute("role", role.getLibelle());
            return modelView;
        }
        return new ModelView("login");
    }

    @UrlMapping(url = "/logout", method = "POST")
    public ModelView logout(MySession session) {
        session.clearSession();
        return new ModelView("login");
    }

}