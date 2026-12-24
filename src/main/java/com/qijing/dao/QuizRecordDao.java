package com.qijing.dao;

import com.qijing.entity.QuizRecord;
import com.qijing.util.DBUtil;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

/**
 * 答题记录表 t_quiz_record 数据访问类。
 */
public class QuizRecordDao {

    public int insert(QuizRecord r) {
        String sql = "INSERT INTO t_quiz_record (user_id, score, correct_count, total_count, detail) VALUES (?, ?, ?, ?, ?)";
        Connection conn = null;
        PreparedStatement ps = null;
        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, r.getUserId());
            ps.setInt(2, r.getScore());
            ps.setInt(3, r.getCorrectCount());
            ps.setInt(4, r.getTotalCount());
            ps.setString(5, r.getDetail());
            return ps.executeUpdate();
        } catch (SQLException e) {
            throw new RuntimeException("保存答题记录失败", e);
        } finally {
            DBUtil.close(conn, ps);
        }
    }

    public List<QuizRecord> findByUser(int userId, int limit) {
        String sql = "SELECT * FROM t_quiz_record WHERE user_id = ? ORDER BY id DESC LIMIT ?";
        List<QuizRecord> list = new ArrayList<QuizRecord>();
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, userId);
            ps.setInt(2, limit);
            rs = ps.executeQuery();
            while (rs.next()) {
                QuizRecord r = new QuizRecord();
                r.setId(rs.getInt("id"));
                r.setUserId(rs.getInt("user_id"));
                r.setScore(rs.getInt("score"));
                r.setCorrectCount(rs.getInt("correct_count"));
                r.setTotalCount(rs.getInt("total_count"));
                r.setDetail(rs.getString("detail"));
                r.setCreateTime(rs.getTimestamp("create_time"));
                list.add(r);
            }
            return list;
        } catch (SQLException e) {
            throw new RuntimeException("查询答题记录失败", e);
        } finally {
            DBUtil.close(conn, ps, rs);
        }
    }

    /** 删除属于指定用户的某条答题记录，返回受影响行数（0 表示记录不存在或不属于该用户） */
    public int deleteByIdAndUser(int id, int userId) {
        String sql = "DELETE FROM t_quiz_record WHERE id = ? AND user_id = ?";
        Connection conn = null;
        PreparedStatement ps = null;
        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, id);
            ps.setInt(2, userId);
            return ps.executeUpdate();
        } catch (SQLException e) {
            throw new RuntimeException("删除答题记录失败", e);
        } finally {
            DBUtil.close(conn, ps);
        }
    }

    public int bestScore(int userId) {
        String sql = "SELECT MAX(score) FROM t_quiz_record WHERE user_id = ?";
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
            throw new RuntimeException("查询最好成绩失败", e);
        } finally {
            DBUtil.close(conn, ps, rs);
        }
    }
}
