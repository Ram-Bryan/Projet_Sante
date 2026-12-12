package controller;

import org.springframework.beans.factory.annotation.Autowired;

import mg.itu.annotation.Auth;
import mg.itu.annotation.Controller;
import mg.itu.annotation.UrlMapping;
import mg.itu.model.ModelView;
import mg.itu.model.MySession;
import service.MedicamentService;
import service.PatientService;

@Controller
public class HomeController {

    @Autowired
    private PatientService patientService;

    @Autowired
    private MedicamentService medicamentService;

    @Auth(roles = { "admin", "medecin" })
    @UrlMapping(url = "/home", method = "GET")
    public ModelView home(MySession session) {
        String role = session.getSession("auth-role", String.class);
        ModelView modelView = new ModelView("home");
        modelView.addAttribute("role", role);
        modelView.addAttribute("patientCount", patientService.findAll().size());
        modelView.addAttribute("medicationCount", medicamentService.findAll().size());
        return modelView;
    }
}