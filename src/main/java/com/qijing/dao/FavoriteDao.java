package com.qijing.dao;

import com.qijing.util.DBUtil;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.LinkedHashSet;
import java.util.Set;

/**
 * 收藏表 t_favorite 数据访问类。
 */
public class FavoriteDao {

    public Set<Integer> findSpeciesIdsByUser(int userId) {
        String sql = "SELECT species_id FROM t_favorite WHERE user_id = ? ORDER BY create_time DESC, id DESC";
        Set<Integer> ids = new LinkedHashSet<Integer>();
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, userId);
            rs = ps.executeQuery();
            while (rs.next()) {
                ids.add(rs.getInt(1));
            }
            return ids;
        } catch (SQLException e) {
            throw new RuntimeException("查询收藏失败", e);
        } finally {
            DBUtil.close(conn, ps, rs);
        }
    }

    public boolean exists(int userId, int speciesId) {
        String sql = "SELECT 1 FROM t_favorite WHERE user_id = ? AND species_id = ?";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, userId);
            ps.setInt(2, speciesId);
            rs = ps.executeQuery();
            return rs.next();
        } catch (SQLException e) {
            throw new RuntimeException("查询收藏状态失败", e);
        } finally {
            DBUtil.close(conn, ps, rs);
        }
    }

    public int insert(int userId, int speciesId) {
        String sql = "INSERT IGNORE INTO t_favorite (user_id, species_id) VALUES (?, ?)";
        Connection conn = null;
        PreparedStatement ps = null;
        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, userId);
            ps.setInt(2, speciesId);
            return ps.executeUpdate();
        } catch (SQLException e) {
            throw new RuntimeException("新增收藏失败", e);
        } finally {
            DBUtil.close(conn, ps);
        }
    }

    public int delete(int userId, int speciesId) {
        String sql = "DELETE FROM t_favorite WHERE user_id = ? AND species_id = ?";
        Connection conn = null;
        PreparedStatement ps = null;
        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, userId);
            ps.setInt(2, speciesId);
            return ps.executeUpdate();
        } catch (SQLException e) {
            throw new RuntimeException("取消收藏失败", e);
        } finally {
            DBUtil.close(conn, ps);
        }
    }

    public int countByUser(int userId) {
        String sql = "SELECT COUNT(*) FROM t_favorite WHERE user_id = ?";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, userId);
            rs = ps.executeQuery();
            return rs.next() ? rs.getInt(1) : 0;
        } catch (SQLException e) {
            throw new RuntimeException("统计收藏失败", e);
        } finally {
            DBUtil.close(conn, ps, rs);
        }
    }
}
