package service;

import java.io.IOException;
import java.math.BigDecimal;
import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;

import model.Consultation;
import model.OrdonnanceMedicament;
import repository.ConsultationRepository;
import repository.MedecinRepository;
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
        for (OrdonnanceMedicament medicament : medicaments) {
            validateMedicament(medicament);
        }

        long consultationId = consultationRepository.create(consultation, medecinId);
        if (!medicaments.isEmpty()) {
            long ordonnanceId = consultationRepository.createOrdonnance(consultationId);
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
        consultation.setBatiment(consultation.getBatiment() == null ? "" : consultation.getBatiment().trim());
        if (consultation.getBatiment().isEmpty() || consultation.getBatiment().length() > 100) {
            throw new IllegalArgumentException("Veuillez saisir un batiment (100 caracteres maximum).");
        }
        if (consultation.getTension() < 30 || consultation.getTension() > 300
                || consultation.getBpm() < 20 || consultation.getBpm() > 250
                || !within(consultation.getPoids(), "1", "500")
                || !within(consultation.getTemperature(), "30", "45")) {
            throw new IllegalArgumentException("Verifiez les valeurs des constantes vitales.");
        }
    }

    private void validateMedicament(OrdonnanceMedicament medicament) {
        if (medicament == null) {
            throw new IllegalArgumentException("Une ligne de medicament est invalide.");
        }
        medicament.setMedicament(medicament.getMedicament() == null ? "" : medicament.getMedicament().trim());
        medicament.setInstructions(medicament.getInstructions() == null ? "" : medicament.getInstructions().trim());
        if (medicament.getMedicament().isEmpty() || medicament.getMedicament().length() > 150
                || medicament.getDureeJours() < 1 || medicament.getDureeJours() > 365
                || medicament.getInstructions().length() > 255) {
            throw new IllegalArgumentException("Verifiez le nom du medicament, la duree et les instructions.");
        }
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

    private boolean within(BigDecimal value, String min, String max) {
        return value != null && value.compareTo(new BigDecimal(min)) >= 0
                && value.compareTo(new BigDecimal(max)) <= 0;
    }

    private BigDecimal safe(BigDecimal value) {
        return value == null ? BigDecimal.ZERO : value;
    }

    private boolean validDose(BigDecimal value) {
        return value.signum() >= 0 && value.compareTo(new BigDecimal("99.99")) <= 0
                && value.scale() <= 2;
    }
}