package repository;

import java.sql.PreparedStatement;
import java.sql.Statement;
import java.sql.Timestamp;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.support.GeneratedKeyHolder;
import org.springframework.jdbc.support.KeyHolder;
import org.springframework.stereotype.Repository;

import model.Consultation;
import model.Ordonnance;
import model.OrdonnanceMedicament;

@Repository
public class ConsultationRepository {

    private static final DateTimeFormatter DATE_FORMAT = DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm");

    @Autowired
    private JdbcTemplate jdbcTemplate;

    public List<Consultation> findByPatientId(long patientId) {
        String sql = "SELECT c.id, c.patient_id, c.medecin_id, c.date_consultation, c.tension, c.poids, "
                + "c.temperature, c.bpm, b.nom AS batiment, CONCAT(m.prenom, ' ', m.nom) AS medecin_nom, "
                + "o.id AS ordonnance_id, o.date_ordonnance, om.medicament_id, med.libelle AS medicament, "
                + "om.dose_matin, om.dose_midi, om.dose_soir, om.duree_jours, om.instructions "
                + "FROM consultation c "
                + "JOIN medecin m ON m.id = c.medecin_id "
                + "JOIN batiment b ON b.id = c.batiment_id "
                + "LEFT JOIN ordonnance o ON o.consultation_id = c.id "
                + "LEFT JOIN ordonnance_medicament om ON om.ordonnance_id = o.id "
                + "LEFT JOIN medicament med ON med.id = om.medicament_id "
                + "WHERE c.patient_id = ? ORDER BY c.date_consultation DESC, c.id DESC, om.id";

        return jdbcTemplate.query(sql, rs -> {
            Map<Long, Consultation> consultations = new LinkedHashMap<>();
            while (rs.next()) {
                long consultationId = rs.getLong("id");
                Consultation consultation = consultations.get(consultationId);
                if (consultation == null) {
                    consultation = new Consultation();
                    consultation.setId(consultationId);
                    consultation.setPatientId(rs.getLong("patient_id"));
                    consultation.setMedecinId(rs.getLong("medecin_id"));
                    consultation.setMedecinNom(rs.getString("medecin_nom"));
                    consultation.setBatiment(rs.getString("batiment"));
                    Timestamp date = rs.getTimestamp("date_consultation");
                    consultation.setDateConsultation(date == null ? "" : DATE_FORMAT.format(date.toLocalDateTime()));
                    consultation.setTension(rs.getShort("tension"));
                    consultation.setPoids(rs.getBigDecimal("poids"));
                    consultation.setTemperature(rs.getBigDecimal("temperature"));
                    consultation.setBpm(rs.getShort("bpm"));
                    consultations.put(consultationId, consultation);
                }

                long ordonnanceId = rs.getLong("ordonnance_id");
                if (!rs.wasNull()) {
                    Ordonnance ordonnance = consultation.getOrdonnance();
                    if (ordonnance == null) {
                        ordonnance = new Ordonnance();
                        ordonnance.setId(ordonnanceId);
                        Timestamp date = rs.getTimestamp("date_ordonnance");
                        ordonnance.setDateOrdonnance(date == null ? "" : DATE_FORMAT.format(date.toLocalDateTime()));
                        consultation.setOrdonnance(ordonnance);
                    }
                    long medicamentId = rs.getLong("medicament_id");
                    if (!rs.wasNull()) {
                        OrdonnanceMedicament medicament = new OrdonnanceMedicament();
                        medicament.setMedicament(rs.getString("medicament"));
                        medicament.setDoseMatin(rs.getBigDecimal("dose_matin"));
                        medicament.setDoseMidi(rs.getBigDecimal("dose_midi"));
                        medicament.setDoseSoir(rs.getBigDecimal("dose_soir"));
                        medicament.setDureeJours(rs.getInt("duree_jours"));
                        medicament.setInstructions(rs.getString("instructions"));
                        ordonnance.getMedicaments().add(medicament);
                    }
                }
            }
            return new ArrayList<>(consultations.values());
        }, patientId);
    }

    public long create(Consultation consultation, long medecinId) {
        int batimentId = findOrCreateBatiment(consultation.getBatiment());
        KeyHolder keyHolder = new GeneratedKeyHolder();
        jdbcTemplate.update(connection -> {
            PreparedStatement statement = connection.prepareStatement(
                    "INSERT INTO consultation (patient_id, medecin_id, batiment_id, tension, poids, temperature, bpm) "
                            + "VALUES (?, ?, ?, ?, ?, ?, ?)", Statement.RETURN_GENERATED_KEYS);
            statement.setLong(1, consultation.getPatientId());
            statement.setLong(2, medecinId);
            statement.setInt(3, batimentId);
            statement.setShort(4, consultation.getTension());
            statement.setBigDecimal(5, consultation.getPoids());
            statement.setBigDecimal(6, consultation.getTemperature());
            statement.setShort(7, consultation.getBpm());
            return statement;
        }, keyHolder);
        return keyHolder.getKey().longValue();
    }

    public long createOrdonnance(long consultationId) {
        KeyHolder keyHolder = new GeneratedKeyHolder();
        jdbcTemplate.update(connection -> {
            PreparedStatement statement = connection.prepareStatement(
                    "INSERT INTO ordonnance (consultation_id) VALUES (?)", Statement.RETURN_GENERATED_KEYS);
            statement.setLong(1, consultationId);
            return statement;
        }, keyHolder);
        return keyHolder.getKey().longValue();
    }

    public void addMedicament(long ordonnanceId, OrdonnanceMedicament medicament) {
        int medicamentId = findOrCreateMedicament(medicament.getMedicament());
        jdbcTemplate.update(connection -> {
            PreparedStatement statement = connection.prepareStatement(
                    "INSERT INTO ordonnance_medicament (ordonnance_id, medicament_id, dose_matin, dose_midi, "
                            + "dose_soir, duree_jours, instructions) VALUES (?, ?, ?, ?, ?, ?, ?)");
            statement.setLong(1, ordonnanceId);
            statement.setInt(2, medicamentId);
            statement.setBigDecimal(3, medicament.getDoseMatin());
            statement.setBigDecimal(4, medicament.getDoseMidi());
            statement.setBigDecimal(5, medicament.getDoseSoir());
            statement.setInt(6, medicament.getDureeJours());
            statement.setString(7, medicament.getInstructions());
            return statement;
        });
    }

    private int findOrCreateBatiment(String nom) {
        KeyHolder keyHolder = new GeneratedKeyHolder();
        jdbcTemplate.update(connection -> {
            PreparedStatement statement = connection.prepareStatement(
                    "INSERT INTO batiment (nom) VALUES (?) ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id)",
                    Statement.RETURN_GENERATED_KEYS);
            statement.setString(1, nom);
            return statement;
        }, keyHolder);
        return keyHolder.getKey().intValue();
    }

    private int findOrCreateMedicament(String libelle) {
        KeyHolder keyHolder = new GeneratedKeyHolder();
        jdbcTemplate.update(connection -> {
            PreparedStatement statement = connection.prepareStatement(
                    "INSERT INTO medicament (libelle) VALUES (?) ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id)",
                    Statement.RETURN_GENERATED_KEYS);
            statement.setString(1, libelle);
            return statement;
        }, keyHolder);
        return keyHolder.getKey().intValue();
    }
}