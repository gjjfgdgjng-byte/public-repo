package com.qijing.service;

import com.qijing.dao.ProvinceDao;
import com.qijing.dao.RelationDao;
import com.qijing.dao.SpeciesDao;
import com.qijing.entity.Species;
import com.qijing.util.Dict;
import com.qijing.util.PageBean;

import java.util.ArrayList;
import java.util.HashSet;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;

/**
 * 物种业务类：图鉴查询、详情、搜索、首页统计、地图计数、数据看板统计。
 */
public class SpeciesService {

    private final SpeciesDao speciesDao = new SpeciesDao();
    private final RelationDao relationDao = new RelationDao();
    private final ProvinceDao provinceDao = new ProvinceDao();

    public List<Species> listAll() {
        return speciesDao.findAll();
    }

    public Species getByCode(String code) {
        return speciesDao.findByCode(code);
    }

    public Species getById(int id) {
        return speciesDao.findById(id);
    }

    public PageBean<Species> catalog(String group, String prov, String q, String sort, int page, int pageSize) {
        String g = (group == null || group.isEmpty()) ? "全部" : group;
        String p = (prov == null || prov.isEmpty()) ? "全部" : prov;
        String s = (sort == null || sort.isEmpty()) ? "default" : sort;
        return speciesDao.findByCatalog(g, p, q, s, page, pageSize);
    }

    public List<Species> search(String keyword) {
        List<Species> list = speciesDao.search(keyword);
        return list;
    }

    /** 首页数据概览 */
    public Map<String, Object> homeStats() {
        List<Species> all = listAll();
        int first = 0;
        int second = 0;
        Set<String> covered = new HashSet<String>();
        for (Species s : all) {
            if ("国家一级".equals(s.getProtection())) {
                first++;
            } else if ("国家二级".equals(s.getProtection())) {
                second++;
            }
            covered.addAll(s.getProvinceCodes());
        }
        Map<String, Object> map = new LinkedHashMap<String, Object>();
        map.put("speciesCount", all.size());
        map.put("firstCount", first);
        map.put("secondCount", second);
        map.put("provinceCovered", covered.size());
        map.put("relationCount", relationDao.findAll().size());
        map.put("groupCount", Dict.GROUPS.size());
        return map;
    }

    /** 物种详情页需要的上一个 / 下一个物种（按 id 顺序循环） */
    public Species[] prevNext(List<Species> all, int index) {
        Species prev = all.get((index - 1 + all.size()) % all.size());
        Species next = all.get((index + 1) % all.size());
        return new Species[]{prev, next};
    }

    /** 地图各省份收录物种数量（可按类群筛选） */
    public Map<String, Integer> mapCounts(List<Species> all, String group) {
        Map<String, Integer> counts = new LinkedHashMap<String, Integer>();
        for (String code : provinceDao.findAll().keySet()) {
            counts.put(code, 0);
        }
        for (Species s : all) {
            if (group != null && !group.isEmpty() && !"全部".equals(group) && !group.equals(s.getClassName())) {
                continue;
            }
            for (String code : s.getProvinceCodes()) {
                Integer old = counts.get(code);
                if (old != null) {
                    counts.put(code, old + 1);
                }
            }
        }
        return counts;
    }

