package controller;

import org.springframework.beans.factory.annotation.Autowired;

import mg.itu.annotation.Auth;
import mg.itu.annotation.Controller;
import mg.itu.annotation.UrlMapping;
import mg.itu.model.ModelView;
import model.Medecin;
import model.Utilisateur;
import service.MedecinService;
import service.PatientService;

@Controller
public class MedecinController {

    @Autowired
    private MedecinService medecinService;

    @Autowired
    private PatientService patientService;

    @Auth(roles = { "admin" })
    @UrlMapping(url = "/medecins/new", method = "GET")
    public ModelView createForm() {
        ModelView modelView = new ModelView("medecin-form");
        modelView.addAttribute("medecin", new Medecin());
        modelView.addAttribute("utilisateur", new Utilisateur());
        return modelView;
    }

    @Auth(roles = { "admin" })
    @UrlMapping(url = "/medecins/create", method = "POST")
    public ModelView create(Medecin medecin, Utilisateur utilisateur) {
        try {
            medecinService.create(medecin, utilisateur);
            ModelView modelView = patientsView();
            modelView.addAttribute("message", "Le compte medecin a ete cree.");
            return modelView;
        } catch (IllegalArgumentException exception) {
            ModelView modelView = new ModelView("medecin-form");
            modelView.addAttribute("medecin", medecin);
            modelView.addAttribute("utilisateur", utilisateur);
            modelView.addAttribute("error", exception.getMessage());
            return modelView;
        }
    }

    private ModelView patientsView() {
        ModelView modelView = new ModelView("patients");
        modelView.addAttribute("patients", patientService.findAll());
        modelView.addAttribute("utilisateurs", patientService.findAllUtilisateurs());
        modelView.addAttribute("sexes", patientService.findAllSexes());
        modelView.addAttribute("role", "admin");
        return modelView;
    }
}