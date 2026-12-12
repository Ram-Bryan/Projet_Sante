package repository;

import java.sql.PreparedStatement;
import java.sql.Statement;
import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.support.GeneratedKeyHolder;
import org.springframework.jdbc.support.KeyHolder;
import org.springframework.stereotype.Repository;

import model.Medicament;

@Repository
public class MedicamentRepository {

    @Autowired
    private JdbcTemplate jdbcTemplate;

    public List<Medicament> findAll() {
        return jdbcTemplate.query("SELECT id, libelle, description FROM medicament ORDER BY libelle", this::map);
    }

    public Medicament findById(int id) {
        List<Medicament> medicaments = jdbcTemplate.query(
                "SELECT id, libelle, description FROM medicament WHERE id = ?", this::map, id);
        return medicaments.isEmpty() ? null : medicaments.get(0);
    }

    public int create(Medicament medicament) {
        KeyHolder keyHolder = new GeneratedKeyHolder();
        jdbcTemplate.update(connection -> {
            PreparedStatement statement = connection.prepareStatement(
                    "INSERT INTO medicament (libelle, description) VALUES (?, ?)", Statement.RETURN_GENERATED_KEYS);
            statement.setString(1, medicament.getLibelle());
            statement.setString(2, medicament.getDescription());
            return statement;
        }, keyHolder);
        return keyHolder.getKey().intValue();
    }

    public boolean update(Medicament medicament) {
        return jdbcTemplate.update("UPDATE medicament SET libelle = ?, description = ? WHERE id = ?",
                medicament.getLibelle(), medicament.getDescription(), medicament.getId()) > 0;
    }

    public boolean delete(int id) {
        return jdbcTemplate.update("DELETE FROM medicament WHERE id = ?", id) > 0;
    }

    private Medicament map(java.sql.ResultSet resultSet, int rowNum) throws java.sql.SQLException {
        Medicament medicament = new Medicament();
        medicament.setId(resultSet.getInt("id"));
        medicament.setLibelle(resultSet.getString("libelle"));
        medicament.setDescription(resultSet.getString("description"));
        return medicament;
    }
}