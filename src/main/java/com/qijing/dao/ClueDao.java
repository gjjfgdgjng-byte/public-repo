package com.qijing.dao;

import com.qijing.entity.Clue;
import com.qijing.util.DBUtil;
import com.qijing.util.JsonUtil;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.sql.Types;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * 用户动物线索表 t_clue 数据访问类。
 */
public class ClueDao {

    private static final String BASE_SELECT =
            "SELECT c.*, u.username AS username, u.nickname AS nickname, u.email AS user_email, " +
            "p.name AS province_name, s.zh AS result_species_zh, s.code AS result_species_code, " +
            "s.image AS result_species_image, COALESCE(hu.nickname, hu.username) AS handler_name " +
            "FROM t_clue c " +
            "LEFT JOIN t_user u ON u.id = c.user_id " +
            "LEFT JOIN t_province p ON p.code = c.province_code " +
            "LEFT JOIN t_species s ON s.id = c.result_species_id " +
            "LEFT JOIN t_user hu ON hu.id = c.handled_by ";

    private Clue mapRow(ResultSet rs) throws SQLException {
        Clue c = new Clue();
        c.setId(rs.getInt("id"));
        c.setUserId(rs.getInt("user_id"));
        c.setTitle(rs.getString("title"));
        c.setPhotoPath(rs.getString("photo_path"));
        c.setProvinceCode(rs.getString("province_code"));
        c.setLocation(rs.getString("location"));
        c.setObsDate(rs.getString("obs_date"));
        c.setHabitat(rs.getString("habitat"));
        c.setBodySize(rs.getString("body_size"));
        c.setAnimalGroup(rs.getString("animal_group"));
        c.setColors(JsonUtil.parseStringList(rs.getString("colors")));
        c.setFeatures(JsonUtil.parseStringList(rs.getString("features")));
        c.setDescription(rs.getString("description"));
        c.setContact(rs.getString("contact"));
        c.setStatus(rs.getString("status"));
        c.setAdminReply(rs.getString("admin_reply"));
        int resultId = rs.getInt("result_species_id");
        c.setResultSpeciesId(rs.wasNull() ? null : resultId);
        int handlerId = rs.getInt("handled_by");
        c.setHandledBy(rs.wasNull() ? null : handlerId);
        c.setHandleTime(rs.getTimestamp("handle_time"));
        c.setCreateTime(rs.getTimestamp("create_time"));
        c.setUpdateTime(rs.getTimestamp("update_time"));
        c.setUsername(rs.getString("username"));
        c.setNickname(rs.getString("nickname"));
        c.setUserEmail(rs.getString("user_email"));
        c.setProvinceName(rs.getString("province_name"));
        c.setResultSpeciesZh(rs.getString("result_species_zh"));
        c.setResultSpeciesCode(rs.getString("result_species_code"));
        c.setResultSpeciesImage(rs.getString("result_species_image"));
        c.setHandlerName(rs.getString("handler_name"));
        return c;
    }