    /** 数据看板：按类群 / 保护级别 / IUCN 等级筛选后统计 */
    public DashboardData dashboard(String group, String prot, String iucn) {
        List<Species> all = listAll();
        List<Species> filtered = new ArrayList<Species>();
        for (Species s : all) {
            if (notAll(group) && !group.equals(s.getClassName())) {
                continue;
            }
            if (notAll(prot) && !prot.equals(s.getProtection())) {
                continue;
            }
            if (notAll(iucn) && !iucn.equals(s.getIucn())) {
                continue;
            }
            filtered.add(s);
        }
        DashboardData data = new DashboardData();
        data.setTotal(filtered.size());

        // 类群占比
        String[] palette = {"#2c6a4e", "#4d8b6c", "#8fbf9f", "#d3a043", "#bf5a3c", "#3f6f9e", "#7a5ea8"};
        Map<String, Integer> groupMap = new LinkedHashMap<String, Integer>();
        for (String g : Dict.GROUPS) {
            groupMap.put(g, 0);
        }
        for (Species s : filtered) {
            Integer n = groupMap.get(s.getClassName());
            if (n != null) {
                groupMap.put(s.getClassName(), n + 1);
            }
        }
        List<DashboardData.Item> groupItems = new ArrayList<DashboardData.Item>();
        StringBuilder gStyle = new StringBuilder("background: conic-gradient(");
        double acc = 0;
        int ci = 0;
        for (Map.Entry<String, Integer> e : groupMap.entrySet()) {
            if (e.getValue() == 0) {
                continue;
            }
            int pct = filtered.isEmpty() ? 0 : (int) Math.round(e.getValue() * 100.0 / filtered.size());
            String color = palette[ci % palette.length];
            groupItems.add(new DashboardData.Item(e.getKey(), e.getValue(), pct, color));
            int end = (int) Math.round((acc + e.getValue() * 100.0 / Math.max(1, filtered.size())));
            if (ci > 0) {
                gStyle.append(", ");
            }
            gStyle.append(color).append(" ").append((int) acc).append("% ").append(Math.min(100, end)).append("%");
            acc = end;
            ci++;
        }
        if (ci == 0) {
            gStyle.append("#e6ede2 0% 100%");
        }
        gStyle.append(")");
        data.setGroupItems(groupItems);
        data.setGroupDonutStyle(gStyle.toString());

        // IUCN 等级分布
        Map<String, Integer> iucnMap = new LinkedHashMap<String, Integer>();
        for (String k : Dict.IUCN_META.keySet()) {
            iucnMap.put(k, 0);
        }
        for (Species s : filtered) {
            Integer n = iucnMap.get(s.getIucn());
            if (n != null) {
                iucnMap.put(s.getIucn(), n + 1);
            }
        }
        List<DashboardData.Item> iucnItems = new ArrayList<DashboardData.Item>();
        StringBuilder iStyle = new StringBuilder("background: conic-gradient(");
        acc = 0;
        ci = 0;
        for (Map.Entry<String, Integer> e : iucnMap.entrySet()) {
            if (e.getValue() == 0) {
                continue;
            }
            Map<String, String> meta = Dict.IUCN_META.get(e.getKey());
            int pct = filtered.isEmpty() ? 0 : (int) Math.round(e.getValue() * 100.0 / filtered.size());
            iucnItems.add(new DashboardData.Item(e.getKey() + " · " + meta.get("label"), e.getValue(), pct, meta.get("color")));
            int end = (int) Math.round((acc + e.getValue() * 100.0 / Math.max(1, filtered.size())));
            if (ci > 0) {
                iStyle.append(", ");
            }
            iStyle.append(meta.get("color")).append(" ").append((int) acc).append("% ").append(Math.min(100, end)).append("%");
            acc = end;
            ci++;
        }
        if (ci == 0) {
            iStyle.append("#e6ede2 0% 100%");
        }
        iStyle.append(")");
        data.setIucnItems(iucnItems);
        data.setIucnDonutStyle(iStyle.toString());

        // 地区排行（前 12）
        Map<String, Integer> provMap = new LinkedHashMap<String, Integer>();
        for (String code : provinceDao.findAll().keySet()) {
            provMap.put(code, 0);
        }
        for (Species s : filtered) {
            for (String code : s.getProvinceCodes()) {
                Integer n = provMap.get(code);
                if (n != null) {
                    provMap.put(code, n + 1);
                }
            }
        }
        List<Map.Entry<String, Integer>> entries = new ArrayList<Map.Entry<String, Integer>>(provMap.entrySet());
        entries.sort((a, b) -> b.getValue() - a.getValue() == 0 ? a.getKey().compareTo(b.getKey()) : b.getValue() - a.getValue());
        int maxProv = entries.isEmpty() ? 1 : Math.max(1, entries.get(0).getValue());
        List<DashboardData.Item> provItems = new ArrayList<DashboardData.Item>();
        for (int i = 0; i < Math.min(12, entries.size()); i++) {
            Map.Entry<String, Integer> e = entries.get(i);
            int pct = (int) Math.round(e.getValue() * 100.0 / maxProv);
            provItems.add(new DashboardData.Item(provinceDao.getName(e.getKey()), e.getValue(), pct, "#2c6a4e"));
        }
        data.setProvItems(provItems);

        // 食性分布
        Map<String, Integer> dietMap = new LinkedHashMap<String, Integer>();
        for (String d : Dict.DIET_TYPES) {
            dietMap.put(d, 0);
        }
        for (Species s : filtered) {
            Integer n = dietMap.get(s.getDietType());
            if (n != null) {
                dietMap.put(s.getDietType(), n + 1);
            }
        }
        String[] dietColors = {"#4d8b6c", "#bf5a3c", "#d3a043", "#3f6f9e"};
        List<DashboardData.Item> dietItems = new ArrayList<DashboardData.Item>();
        StringBuilder dStyle = new StringBuilder("background: conic-gradient(");
        acc = 0;
        ci = 0;
        for (Map.Entry<String, Integer> e : dietMap.entrySet()) {
            if (e.getValue() == 0) {
                continue;
            }
            String color = dietColors[ci % dietColors.length];
            int pct = filtered.isEmpty() ? 0 : (int) Math.round(e.getValue() * 100.0 / filtered.size());
            dietItems.add(new DashboardData.Item(e.getKey(), e.getValue(), pct, color));
            int end = (int) Math.round((acc + e.getValue() * 100.0 / Math.max(1, filtered.size())));
            if (ci > 0) {
                dStyle.append(", ");
            }
            dStyle.append(color).append(" ").append((int) acc).append("% ").append(Math.min(100, end)).append("%");
            acc = end;
            ci++;
        }
        if (ci == 0) {
            dStyle.append("#e6ede2 0% 100%");
        }
        dStyle.append(")");
        data.setDietItems(dietItems);
        data.setDietDonutStyle(dStyle.toString());
        return data;
    }

    private boolean notAll(String v) {
        return v != null && !v.isEmpty() && !"全部".equals(v);
    }
}