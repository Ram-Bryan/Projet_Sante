package controller;

import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;

import mg.itu.annotation.Auth;
import mg.itu.annotation.Controller;
import mg.itu.annotation.UrlMapping;
import mg.itu.annotation.WebAPI;
import model.Batiment;
import service.BatimentService;

@Controller
public class ReferenceController {

    @Autowired
    private BatimentService batimentService;

    @Auth(roles = { "admin", "medecin" })
    @WebAPI
    @UrlMapping(url = "/api/batiments", method = "GET")
    public List<Batiment> batiments() {
        return batimentService.findAll();
    }
}