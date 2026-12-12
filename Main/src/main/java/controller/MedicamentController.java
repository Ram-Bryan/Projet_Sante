package controller;

import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.dao.DataIntegrityViolationException;

import mg.itu.annotation.Auth;
import mg.itu.annotation.Controller;
import mg.itu.annotation.UrlMapping;
import mg.itu.annotation.WebAPI;
import mg.itu.model.ModelView;
import mg.itu.model.MySession;
import model.Medicament;
import service.MedicamentService;

@Controller
public class MedicamentController {

    @Autowired
    private MedicamentService medicamentService;

    @Auth(roles = { "admin", "medecin" })
    @UrlMapping(url = "/medicaments", method = "GET")
    public ModelView findAll(MySession session) {
        return listView(role(session), null, null);
    }

    @Auth(roles = { "admin", "medecin" })
    @WebAPI
    @UrlMapping(url = "/api/medicaments", method = "GET")
    public List<Medicament> findAllJson() {
        return medicamentService.findAll();
    }

    @Auth(roles = { "admin", "medecin" })
    @UrlMapping(url = "/medicaments/new", method = "GET")
    public ModelView createForm(MySession session) {
        return formView(new Medicament(), role(session), null);
    }

    @Auth(roles = { "admin", "medecin" })
    @UrlMapping(url = "/medicaments/create", method = "POST")
    public ModelView create(Medicament medicament, MySession session) {
        String role = role(session);
        try {
            medicamentService.create(medicament);
            return listView(role, "Le medicament a ete ajoute.", null);
        } catch (IllegalArgumentException exception) {
            return formView(medicament, role, exception.getMessage());
        } catch (DataIntegrityViolationException exception) {
            return formView(medicament, role, "Ce libelle existe dejà.");
        }
    }

    @Auth(roles = { "admin", "medecin" })
    @UrlMapping(url = "/medicaments/edit", method = "GET")
    public ModelView editForm(int id, MySession session) {
        Medicament medicament = medicamentService.findById(id);
        if (medicament == null) {
            return listView(role(session), null, "Medicament introuvable.");
        }
        return formView(medicament, role(session), null);
    }

    @Auth(roles = { "admin", "medecin" })
    @UrlMapping(url = "/medicaments/update", method = "POST")
    public ModelView update(Medicament medicament, MySession session) {
        String role = role(session);
        try {
            medicamentService.update(medicament);
            return listView(role, "Le medicament a ete modifie.", null);
        } catch (IllegalArgumentException exception) {
            return formView(medicament, role, exception.getMessage());
        } catch (DataIntegrityViolationException exception) {
            return formView(medicament, role, "Ce libelle est dejà utilise.");
        }
    }

    @Auth(roles = { "admin", "medecin" })
    @UrlMapping(url = "/medicaments/delete", method = "POST")
    public ModelView delete(int id, MySession session) {
        String role = role(session);
        try {
            medicamentService.delete(id);
            return listView(role, "Le medicament a ete supprime.", null);
        } catch (DataIntegrityViolationException exception) {
            return listView(role, null, "Ce medicament figure dejà sur une ordonnance et ne peut pas etre supprime.");
        } catch (IllegalArgumentException exception) {
            return listView(role, null, exception.getMessage());
        }
    }

    private ModelView listView(String role, String message, String error) {
        ModelView modelView = new ModelView("medicaments");
        modelView.addAttribute("medicaments", medicamentService.findAll());
        modelView.addAttribute("role", role);
        modelView.addAttribute("message", message);
        modelView.addAttribute("error", error);
        return modelView;
    }

    private ModelView formView(Medicament medicament, String role, String error) {
        ModelView modelView = new ModelView("medicament-form");
        modelView.addAttribute("medicament", medicament == null ? new Medicament() : medicament);
        modelView.addAttribute("role", role);
        modelView.addAttribute("error", error);
        return modelView;
    }

    private String role(MySession session) {
        String role = session.getSession("auth-role", String.class);
        return role == null ? "admin" : role;
    }
}