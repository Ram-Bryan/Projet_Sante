package repository;

import java.util.List;
import java.sql.ResultSet;
import java.sql.SQLException;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import model.Role;

@Repository
public class RoleRepository {

    @Autowired
    private JdbcTemplate jdbcTemplate;

    public Role findById(int id) {
        List<Role> roles = jdbcTemplate.query("SELECT id, libelle FROM role WHERE id = ?",
                this::map, id);
        return roles.isEmpty() ? null : roles.get(0);
    }

    public Role findByLibelle(String libelle) {
        List<Role> roles = jdbcTemplate.query("SELECT id, libelle FROM role WHERE libelle = ?",
                this::map, libelle);
        return roles.isEmpty() ? null : roles.get(0);
    }

    private Role map(ResultSet rs, int rowNum) throws SQLException {
        Role role = new Role();
        role.setId(rs.getInt("id"));
        role.setLibelle(rs.getString("libelle"));
        return role;
    }
}