    public int insert(Clue c) {
        String sql = "INSERT INTO t_clue (user_id, title, photo_path, province_code, location, obs_date, " +
                "habitat, body_size, animal_group, colors, features, description, contact, status) " +
                "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 'pending')";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS);
            ps.setInt(1, c.getUserId());
            ps.setString(2, c.getTitle());
            ps.setString(3, c.getPhotoPath());
            if (c.getProvinceCode() == null || c.getProvinceCode().isEmpty()) {
                ps.setNull(4, Types.VARCHAR);
            } else {
                ps.setString(4, c.getProvinceCode());
            }
            ps.setString(5, c.getLocation());
            if (c.getObsDate() == null || c.getObsDate().isEmpty()) {
                ps.setNull(6, Types.DATE);
            } else {
                ps.setString(6, c.getObsDate());
            }
            ps.setString(7, c.getHabitat());
            ps.setString(8, c.getBodySize());
            ps.setString(9, c.getAnimalGroup());
            ps.setString(10, JsonUtil.toJson(c.getColors()));
            ps.setString(11, JsonUtil.toJson(c.getFeatures()));
            ps.setString(12, c.getDescription());
            ps.setString(13, c.getContact());
            ps.executeUpdate();
            rs = ps.getGeneratedKeys();
            return rs.next() ? rs.getInt(1) : 0;
        } catch (SQLException e) {
            throw new RuntimeException("提交动物线索失败", e);
        } finally {
            DBUtil.close(conn, ps, rs);
        }
    }

    public Clue findById(int id) {
        String sql = BASE_SELECT + "WHERE c.id = ?";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, id);
            rs = ps.executeQuery();
            return rs.next() ? mapRow(rs) : null;
        } catch (SQLException e) {
            throw new RuntimeException("查询动物线索失败", e);
        } finally {
            DBUtil.close(conn, ps, rs);
        }
    }

    public List<Clue> findByUser(int userId) {
        String sql = BASE_SELECT + "WHERE c.user_id = ? ORDER BY c.create_time DESC, c.id DESC";
        List<Clue> list = new ArrayList<Clue>();
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, userId);
            rs = ps.executeQuery();
            while (rs.next()) {
                list.add(mapRow(rs));
            }
            return list;
        } catch (SQLException e) {
            throw new RuntimeException("查询我的动物线索失败", e);
        } finally {
            DBUtil.close(conn, ps, rs);
        }
    }

    /**
     * 后台线索列表：可按状态、关键词筛选；待处理的排在前面。
     */
    public List<Clue> search(String keyword, String status) {
        StringBuilder sql = new StringBuilder(BASE_SELECT).append("WHERE 1 = 1 ");
        List<Object> params = new ArrayList<Object>();
        if (status != null && !status.trim().isEmpty() && !"all".equals(status)) {
            sql.append(" AND c.status = ? ");
            params.add(status.trim());
        }
        if (keyword != null && !keyword.trim().isEmpty()) {
            String like = "%" + keyword.trim() + "%";
            sql.append(" AND (c.title LIKE ? OR c.description LIKE ? OR c.location LIKE ? OR c.contact LIKE ? " +
                    "OR u.username LIKE ? OR u.nickname LIKE ? OR p.name LIKE ?) ");
            for (int i = 0; i < 7; i++) {
                params.add(like);
            }
        }
        sql.append(" ORDER BY CASE c.status WHEN 'pending' THEN 0 WHEN 'processing' THEN 1 " +
                "WHEN 'resolved' THEN 2 ELSE 3 END, c.create_time DESC, c.id DESC ");
        List<Clue> list = new ArrayList<Clue>();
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
            throw new RuntimeException("查询线索列表失败", e);
        } finally {
            DBUtil.close(conn, ps, rs);
        }
    }

    public int handle(int id, String status, Integer resultSpeciesId, String adminReply, int handledBy) {
        String sql = "UPDATE t_clue SET status = ?, result_species_id = ?, admin_reply = ?, " +
                "handled_by = ?, handle_time = NOW() WHERE id = ?";
        Connection conn = null;
        PreparedStatement ps = null;
        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setString(1, status);
            if (resultSpeciesId == null) {
                ps.setNull(2, Types.INTEGER);
            } else {
                ps.setInt(2, resultSpeciesId);
            }
            ps.setString(3, adminReply);
            ps.setInt(4, handledBy);
            ps.setInt(5, id);
            return ps.executeUpdate();
        } catch (SQLException e) {
            throw new RuntimeException("处理动物线索失败", e);
        } finally {
            DBUtil.close(conn, ps);
        }
    }

    public int countAll() {
        return countBySql("SELECT COUNT(*) FROM t_clue");
    }

    public Map<String, Integer> countByStatus() {
        Map<String, Integer> map = new LinkedHashMap<String, Integer>();
        map.put("pending", 0);
        map.put("processing", 0);
        map.put("resolved", 0);
        map.put("rejected", 0);
        String sql = "SELECT status, COUNT(*) AS cnt FROM t_clue GROUP BY status";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql);
            rs = ps.executeQuery();
            while (rs.next()) {
                map.put(rs.getString("status"), rs.getInt("cnt"));
            }
            return map;
        } catch (SQLException e) {
            throw new RuntimeException("统计线索状态失败", e);
        } finally {
            DBUtil.close(conn, ps, rs);
        }
    }

    private int countBySql(String sql) {
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql);
            rs = ps.executeQuery();
            return rs.next() ? rs.getInt(1) : 0;
        } catch (SQLException e) {
            throw new RuntimeException("统计线索数量失败", e);
        } finally {
            DBUtil.close(conn, ps, rs);
        }
    }
}
