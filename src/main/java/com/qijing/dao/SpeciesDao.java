package com.qijing.dao;

import com.qijing.entity.Species;
import com.qijing.util.DBUtil;
import com.qijing.util.JsonUtil;
import com.qijing.util.PageBean;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * 物种档案表 t_species 数据访问类：条件查询、分页、搜索，以及分布省区、标签、相似物种的装配。
 */
public class SpeciesDao {

    private Species mapRow(ResultSet rs) throws SQLException {
        Species s = new Species();
        s.setId(rs.getInt("id"));
        s.setCode(rs.getString("code"));
        s.setZh(rs.getString("zh"));
        s.setEn(rs.getString("en"));
        s.setLatin(rs.getString("latin"));
        s.setPinyin(rs.getString("pinyin"));
        s.setAliases(JsonUtil.parseStringList(rs.getString("aliases")));
        s.setClassName(rs.getString("class_name"));
        s.setOrderName(rs.getString("order_name"));
        s.setFamily(rs.getString("family"));
        s.setSize(rs.getString("size"));
        s.setProtection(rs.getString("protection"));
        s.setIucn(rs.getString("iucn"));
        s.setDietType(rs.getString("diet_type"));
        s.setIntro(rs.getString("intro"));
        s.setBodyLen(rs.getString("body_len"));
        s.setBodyWeight(rs.getString("body_weight"));
        s.setBodyExtra(rs.getString("body_extra"));
        s.setBodyLife(rs.getString("body_life"));
        s.setAppearance(JsonUtil.parseStringList(rs.getString("appearance")));
        s.setHabitat(rs.getString("habitat"));
        s.setDiet(rs.getString("diet"));
        s.setActivity(rs.getString("activity"));
        s.setThreats(JsonUtil.parseStringList(rs.getString("threats")));
        s.setMeasures(JsonUtil.parseStringList(rs.getString("measures")));
        s.setFacts(JsonUtil.parseStringList(rs.getString("facts")));
        s.setRefs(JsonUtil.parseStringList(rs.getString("refs")));
        s.setTimeline(JsonUtil.parseList(rs.getString("timeline"), Species.TimelineItem.class));
        s.setImage(rs.getString("image"));
        return s;
    }

