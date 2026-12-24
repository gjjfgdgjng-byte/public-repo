package com.qijing.dao;

import com.qijing.entity.Question;
import com.qijing.util.DBUtil;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

/**
 * 题库表 t_question 数据访问类。
 */
public class QuestionDao {

    private Question mapRow(ResultSet rs) throws SQLException {
        Question q = new Question();
        q.setId(rs.getInt("id"));
        q.setQtype(rs.getString("qtype"));
        q.setQuestion(rs.getString("question"));
        q.setOptionsJson(rs.getString("options"));
        q.setAnswer(rs.getInt("answer"));
        q.setExplainText(rs.getString("explain_text"));
        q.setSource(rs.getString("source"));
        q.setCreateTime(rs.getTimestamp("create_time"));
        q.parseOptions();
        return q;
    }

    /** 随机抽取 count 道题 */
    public List<Question> findRandom(int count) {
        String sql = "SELECT * FROM t_question ORDER BY RAND() LIMIT ?";
        List<Question> list = new ArrayList<Question>();
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, count);
            rs = ps.executeQuery();
            while (rs.next()) {
                list.add(mapRow(rs));
            }
            return list;
        } catch (SQLException e) {
            throw new RuntimeException("抽取题目失败", e);
        } finally {
            DBUtil.close(conn, ps, rs);
        }
    }

    public List<Question> findAll() {
        String sql = "SELECT * FROM t_question ORDER BY id";
        List<Question> list = new ArrayList<Question>();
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
            throw new RuntimeException("查询题库失败", e);
        } finally {
            DBUtil.close(conn, ps, rs);
        }
    }

    public int count() {
        String sql = "SELECT COUNT(*) FROM t_question";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql);
            rs = ps.executeQuery();
            return rs.next() ? rs.getInt(1) : 0;
        } catch (SQLException e) {
            throw new RuntimeException("统计题库失败", e);
        } finally {
            DBUtil.close(conn, ps, rs);
        }
    }
}
