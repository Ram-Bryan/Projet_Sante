package model;

import java.math.BigDecimal;

public class OrdonnanceMedicament {

    private int medicamentId;
    private String medicament;
    private BigDecimal doseMatin = BigDecimal.ZERO;
    private BigDecimal doseMidi = BigDecimal.ZERO;
    private BigDecimal doseSoir = BigDecimal.ZERO;
    private int dureeJours;
    private String instructions;

    public int getMedicamentId() { return medicamentId; }
    public void setMedicamentId(int medicamentId) { this.medicamentId = medicamentId; }
    public String getMedicament() { return medicament; }
    public void setMedicament(String medicament) { this.medicament = medicament; }
    public BigDecimal getDoseMatin() { return doseMatin; }
    public void setDoseMatin(BigDecimal doseMatin) { this.doseMatin = doseMatin; }
    public BigDecimal getDoseMidi() { return doseMidi; }
    public void setDoseMidi(BigDecimal doseMidi) { this.doseMidi = doseMidi; }
    public BigDecimal getDoseSoir() { return doseSoir; }
    public void setDoseSoir(BigDecimal doseSoir) { this.doseSoir = doseSoir; }
    public int getDureeJours() { return dureeJours; }
    public void setDureeJours(int dureeJours) { this.dureeJours = dureeJours; }
    public String getInstructions() { return instructions; }
    public void setInstructions(String instructions) { this.instructions = instructions; }
}