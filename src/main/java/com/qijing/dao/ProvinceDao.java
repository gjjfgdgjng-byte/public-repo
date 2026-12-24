package com.qijing.dao;

import com.qijing.util.DBUtil;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.LinkedHashMap;
import java.util.Map;

/**
 * 省级行政区字典表 t_province 数据访问类（字典数据缓存在内存中）。
 */
public class ProvinceDao {

    private static volatile Map<String, String> cache;

    public Map<String, String> findAll() {
        Map<String, String> c = cache;
        if (c != null) {
            return c;
        }
        synchronized (ProvinceDao.class) {
            if (cache != null) {
                return cache;
            }
            Map<String, String> map = new LinkedHashMap<String, String>();
            String sql = "SELECT code, name FROM t_province ORDER BY code";
            Connection conn = null;
            PreparedStatement ps = null;
            ResultSet rs = null;
            try {
                conn = DBUtil.getConnection();
                ps = conn.prepareStatement(sql);
                rs = ps.executeQuery();
                while (rs.next()) {
                    map.put(rs.getString("code"), rs.getString("name"));
                }
            } catch (SQLException e) {
                throw new RuntimeException("查询省级行政区失败", e);
            } finally {
                DBUtil.close(conn, ps, rs);
            }
            cache = map;
            return map;
        }
    }

    public String getName(String code) {
        String n = findAll().get(code);
        return n == null ? code : n;
    }
}
