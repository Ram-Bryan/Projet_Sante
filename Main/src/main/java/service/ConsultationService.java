package service;

import java.io.IOException;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.format.DateTimeParseException;
import java.util.HashSet;
import java.util.List;
import java.util.Set;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;

import model.Consultation;
import model.Medicament;
import model.OrdonnanceMedicament;
import repository.BatimentRepository;
import repository.ConsultationRepository;
import repository.MedecinRepository;
import repository.MedicamentRepository;
import repository.PatientRepository;

@Service
public class ConsultationService {

    private final ObjectMapper objectMapper = new ObjectMapper();

    @Autowired
    private ConsultationRepository consultationRepository;

    @Autowired
    private MedecinRepository medecinRepository;

    @Autowired
    private PatientRepository patientRepository;

    @Autowired
    private BatimentRepository batimentRepository;

    @Autowired
    private MedicamentRepository medicamentRepository;

    public List<Consultation> findByPatientId(long patientId) {
        return consultationRepository.findByPatientId(patientId);
    }

    @Transactional
    public long create(Consultation consultation, String ordonnanceJson, long utilisateurId) {
        if (consultation == null || patientRepository.findById(consultation.getPatientId()) == null) {
            throw new IllegalArgumentException("Veuillez selectionner un patient existant.");
        }
        Long medecinId = medecinRepository.findIdByUtilisateurId(utilisateurId);
        if (medecinId == null) {
            throw new IllegalArgumentException("Le profil medecin de ce compte n'est pas configure.");
        }
        validateConsultation(consultation);

        List<OrdonnanceMedicament> medicaments = parseMedicaments(ordonnanceJson);
        if (!medicaments.isEmpty()) {
            validateDate(consultation.getDateOrdonnance(), "ordonnance");
        }
        Set<Integer> medicamentIds = new HashSet<>();
        for (OrdonnanceMedicament medicament : medicaments) {
            validateMedicament(medicament);
            if (!medicamentIds.add(medicament.getMedicamentId())) {
                throw new IllegalArgumentException("Un medicament ne peut apparaître qu'une fois par ordonnance.");
            }
        }

        long consultationId = consultationRepository.create(consultation, medecinId);
        if (!medicaments.isEmpty()) {
            long ordonnanceId = consultationRepository.createOrdonnance(consultationId, consultation.getDateOrdonnance());
            for (OrdonnanceMedicament medicament : medicaments) {
                consultationRepository.addMedicament(ordonnanceId, medicament);
            }
        }
        return consultationId;
    }

    private List<OrdonnanceMedicament> parseMedicaments(String ordonnanceJson) {
        if (ordonnanceJson == null || ordonnanceJson.isBlank()) {
            return List.of();
        }
        try {
            List<OrdonnanceMedicament> medicaments = objectMapper.readValue(
                    ordonnanceJson, new TypeReference<List<OrdonnanceMedicament>>() {});
            return medicaments == null ? List.of() : medicaments;
        } catch (IOException exception) {
            throw new IllegalArgumentException("Les lignes de l'ordonnance sont invalides.");
        }
    }

    private void validateConsultation(Consultation consultation) {
        if (consultation.getBatimentId() <= 0 || !batimentRepository.exists(consultation.getBatimentId())) {
            throw new IllegalArgumentException("Veuillez selectionner un batiment existant.");
        }
        validateDate(consultation.getDateConsultation(), "consultation");
        if (consultation.getTension() == null || consultation.getBpm() == null
                || !fitsColumn(consultation.getPoids(), "999.99")
                || !fitsColumn(consultation.getTemperature(), "999.9")) {
            throw new IllegalArgumentException("Saisissez des valeurs numeriques compatibles avec les colonnes du dossier.");
        }
    }

    private void validateDate(String value, String label) {
        try {
            LocalDate.parse(value);
        } catch (DateTimeParseException | NullPointerException exception) {
            throw new IllegalArgumentException("Veuillez saisir une date de " + label + " valide.");
        }
    }

    private void validateMedicament(OrdonnanceMedicament medicament) {
        if (medicament == null) {
            throw new IllegalArgumentException("Une ligne de medicament est invalide.");
        }
        medicament.setInstructions(medicament.getInstructions() == null ? "" : medicament.getInstructions().trim());
        Medicament reference = medicament.getMedicamentId() <= 0 ? null
                : medicamentRepository.findById(medicament.getMedicamentId());
        if (reference == null || medicament.getDureeJours() < 1 || medicament.getDureeJours() > 365
                || medicament.getInstructions().length() > 255) {
            throw new IllegalArgumentException("Selectionnez un medicament et verifiez sa duree et ses instructions.");
        }
        medicament.setMedicament(reference.getLibelle());
        BigDecimal matin = safe(medicament.getDoseMatin());
        BigDecimal midi = safe(medicament.getDoseMidi());
        BigDecimal soir = safe(medicament.getDoseSoir());
        BigDecimal total = matin.add(midi).add(soir);
        if (!validDose(matin) || !validDose(midi) || !validDose(soir) || total.signum() <= 0) {
            throw new IllegalArgumentException("La posologie doit contenir au moins une prise et rester positive.");
        }
        medicament.setDoseMatin(matin);
        medicament.setDoseMidi(midi);
        medicament.setDoseSoir(soir);
    }

    private boolean fitsColumn(BigDecimal value, String maximumAbsoluteValue) {
        return value != null && value.abs().compareTo(new BigDecimal(maximumAbsoluteValue)) <= 0;
    }

    private BigDecimal safe(BigDecimal value) {
        return value == null ? BigDecimal.ZERO : value;
    }

    private boolean validDose(BigDecimal value) {
        return value.signum() >= 0 && value.compareTo(new BigDecimal("99.99")) <= 0
                && value.scale() <= 2;
    }
}