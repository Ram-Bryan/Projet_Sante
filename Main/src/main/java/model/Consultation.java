package model;

import java.math.BigDecimal;

public class Consultation {

    private long id;
    private long patientId;
    private long medecinId;
    private String medecinNom;
    private int batimentId;
    private String batiment;
    private String dateConsultation;
    private String dateOrdonnance;
    private Short tension;
    private BigDecimal poids;
    private BigDecimal temperature;
    private Short bpm;
    private Ordonnance ordonnance;

    public long getId() { return id; }
    public void setId(long id) { this.id = id; }
    public long getPatientId() { return patientId; }
    public void setPatientId(long patientId) { this.patientId = patientId; }
    public long getMedecinId() { return medecinId; }
    public void setMedecinId(long medecinId) { this.medecinId = medecinId; }
    public String getMedecinNom() { return medecinNom; }
    public void setMedecinNom(String medecinNom) { this.medecinNom = medecinNom; }
    public int getBatimentId() { return batimentId; }
    public void setBatimentId(int batimentId) { this.batimentId = batimentId; }
    public String getBatiment() { return batiment; }
    public void setBatiment(String batiment) { this.batiment = batiment; }
    public String getDateConsultation() { return dateConsultation; }
    public void setDateConsultation(String dateConsultation) { this.dateConsultation = dateConsultation; }
    public String getDateOrdonnance() { return dateOrdonnance; }
    public void setDateOrdonnance(String dateOrdonnance) { this.dateOrdonnance = dateOrdonnance; }
    public Short getTension() { return tension; }
    public void setTension(Short tension) { this.tension = tension; }
    public BigDecimal getPoids() { return poids; }
    public void setPoids(BigDecimal poids) { this.poids = poids; }
    public BigDecimal getTemperature() { return temperature; }
    public void setTemperature(BigDecimal temperature) { this.temperature = temperature; }
    public Short getBpm() { return bpm; }
    public void setBpm(Short bpm) { this.bpm = bpm; }
    public Ordonnance getOrdonnance() { return ordonnance; }
    public void setOrdonnance(Ordonnance ordonnance) { this.ordonnance = ordonnance; }
}