package com.qijing.dao;

import com.qijing.entity.Journal;
import com.qijing.util.DBUtil;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;

/**
 * 观察手账表 t_journal 数据访问类。
 */
public class JournalDao {

    private static final String BASE_SELECT =
            "SELECT j.*, s.code AS species_code, s.zh AS species_zh, p.name AS province_name " +
            "FROM t_journal j " +
            "LEFT JOIN t_species s ON s.id = j.species_id " +
            "LEFT JOIN t_province p ON p.code = j.province_code ";

    private Journal mapRow(ResultSet rs) throws SQLException {
        Journal j = new Journal();
        j.setId(rs.getInt("id"));
        j.setUserId(rs.getInt("user_id"));
        int sid = rs.getInt("species_id");
        j.setSpeciesId(rs.wasNull() ? null : sid);
        j.setObsDate(rs.getString("obs_date"));
        j.setProvinceCode(rs.getString("province_code"));
        j.setObsCount(rs.getInt("obs_count"));
        j.setWeather(rs.getString("weather"));
        j.setBehavior(rs.getString("behavior"));
        j.setNote(rs.getString("note"));
        j.setPhotoPath(rs.getString("photo_path"));
        j.setCreateTime(rs.getTimestamp("create_time"));
        j.setUpdateTime(rs.getTimestamp("update_time"));
        j.setSpeciesCode(rs.getString("species_code"));
        j.setSpeciesZh(rs.getString("species_zh"));
        j.setProvinceName(rs.getString("province_name"));
        return j;
    }

    public int insert(Journal j) {
        String sql = "INSERT INTO t_journal (user_id, species_id, obs_date, province_code, obs_count, weather, behavior, note, photo_path) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS);
            ps.setInt(1, j.getUserId());
            if (j.getSpeciesId() == null) {
                ps.setNull(2, java.sql.Types.INTEGER);
            } else {
                ps.setInt(2, j.getSpeciesId());
            }
            ps.setString(3, j.getObsDate());
            ps.setString(4, j.getProvinceCode());
            ps.setInt(5, j.getObsCount() == null ? 1 : j.getObsCount());
            ps.setString(6, j.getWeather());
            ps.setString(7, j.getBehavior());
            ps.setString(8, j.getNote());
            ps.setString(9, j.getPhotoPath());
            ps.executeUpdate();
            rs = ps.getGeneratedKeys();
            return rs.next() ? rs.getInt(1) : 0;
        } catch (SQLException e) {
            throw new RuntimeException("新增观察记录失败", e);
        } finally {
            DBUtil.close(conn, ps, rs);
        }
    }

    public int update(Journal j) {
        String sql = "UPDATE t_journal SET species_id = ?, obs_date = ?, province_code = ?, obs_count = ?, weather = ?, behavior = ?, note = ?, photo_path = ? WHERE id = ? AND user_id = ?";
        Connection conn = null;
        PreparedStatement ps = null;
        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql);
            if (j.getSpeciesId() == null) {
                ps.setNull(1, java.sql.Types.INTEGER);
            } else {
                ps.setInt(1, j.getSpeciesId());
            }
            ps.setString(2, j.getObsDate());
            ps.setString(3, j.getProvinceCode());
            ps.setInt(4, j.getObsCount() == null ? 1 : j.getObsCount());
            ps.setString(5, j.getWeather());
            ps.setString(6, j.getBehavior());
            ps.setString(7, j.getNote());
            ps.setString(8, j.getPhotoPath());
            ps.setInt(9, j.getId());
            ps.setInt(10, j.getUserId());
            return ps.executeUpdate();
        } catch (SQLException e) {
            throw new RuntimeException("更新观察记录失败", e);
        } finally {
            DBUtil.close(conn, ps);
        }
    }

    public int delete(int id, int userId) {
        String sql = "DELETE FROM t_journal WHERE id = ? AND user_id = ?";
        Connection conn = null;
        PreparedStatement ps = null;
        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, id);
            ps.setInt(2, userId);
            return ps.executeUpdate();
        } catch (SQLException e) {
            throw new RuntimeException("删除观察记录失败", e);
        } finally {
            DBUtil.close(conn, ps);
        }
    }

    public Journal findById(int id, int userId) {
        String sql = BASE_SELECT + "WHERE j.id = ? AND j.user_id = ?";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, id);
            ps.setInt(2, userId);
            rs = ps.executeQuery();
            return rs.next() ? mapRow(rs) : null;
        } catch (SQLException e) {
            throw new RuntimeException("查询观察记录失败", e);
        } finally {
            DBUtil.close(conn, ps, rs);
        }
    }

    /** 按用户查询观察记录，可按地区筛选、按关键词（物种名、行为、天气、笔记、地区）检索 */
    public List<Journal> findByUser(int userId, String keyword, String provinceCode) {
        StringBuilder sql = new StringBuilder(BASE_SELECT).append(" WHERE j.user_id = ? ");
        List<Object> params = new ArrayList<Object>();
        params.add(userId);
        if (provinceCode != null && !provinceCode.isEmpty() && !"全部".equals(provinceCode)) {
            sql.append(" AND j.province_code = ? ");
            params.add(provinceCode);
        }
        if (keyword != null && !keyword.trim().isEmpty()) {
            String like = "%" + keyword.trim() + "%";
            sql.append(" AND (s.zh LIKE ? OR j.behavior LIKE ? OR j.weather LIKE ? OR j.note LIKE ? OR p.name LIKE ?) ");
            for (int i = 0; i < 5; i++) {
                params.add(like);
            }
        }
        sql.append(" ORDER BY j.obs_date DESC, j.id DESC ");
        List<Journal> list = new ArrayList<Journal>();
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql.toString());
            for (int i = 0; i < params.size(); i++) {
                ps.setObject(i + 1, params.get(i));
            }
            rs = ps.executeQuery();
            while (rs.next()) {
                list.add(mapRow(rs));
            }
            return list;
        } catch (SQLException e) {
            throw new RuntimeException("查询观察手账失败", e);
        } finally {
            DBUtil.close(conn, ps, rs);
        }
    }
}
