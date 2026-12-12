package service;

import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import model.Medicament;
import repository.MedicamentRepository;

@Service
public class MedicamentService {

    @Autowired
    private MedicamentRepository medicamentRepository;

    public List<Medicament> findAll() {
        return medicamentRepository.findAll();
    }

    public Medicament findById(int id) {
        return medicamentRepository.findById(id);
    }

    public void create(Medicament medicament) {
        validate(medicament);
        medicamentRepository.create(medicament);
    }

    public void update(Medicament medicament) {
        validate(medicament);
        if (medicamentRepository.findById(medicament.getId()) == null) {
            throw new IllegalArgumentException("Medicament introuvable.");
        }
        medicamentRepository.update(medicament);
    }

    public void delete(int id) {
        if (!medicamentRepository.delete(id)) {
            throw new IllegalArgumentException("Medicament introuvable.");
        }
    }

    private void validate(Medicament medicament) {
        if (medicament == null) {
            throw new IllegalArgumentException("Les informations du medicament sont obligatoires.");
        }
        String libelle = medicament.getLibelle() == null ? "" : medicament.getLibelle().trim();
        String description = medicament.getDescription() == null ? "" : medicament.getDescription().trim();
        if (libelle.isEmpty() || libelle.length() > 150 || description.length() > 65535) {
            throw new IllegalArgumentException("Le libelle est obligatoire (150 caracteres maximum).");
        }
        medicament.setLibelle(libelle);
        medicament.setDescription(description.isEmpty() ? null : description);
    }
}