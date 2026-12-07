package repository;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.PreparedStatementCreator;
import org.springframework.jdbc.support.GeneratedKeyHolder;
import org.springframework.jdbc.support.KeyHolder;
import org.springframework.stereotype.Repository;

import model.Patient;

@Repository
public class PatientRepository {

    @Autowired
    private JdbcTemplate jdbcTemplate;

    public List<Patient> findAll() {
        return jdbcTemplate.query(
                "SELECT * FROM v_patient ORDER BY nom, prenom",
                this::map);
    }

    public Patient findById(long id) {
        List<Patient> r = jdbcTemplate.query(
                "SELECT * FROM v_patient WHERE id = ?",
                this::map, id);
        return r.isEmpty() ? null : r.get(0);
    }

    public Patient findByUtilisateurId(long utilisateurId) {
        List<Patient> r = jdbcTemplate.query(
                "SELECT * FROM v_patient WHERE utilisateur_id = ?",
                this::map, utilisateurId);
        return r.isEmpty() ? null : r.get(0);
    }

    public long create(Patient p) {
        KeyHolder keyHolder = new GeneratedKeyHolder();
        jdbcTemplate.update(con -> {
            PreparedStatement ps = con.prepareStatement(
                    "INSERT INTO patient (utilisateur_id, nom, prenom, date_naissance, telephone, adresse, sexe_id) VALUES (?, ?, ?, ?, ?, ?, ?)",
                    Statement.RETURN_GENERATED_KEYS);
            ps.setLong(1, p.getUtilisateurId());
            ps.setString(2, p.getNom());
            ps.setString(3, p.getPrenom());
            ps.setObject(4, p.getDateNaissance());
            ps.setString(5, p.getTelephone());
            ps.setString(6, p.getAdresse());
            ps.setInt(7, p.getSexeId());
            return ps;
        }, keyHolder);
        return keyHolder.getKey().longValue();
    }

    public void update(Patient patient) {
        jdbcTemplate.update(
                "UPDATE patient SET nom = ?, prenom = ?, date_naissance = ?, telephone = ?, adresse = ?, sexe_id = ? WHERE id = ?",
                patient.getNom(), patient.getPrenom(), patient.getDateNaissance(), patient.getTelephone(),
                patient.getAdresse(), patient.getSexeId(), patient.getId());
    }

    public void delete(long id) {
        jdbcTemplate.update("DELETE FROM patient WHERE id = ?", id);
    }

    private Patient map(ResultSet rs, int rowNum) throws SQLException {
        Patient p = new Patient();
        p.setId(rs.getLong("id"));
        p.setUtilisateurId(rs.getLong("utilisateur_id"));
        p.setNom(rs.getString("nom"));
        p.setPrenom(rs.getString("prenom"));
        p.setDateNaissance(rs.getDate("date_naissance").toLocalDate());
        p.setTelephone(rs.getString("telephone"));
        p.setAdresse(rs.getString("adresse"));
        p.setSexeId(rs.getInt("sexe_id"));
        p.setSexeLibelle(rs.getString("sexe_libelle"));
        p.setEmail(rs.getString("email"));
        return p;
    }

}