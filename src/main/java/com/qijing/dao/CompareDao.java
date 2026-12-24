package com.qijing.dao;

import com.qijing.util.DBUtil;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

/**
 * 对比清单表 t_compare_item 数据访问类。
 */
public class CompareDao {

    public List<Integer> findSpeciesIdsByUser(int userId) {
        String sql = "SELECT species_id FROM t_compare_item WHERE user_id = ? ORDER BY id";
        List<Integer> ids = new ArrayList<Integer>();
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
            throw new RuntimeException("查询对比清单失败", e);
        } finally {
            DBUtil.close(conn, ps, rs);
        }
    }

    public void insert(int userId, int speciesId) {
        String sql = "INSERT IGNORE INTO t_compare_item (user_id, species_id) VALUES (?, ?)";
        Connection conn = null;
        PreparedStatement ps = null;
        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, userId);
            ps.setInt(2, speciesId);
            ps.executeUpdate();
        } catch (SQLException e) {
            throw new RuntimeException("加入对比失败", e);
        } finally {
            DBUtil.close(conn, ps);
        }
    }

    public void delete(int userId, int speciesId) {
        String sql = "DELETE FROM t_compare_item WHERE user_id = ? AND species_id = ?";
        Connection conn = null;
        PreparedStatement ps = null;
        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, userId);
            ps.setInt(2, speciesId);
            ps.executeUpdate();
        } catch (SQLException e) {
            throw new RuntimeException("移出对比失败", e);
        } finally {
            DBUtil.close(conn, ps);
        }
    }

    public void deleteAll(int userId) {
        String sql = "DELETE FROM t_compare_item WHERE user_id = ?";
        Connection conn = null;
        PreparedStatement ps = null;
        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, userId);
            ps.executeUpdate();
        } catch (SQLException e) {
            throw new RuntimeException("清空对比失败", e);
        } finally {
            DBUtil.close(conn, ps);
        }
    }
}
