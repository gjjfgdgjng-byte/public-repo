package com.qijing.dao;

import com.qijing.entity.Relation;
import com.qijing.util.DBUtil;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

/**
 * 生态关系表 t_relation 数据访问类。
 */
public class RelationDao {

    private static final String BASE_SQL =
            "SELECT r.id, r.species_a_id, r.species_b_id, r.rel_type, r.note, " +
            "a.code AS a_code, a.zh AS a_zh, b.code AS b_code, b.zh AS b_zh " +
            "FROM t_relation r " +
            "JOIN t_species a ON a.id = r.species_a_id " +
            "JOIN t_species b ON b.id = r.species_b_id ";

    private Relation mapRow(ResultSet rs) throws SQLException {
        Relation r = new Relation();
        r.setId(rs.getInt("id"));
        r.setSpeciesAId(rs.getInt("species_a_id"));
        r.setSpeciesBId(rs.getInt("species_b_id"));
        r.setRelType(rs.getString("rel_type"));
        r.setNote(rs.getString("note"));
        r.setACode(rs.getString("a_code"));
        r.setAZh(rs.getString("a_zh"));
        r.setBCode(rs.getString("b_code"));
        r.setBZh(rs.getString("b_zh"));
        return r;
    }

    public List<Relation> findAll() {
        String sql = BASE_SQL + "ORDER BY r.id";
        List<Relation> list = new ArrayList<Relation>();
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql);
            rs = ps.executeQuery();
            while (rs.next()) {
                list.add(mapRow(rs));
            }
            return list;
        } catch (SQLException e) {
            throw new RuntimeException("查询生态关系失败", e);
        } finally {
            DBUtil.close(conn, ps, rs);
        }
    }

    public List<Relation> findBySpeciesId(int speciesId) {
        String sql = BASE_SQL + "WHERE r.species_a_id = ? OR r.species_b_id = ? ORDER BY r.id";
        List<Relation> list = new ArrayList<Relation>();
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, speciesId);
            ps.setInt(2, speciesId);
            rs = ps.executeQuery();
            while (rs.next()) {
                list.add(mapRow(rs));
            }
            return list;
        } catch (SQLException e) {
            throw new RuntimeException("查询生态关系失败", e);
        } finally {
            DBUtil.close(conn, ps, rs);
        }
    }
}
