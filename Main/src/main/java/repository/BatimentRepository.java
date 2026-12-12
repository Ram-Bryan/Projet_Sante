package repository;

import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import model.Batiment;

@Repository
public class BatimentRepository {

    @Autowired
    private JdbcTemplate jdbcTemplate;

    public List<Batiment> findAll() {
        return jdbcTemplate.query("SELECT id, nom FROM batiment ORDER BY nom", (rs, rowNum) -> {
            Batiment batiment = new Batiment();
            batiment.setId(rs.getInt("id"));
            batiment.setNom(rs.getString("nom"));
            return batiment;
        });
    }

    public boolean exists(int id) {
        Integer count = jdbcTemplate.queryForObject("SELECT COUNT(*) FROM batiment WHERE id = ?", Integer.class, id);
        return count != null && count > 0;
    }
}