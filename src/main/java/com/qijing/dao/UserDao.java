package com.qijing.dao;

import com.qijing.entity.User;
import com.qijing.util.DBUtil;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;

/**
 * 用户数据访问类：t_user 表的增查改。
 */
public class UserDao {

    private User mapRow(ResultSet rs) throws SQLException {
        User u = new User();
        u.setId(rs.getInt("id"));
        u.setUsername(rs.getString("username"));
        u.setPassword(rs.getString("password"));
        u.setSalt(rs.getString("salt"));
        u.setNickname(rs.getString("nickname"));
        u.setEmail(rs.getString("email"));
        u.setRole(rs.getString("role"));
        u.setStatus(rs.getInt("status"));
        u.setCreateTime(rs.getTimestamp("create_time"));
        return u;
    }

    private User mapRowWithCounts(ResultSet rs) throws SQLException {
        User u = mapRow(rs);
        u.setJournalCount(rs.getInt("journal_count"));
        u.setClueCount(rs.getInt("clue_count"));
        u.setFavCount(rs.getInt("fav_count"));
        return u;
    }

    public User findByUsername(String username) {
        String sql = "SELECT * FROM t_user WHERE username = ?";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setString(1, username);
            rs = ps.executeQuery();
            return rs.next() ? mapRow(rs) : null;
        } catch (SQLException e) {
            throw new RuntimeException("查询用户失败", e);
        } finally {
            DBUtil.close(conn, ps, rs);
        }
    }

    public User findById(int id) {
        String sql = "SELECT * FROM t_user WHERE id = ?";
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
            throw new RuntimeException("查询用户失败", e);
        } finally {
            DBUtil.close(conn, ps, rs);
        }
    }

    public int insert(User user) {
        String sql = "INSERT INTO t_user (username, password, salt, nickname, email, role, status) VALUES (?, ?, ?, ?, ?, ?, ?)";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS);
            ps.setString(1, user.getUsername());
            ps.setString(2, user.getPassword());
            ps.setString(3, user.getSalt());
            ps.setString(4, user.getNickname());
            ps.setString(5, user.getEmail());
            ps.setString(6, user.getRole());
            ps.setInt(7, user.getStatus());
            ps.executeUpdate();
            rs = ps.getGeneratedKeys();
            if (rs.next()) {
                user.setId(rs.getInt(1));
            }
            return user.getId() == null ? 0 : user.getId();
        } catch (SQLException e) {
            throw new RuntimeException("新增用户失败", e);
        } finally {
            DBUtil.close(conn, ps, rs);
        }
    }

    public int updatePassword(int userId, String password, String salt) {
        String sql = "UPDATE t_user SET password = ?, salt = ? WHERE id = ?";
        Connection conn = null;
        PreparedStatement ps = null;
        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setString(1, password);
            ps.setString(2, salt);
            ps.setInt(3, userId);
            return ps.executeUpdate();
        } catch (SQLException e) {
            throw new RuntimeException("修改密码失败", e);
        } finally {
            DBUtil.close(conn, ps);
        }
    }

    public int updateProfile(int userId, String nickname, String email) {
        String sql = "UPDATE t_user SET nickname = ?, email = ? WHERE id = ?";
        Connection conn = null;
        PreparedStatement ps = null;
        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setString(1, nickname);
            ps.setString(2, email);
            ps.setInt(3, userId);
            return ps.executeUpdate();
        } catch (SQLException e) {
            throw new RuntimeException("修改资料失败", e);
        } finally {
            DBUtil.close(conn, ps);
        }
    }

    public List<User> findAll() {
        String sql = "SELECT * FROM t_user ORDER BY id";
        List<User> list = new ArrayList<User>();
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
            throw new RuntimeException("查询用户列表失败", e);
        } finally {
            DBUtil.close(conn, ps, rs);
        }
    }

    /**
     * 后台用户列表：支持关键词（用户名/昵称/邮箱）与状态筛选，并附带手账、线索、收藏数量。
     */
    public List<User> search(String keyword, String status) {
        StringBuilder sql = new StringBuilder(
                "SELECT u.*, " +
                "(SELECT COUNT(*) FROM t_journal j WHERE j.user_id = u.id) AS journal_count, " +
                "(SELECT COUNT(*) FROM t_clue c WHERE c.user_id = u.id) AS clue_count, " +
                "(SELECT COUNT(*) FROM t_favorite f WHERE f.user_id = u.id) AS fav_count " +
                "FROM t_user u WHERE 1 = 1 ");
        List<Object> params = new ArrayList<Object>();
        if (status != null && !status.trim().isEmpty() && !"all".equals(status)) {
            sql.append(" AND u.status = ? ");
            params.add(Integer.parseInt(status.trim()));
        }
        if (keyword != null && !keyword.trim().isEmpty()) {
            String like = "%" + keyword.trim() + "%";
            sql.append(" AND (u.username LIKE ? OR u.nickname LIKE ? OR u.email LIKE ?) ");
            params.add(like);
            params.add(like);
            params.add(like);
        }
        sql.append(" ORDER BY CASE WHEN u.role = 'admin' THEN 0 ELSE 1 END, u.id DESC ");
        List<User> list = new ArrayList<User>();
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
                list.add(mapRowWithCounts(rs));
            }
            return list;
        } catch (SQLException e) {
            throw new RuntimeException("查询用户列表失败", e);
        } finally {
            DBUtil.close(conn, ps, rs);
        }
    }

    public int updateStatus(int userId, int status) {
        String sql = "UPDATE t_user SET status = ? WHERE id = ?";
        Connection conn = null;
        PreparedStatement ps = null;
        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, status);
            ps.setInt(2, userId);
            return ps.executeUpdate();
        } catch (SQLException e) {
            throw new RuntimeException("更新用户状态失败", e);
        } finally {
            DBUtil.close(conn, ps);
        }
    }

    public int countAll() {
        String sql = "SELECT COUNT(*) FROM t_user";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql);
            rs = ps.executeQuery();
            return rs.next() ? rs.getInt(1) : 0;
        } catch (SQLException e) {
            throw new RuntimeException("统计用户数量失败", e);
        } finally {
            DBUtil.close(conn, ps, rs);
        }
    }
}
