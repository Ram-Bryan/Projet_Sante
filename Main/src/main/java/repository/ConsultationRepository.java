package repository;

import java.sql.PreparedStatement;
import java.sql.Statement;
import java.sql.Timestamp;
import java.time.LocalDate;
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
        String sql = "SELECT c.id, c.patient_id, c.medecin_id, c.batiment_id, c.date_consultation, c.tension, c.poids, "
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
                    consultation.setBatimentId(rs.getInt("batiment_id"));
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
                        medicament.setMedicamentId(rs.getInt("medicament_id"));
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
        KeyHolder keyHolder = new GeneratedKeyHolder();
        jdbcTemplate.update(connection -> {
            PreparedStatement statement = connection.prepareStatement(
                    "INSERT INTO consultation (patient_id, medecin_id, batiment_id, date_consultation, tension, poids, temperature, bpm) "
                            + "VALUES (?, ?, ?, ?, ?, ?, ?, ?)", Statement.RETURN_GENERATED_KEYS);
            statement.setLong(1, consultation.getPatientId());
            statement.setLong(2, medecinId);
            statement.setInt(3, consultation.getBatimentId());
            statement.setTimestamp(4,
                    Timestamp.valueOf(LocalDate.parse(consultation.getDateConsultation()).atStartOfDay()));
            statement.setShort(5, consultation.getTension());
            statement.setBigDecimal(6, consultation.getPoids());
            statement.setBigDecimal(7, consultation.getTemperature());
            statement.setShort(8, consultation.getBpm());
            return statement;
        }, keyHolder);
        return keyHolder.getKey().longValue();
    }

    public long createOrdonnance(long consultationId, String ordonnanceDate) {
        KeyHolder keyHolder = new GeneratedKeyHolder();
        jdbcTemplate.update(connection -> {
            PreparedStatement statement = connection.prepareStatement(
                    "INSERT INTO ordonnance (consultation_id, date_ordonnance) VALUES (?, ?)",
                    Statement.RETURN_GENERATED_KEYS);
            statement.setLong(1, consultationId);
            statement.setTimestamp(2, Timestamp.valueOf(LocalDate.parse(ordonnanceDate).atStartOfDay()));
            return statement;
        }, keyHolder);
        return keyHolder.getKey().longValue();
    }

    public boolean belongsToPatient(long consultationId, long patientId) {
        Integer count = jdbcTemplate.queryForObject(
                "SELECT COUNT(*) FROM consultation WHERE id = ? AND patient_id = ?",
                Integer.class, consultationId, patientId);
        return count != null && count > 0;
    }

    public Long findOrdonnanceId(long consultationId) {
        List<Long> ids = jdbcTemplate.query("SELECT id FROM ordonnance WHERE consultation_id = ?",
                (rs, rowNum) -> rs.getLong("id"), consultationId);
        return ids.isEmpty() ? null : ids.get(0);
    }

    public void update(Consultation consultation) {
        jdbcTemplate.update("UPDATE consultation SET batiment_id = ?, date_consultation = ?, tension = ?, "
                        + "poids = ?, temperature = ?, bpm = ? WHERE id = ?",
                consultation.getBatimentId(),
                Timestamp.valueOf(LocalDate.parse(consultation.getDateConsultation()).atStartOfDay()),
                consultation.getTension(), consultation.getPoids(), consultation.getTemperature(),
                consultation.getBpm(), consultation.getId());
    }

    public void updateOrdonnance(long ordonnanceId, String date) {
        jdbcTemplate.update("UPDATE ordonnance SET date_ordonnance = ? WHERE id = ?",
                Timestamp.valueOf(LocalDate.parse(date).atStartOfDay()), ordonnanceId);
    }

    public void deleteMedications(long ordonnanceId) {
        jdbcTemplate.update("DELETE FROM ordonnance_medicament WHERE ordonnance_id = ?", ordonnanceId);
    }

    public void deleteOrdonnance(long ordonnanceId) {
        deleteMedications(ordonnanceId);
        jdbcTemplate.update("DELETE FROM ordonnance WHERE id = ?", ordonnanceId);
    }

    public void deleteConsultation(long consultationId) {
        jdbcTemplate.update("DELETE om FROM ordonnance_medicament om JOIN ordonnance o "
                + "ON o.id = om.ordonnance_id WHERE o.consultation_id = ?", consultationId);
        jdbcTemplate.update("DELETE FROM ordonnance WHERE consultation_id = ?", consultationId);
        jdbcTemplate.update("DELETE FROM consultation WHERE id = ?", consultationId);
    }

    public void addMedicament(long ordonnanceId, OrdonnanceMedicament medicament) {
        jdbcTemplate.update(connection -> {
            PreparedStatement statement = connection.prepareStatement(
                    "INSERT INTO ordonnance_medicament (ordonnance_id, medicament_id, dose_matin, dose_midi, "
                            + "dose_soir, duree_jours, instructions) VALUES (?, ?, ?, ?, ?, ?, ?)");
            statement.setLong(1, ordonnanceId);
            statement.setInt(2, medicament.getMedicamentId());
            statement.setBigDecimal(3, medicament.getDoseMatin());
            statement.setBigDecimal(4, medicament.getDoseMidi());
            statement.setBigDecimal(5, medicament.getDoseSoir());
            statement.setInt(6, medicament.getDureeJours());
            statement.setString(7, medicament.getInstructions());
            return statement;
        });
    }

}