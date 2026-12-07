package repository;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import model.Sexe;

@Repository
public class SexeRepository {

    @Autowired
    private JdbcTemplate jdbcTemplate;

    public List<Sexe> findAll() {
        return jdbcTemplate.query("SELECT id, libelle FROM sexe ORDER BY id", this::map);
    }

    public Sexe findById(int id) {
        List<Sexe> sexes = jdbcTemplate.query("SELECT id, libelle FROM sexe WHERE id = ?",
                this::map, id);
        return sexes.isEmpty() ? null : sexes.get(0);
    }

    private Sexe map(ResultSet rs, int rowNum) throws SQLException {
        Sexe sexe = new Sexe();
        sexe.setId(rs.getInt("id"));
        sexe.setLibelle(rs.getString("libelle"));
        return sexe;
    }
}