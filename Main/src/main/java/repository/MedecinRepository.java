package repository;

import java.util.List;
import java.sql.PreparedStatement;
import java.sql.Statement;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.support.GeneratedKeyHolder;
import org.springframework.jdbc.support.KeyHolder;
import org.springframework.stereotype.Repository;

import model.Medecin;

@Repository
public class MedecinRepository {

    @Autowired
    private JdbcTemplate jdbcTemplate;

    public Long findIdByUtilisateurId(long utilisateurId) {
        List<Long> ids = jdbcTemplate.query(
                "SELECT id FROM medecin WHERE utilisateur_id = ?",
                (rs, rowNum) -> rs.getLong("id"), utilisateurId);
        return ids.isEmpty() ? null : ids.get(0);
    }

    public long create(Medecin medecin) {
        KeyHolder keyHolder = new GeneratedKeyHolder();
        jdbcTemplate.update(connection -> {
            PreparedStatement statement = connection.prepareStatement(
                    "INSERT INTO medecin (utilisateur_id, nom, prenom) VALUES (?, ?, ?)",
                    Statement.RETURN_GENERATED_KEYS);
            statement.setLong(1, medecin.getUtilisateurId());
            statement.setString(2, medecin.getNom());
            statement.setString(3, medecin.getPrenom());
            return statement;
        }, keyHolder);
        return keyHolder.getKey().longValue();
    }
}