    public List<Species> findAll() {
        String sql = "SELECT * FROM t_species ORDER BY id";
        List<Species> list = new ArrayList<Species>();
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
            attach(list);
            return list;
        } catch (SQLException e) {
            throw new RuntimeException("查询物种列表失败", e);
        } finally {
            DBUtil.close(conn, ps, rs);
        }
    }

    public Species findById(int id) {
        String sql = "SELECT * FROM t_species WHERE id = ?";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, id);
            rs = ps.executeQuery();
            if (!rs.next()) {
                return null;
            }
            List<Species> one = new ArrayList<Species>();
            one.add(mapRow(rs));
            attach(one);
            return one.get(0);
        } catch (SQLException e) {
            throw new RuntimeException("查询物种失败", e);
        } finally {
            DBUtil.close(conn, ps, rs);
        }
    }

    public Species findByCode(String code) {
        if (code == null || code.trim().isEmpty()) {
            return null;
        }
        String sql = "SELECT * FROM t_species WHERE code = ?";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setString(1, code.trim());
            rs = ps.executeQuery();
            if (!rs.next()) {
                return null;
            }
            List<Species> one = new ArrayList<Species>();
            one.add(mapRow(rs));
            attach(one);
            return one.get(0);
        } catch (SQLException e) {
            throw new RuntimeException("查询物种失败", e);
        } finally {
            DBUtil.close(conn, ps, rs);
        }
    }

    /** 按给定 id 顺序返回物种 */
    public List<Species> findByIds(List<Integer> ids) {
        List<Species> result = new ArrayList<Species>();
        if (ids == null || ids.isEmpty()) {
            return result;
        }
        StringBuilder sb = new StringBuilder("SELECT * FROM t_species WHERE id IN (");
        for (int i = 0; i < ids.size(); i++) {
            sb.append(i == 0 ? "?" : ",?");
        }
        sb.append(")");
        Map<Integer, Species> map = new HashMap<Integer, Species>();
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sb.toString());
            for (int i = 0; i < ids.size(); i++) {
                ps.setInt(i + 1, ids.get(i));
            }
            rs = ps.executeQuery();
            while (rs.next()) {
                Species sp = mapRow(rs);
                map.put(sp.getId(), sp);
            }
        } catch (SQLException e) {
            throw new RuntimeException("按 id 查询物种失败", e);
        } finally {
            DBUtil.close(conn, ps, rs);
        }
        List<Species> ordered = new ArrayList<Species>();
        for (Integer id : ids) {
            Species sp = map.get(id);
            if (sp != null) {
                ordered.add(sp);
            }
        }
        attach(ordered);
        return ordered;
    }

    /** 组装 WHERE 条件（图鉴筛选与搜索共用），返回带占位符的 SQL 片段 */
    private String buildWhere(String group, String provCode, String keyword, List<Object> params) {
        StringBuilder sb = new StringBuilder(" WHERE 1=1 ");
        if (group != null && !group.isEmpty() && !"全部".equals(group)) {
            sb.append(" AND s.class_name = ? ");
            params.add(group);
        }
        if (provCode != null && !provCode.isEmpty() && !"全部".equals(provCode)) {
            sb.append(" AND EXISTS (SELECT 1 FROM t_species_province spv WHERE spv.species_id = s.id AND spv.province_code = ?) ");
            params.add(provCode);
        }
        if (keyword != null && !keyword.trim().isEmpty()) {
            String like = "%" + keyword.trim() + "%";
            String lowerLike = "%" + keyword.trim().toLowerCase() + "%";
            sb.append(" AND ( s.zh LIKE ? OR s.en LIKE ? OR LOWER(s.latin) LIKE ? OR LOWER(s.pinyin) LIKE ? OR s.aliases LIKE ? ")
              .append(" OR s.class_name LIKE ? OR s.order_name LIKE ? OR s.family LIKE ? OR s.intro LIKE ? ")
              .append(" OR EXISTS (SELECT 1 FROM t_species_province spv2 JOIN t_province p2 ON p2.code = spv2.province_code ")
              .append(" WHERE spv2.species_id = s.id AND (p2.name LIKE ? OR p2.code LIKE ?)) ) ");
            params.add(like);
            params.add(like);
            params.add(lowerLike);
            params.add(lowerLike);
            params.add(like);
            params.add(like);
            params.add(like);
            params.add(like);
            params.add(like);
            params.add(like);
            params.add(like);
        }
        return sb.toString();
    }

    private String buildOrder(String sort) {
        if ("pinyin".equals(sort)) {
            return " ORDER BY s.pinyin ASC, s.id ASC ";
        }
        if ("prot".equals(sort)) {
            return " ORDER BY FIELD(s.protection, '国家一级', '国家二级'), s.pinyin ASC, s.id ASC ";
        }
        if ("iucn".equals(sort)) {
            return " ORDER BY FIELD(s.iucn, 'CR', 'EN', 'VU', 'NT', 'EW', 'DD'), s.pinyin ASC, s.id ASC ";
        }
        if ("prov".equals(sort)) {
            return " ORDER BY (SELECT COUNT(*) FROM t_species_province x WHERE x.species_id = s.id) DESC, s.pinyin ASC, s.id ASC ";
        }
        return " ORDER BY s.id ASC ";
    }

    /** 图鉴分页查询：动态 SQL + PreparedStatement + LIMIT */
    public PageBean<Species> findByCatalog(String group, String provCode, String keyword, String sort, int page, int pageSize) {
        List<Object> params = new ArrayList<Object>();
        String where = buildWhere(group, provCode, keyword, params);
        String order = buildOrder(sort);

        int total = 0;
        List<Integer> ids = new ArrayList<Integer>();
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement("SELECT COUNT(*) FROM t_species s " + where);
            bind(ps, params);
            rs = ps.executeQuery();
            if (rs.next()) {
                total = rs.getInt(1);
            }
            rs.close();
            ps.close();

            int totalPages = total <= 0 ? 1 : (total + pageSize - 1) / pageSize;
            if (page < 1) {
                page = 1;
            }
            if (page > totalPages) {
                page = totalPages;
            }
            int offset = (page - 1) * pageSize;

            ps = conn.prepareStatement("SELECT s.id FROM t_species s " + where + order + " LIMIT ?, ? ");
            int idx = bind(ps, params);
            ps.setInt(idx++, offset);
            ps.setInt(idx, pageSize);
            rs = ps.executeQuery();
            while (rs.next()) {
                ids.add(rs.getInt(1));
            }
        } catch (SQLException e) {
            throw new RuntimeException("图鉴条件查询失败", e);
        } finally {
            DBUtil.close(conn, ps, rs);
        }
        List<Species> list = findByIds(ids);
        PageBean<Species> pb = new PageBean<Species>(list, page, pageSize, total);
        return pb;
    }

    /** 关键词搜索（名称、别名、拼音、学名、类群、分布地区、简介） */
    public List<Species> search(String keyword) {
        List<Object> params = new ArrayList<Object>();
        String where = buildWhere(null, null, keyword, params);
        List<Integer> ids = new ArrayList<Integer>();
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement("SELECT s.id FROM t_species s " + where + " ORDER BY s.id ");
            bind(ps, params);
            rs = ps.executeQuery();
            while (rs.next()) {
                ids.add(rs.getInt(1));
            }
        } catch (SQLException e) {
            throw new RuntimeException("搜索物种失败", e);
        } finally {
            DBUtil.close(conn, ps, rs);
        }
        return findByIds(ids);
    }

    private int bind(PreparedStatement ps, List<Object> params) throws SQLException {
        int idx = 1;
        for (Object p : params) {
            ps.setObject(idx++, p);
        }
        return idx;
    }

    /** 批量装配分布省区、标签、相似物种与关系数量 */
    public void attach(List<Species> list) {
        if (list == null || list.isEmpty()) {
            return;
        }
        Map<Integer, Species> map = new LinkedHashMap<Integer, Species>();
        for (Species s : list) {
            map.put(s.getId(), s);
        }
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            String in = inClause(map.size());

            // 分布省区
            ps = conn.prepareStatement("SELECT spv.species_id, spv.province_code, p.name FROM t_species_province spv " +
                    "JOIN t_province p ON p.code = spv.province_code WHERE spv.species_id IN (" + in + ") ORDER BY spv.id");
            bindIds(ps, map.keySet());
            rs = ps.executeQuery();
            while (rs.next()) {
                Species s = map.get(rs.getInt("species_id"));
                if (s != null) {
                    s.getProvinceCodes().add(rs.getString("province_code"));
                    s.getProvinceNames().add(rs.getString("name"));
                }
            }
            rs.close();
            ps.close();

            // 体色 / 栖息环境 / 识别特征标签
            ps = conn.prepareStatement("SELECT species_id, tag_type, tag_name FROM t_species_tag WHERE species_id IN (" + in + ") ORDER BY id");
            bindIds(ps, map.keySet());
            rs = ps.executeQuery();
            while (rs.next()) {
                Species s = map.get(rs.getInt("species_id"));
                if (s == null) {
                    continue;
                }
                String type = rs.getString("tag_type");
                String name = rs.getString("tag_name");
                if ("color".equals(type)) {
                    s.getColors().add(name);
                } else if ("env".equals(type)) {
                    s.getEnvs().add(name);
                } else if ("feature".equals(type)) {
                    s.getFeatures().add(name);
                }
            }
            rs.close();
            ps.close();

            // 相似物种
            ps = conn.prepareStatement("SELECT ss.species_id, t.code, t.zh, t.latin, t.class_name, t.family, t.protection, t.iucn, t.image " +
                    "FROM t_similar_species ss JOIN t_species t ON t.id = ss.similar_species_id WHERE ss.species_id IN (" + in + ") ORDER BY ss.id");
            bindIds(ps, map.keySet());
            rs = ps.executeQuery();
            while (rs.next()) {
                Species s = map.get(rs.getInt("species_id"));
                if (s == null) {
                    continue;
                }
                Species sim = new Species();
                sim.setCode(rs.getString("code"));
                sim.setZh(rs.getString("zh"));
                sim.setLatin(rs.getString("latin"));
                sim.setClassName(rs.getString("class_name"));
                sim.setFamily(rs.getString("family"));
                sim.setProtection(rs.getString("protection"));
                sim.setIucn(rs.getString("iucn"));
                sim.setImage(rs.getString("image"));
                s.getSimilarCodes().add(sim.getCode());
                s.getSimilar().add(sim);
            }
            rs.close();
            ps.close();

            // 生态关系数量
            ps = conn.prepareStatement("SELECT species_a_id, species_b_id FROM t_relation WHERE species_a_id IN (" + in + ") OR species_b_id IN (" + in + ")");
            bindIds(ps, map.keySet());
            for (int i = 0; i < map.size(); i++) {
                ps.setInt(map.size() + i + 1, new ArrayList<Integer>(map.keySet()).get(i));
            }
            rs = ps.executeQuery();
            while (rs.next()) {
                Species a = map.get(rs.getInt("species_a_id"));
                Species b = map.get(rs.getInt("species_b_id"));
                if (a != null) {
                    a.setRelCount(a.getRelCount() + 1);
                }
                if (b != null && b != a) {
                    b.setRelCount(b.getRelCount() + 1);
                }
            }
        } catch (SQLException e) {
            throw new RuntimeException("装配物种关联数据失败", e);
        } finally {
            DBUtil.close(conn, ps, rs);
        }
    }

    /**
     * 后台编辑物种基础档案信息（不涉及 JSON 关联字段与图片上传）。
     */
    public int updateBasic(Species sp) {
        String sql = "UPDATE t_species SET zh = ?, en = ?, latin = ?, class_name = ?, order_name = ?, family = ?, " +
                "size = ?, protection = ?, iucn = ?, diet_type = ?, intro = ?, habitat = ?, diet = ?, activity = ?, image = ? " +
                "WHERE id = ?";
        Connection conn = null;
        PreparedStatement ps = null;
        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setString(1, sp.getZh());
            ps.setString(2, sp.getEn());
            ps.setString(3, sp.getLatin());
            ps.setString(4, sp.getClassName());
            ps.setString(5, sp.getOrderName());
            ps.setString(6, sp.getFamily());
            ps.setString(7, sp.getSize());
            ps.setString(8, sp.getProtection());
            ps.setString(9, sp.getIucn());
            ps.setString(10, sp.getDietType());
            ps.setString(11, sp.getIntro());
            ps.setString(12, sp.getHabitat());
            ps.setString(13, sp.getDiet());
            ps.setString(14, sp.getActivity());
            ps.setString(15, sp.getImage());
            ps.setInt(16, sp.getId());
            return ps.executeUpdate();
        } catch (SQLException e) {
            throw new RuntimeException("更新物种档案失败", e);
        } finally {
            DBUtil.close(conn, ps);
        }
    }

    private String inClause(int n) {
        StringBuilder sb = new StringBuilder();
        for (int i = 0; i < n; i++) {
            sb.append(i == 0 ? "?" : ",?");
        }
        return sb.toString();
    }

    private void bindIds(PreparedStatement ps, java.util.Collection<Integer> ids) throws SQLException {
        int i = 1;
        for (Integer id : ids) {
            ps.setInt(i++, id);
        }
    }
}
