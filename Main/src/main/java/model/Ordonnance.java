package model;

import java.util.ArrayList;
import java.util.List;

public class Ordonnance {

    private long id;
    private String dateOrdonnance;
    private List<OrdonnanceMedicament> medicaments = new ArrayList<>();

    public long getId() { return id; }
    public void setId(long id) { this.id = id; }
    public String getDateOrdonnance() { return dateOrdonnance; }
    public void setDateOrdonnance(String dateOrdonnance) { this.dateOrdonnance = dateOrdonnance; }
    public List<OrdonnanceMedicament> getMedicaments() { return medicaments; }
    public void setMedicaments(List<OrdonnanceMedicament> medicaments) { this.medicaments = medicaments; }
}