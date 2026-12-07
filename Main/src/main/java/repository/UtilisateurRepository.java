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

import model.Utilisateur;

@Repository
public class UtilisateurRepository {

    @Autowired
    private JdbcTemplate jdbcTemplate;

    public Utilisateur findByEmail(String email) {
        List<Utilisateur> utilisateurs = jdbcTemplate.query(
                "SELECT id, email, mdp, role_id FROM utilisateur WHERE email = ?",
                this::map, email);
        return utilisateurs.isEmpty() ? null : utilisateurs.get(0);
    }

    public Utilisateur findById(long id) {
        List<Utilisateur> utilisateurs = jdbcTemplate.query(
                "SELECT id, email, mdp, role_id FROM utilisateur WHERE id = ?",
                this::map, id);
        return utilisateurs.isEmpty() ? null : utilisateurs.get(0);
    }

    public List<Utilisateur> findAll() {
        return jdbcTemplate.query(
                "SELECT id, email, mdp, role_id FROM utilisateur ORDER BY email",
                this::map);
    }

    public long create(final Utilisateur utilisateur) {
        KeyHolder keyHolder = new GeneratedKeyHolder();
        jdbcTemplate.update(con -> {
            PreparedStatement statement = con.prepareStatement(
                    "INSERT INTO utilisateur (email, mdp, role_id) VALUES (?, ?, ?)",
                    Statement.RETURN_GENERATED_KEYS);
            statement.setString(1, utilisateur.getEmail());
            statement.setString(2, utilisateur.getMdp());
            statement.setInt(3, utilisateur.getRoleId());
            return statement;
        }, keyHolder);
        return keyHolder.getKey().longValue();
    }

    public void update(Utilisateur utilisateur) {
        if (utilisateur.getMdp() == null || utilisateur.getMdp().isEmpty()) {
            jdbcTemplate.update("UPDATE utilisateur SET email = ? WHERE id = ?",
                    utilisateur.getEmail(), utilisateur.getId());
        } else {
            jdbcTemplate.update("UPDATE utilisateur SET email = ?, mdp = ? WHERE id = ?",
                    utilisateur.getEmail(), utilisateur.getMdp(), utilisateur.getId());
        }
    }

    public void delete(long id) {
        jdbcTemplate.update("DELETE FROM utilisateur WHERE id = ?", id);
    }

    private Utilisateur map(ResultSet rs, int rowNum) throws SQLException {
        Utilisateur utilisateur = new Utilisateur();
        utilisateur.setId(rs.getLong("id"));
        utilisateur.setEmail(rs.getString("email"));
        utilisateur.setMdp(rs.getString("mdp"));
        utilisateur.setRoleId(rs.getInt("role_id"));
        return utilisateur;
    }
}