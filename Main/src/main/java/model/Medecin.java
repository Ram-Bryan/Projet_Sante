package model;

public class Medecin {

    private long id;
    private long utilisateurId;
    private String nom;
    private String prenom;

    public long getId() { return id; }
    public void setId(long id) { this.id = id; }
    public long getUtilisateurId() { return utilisateurId; }
    public void setUtilisateurId(long utilisateurId) { this.utilisateurId = utilisateurId; }
    public String getNom() { return nom; }
    public void setNom(String nom) { this.nom = nom; }
    public String getPrenom() { return prenom; }
    public void setPrenom(String prenom) { this.prenom = prenom; }
}