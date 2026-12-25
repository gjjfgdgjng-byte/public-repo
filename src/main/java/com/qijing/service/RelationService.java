package com.qijing.service;

import com.qijing.dao.RelationDao;
import com.qijing.entity.Relation;
import com.qijing.entity.Species;

import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;

/**
 * 生态关系业务类：物种详情关系列表与关系图谱数据。
 */
public class RelationService {

    private final RelationDao relationDao = new RelationDao();

    public List<Relation> listAll() {
        return relationDao.findAll();
    }

    public List<Relation> listBySpeciesId(int speciesId) {
        return relationDao.findBySpeciesId(speciesId);
    }

    /**
     * 构建关系图谱数据：以 center 为中心，返回选中的关系类型下与中心直接相连的节点和连线。
     */
    public Map<String, Object> graphData(String centerCode, Set<String> types, List<Species> all, List<Relation> relations) {
        Map<String, Species> byCode = new LinkedHashMap<String, Species>();
        for (Species s : all) {
            byCode.put(s.getCode(), s);
        }
        Species center = byCode.get(centerCode);
        Set<String> nodeCodes = new LinkedHashSet<String>();
        List<Map<String, Object>> edges = new ArrayList<Map<String, Object>>();
        List<Relation> centerRelations = new ArrayList<Relation>();
        if (center != null) {
            nodeCodes.add(center.getCode());
            for (Relation r : relations) {
                boolean touches = center.getCode().equals(r.getACode()) || center.getCode().equals(r.getBCode());
                if (!touches) {
                    continue;
                }
                centerRelations.add(r);
                if (types != null && !types.contains(r.getRelType())) {
                    continue;
                }
                String other = center.getCode().equals(r.getACode()) ? r.getBCode() : r.getACode();
                nodeCodes.add(other);
                Map<String, Object> e = new LinkedHashMap<String, Object>();
                e.put("a", r.getACode());
                e.put("b", r.getBCode());
                e.put("type", r.getRelType());
                e.put("note", r.getNote());
                edges.add(e);
            }
        }
        List<Map<String, Object>> nodes = new ArrayList<Map<String, Object>>();
        for (String code : nodeCodes) {
            Species s = byCode.get(code);
            if (s == null) {
                continue;
            }
            Map<String, Object> n = new LinkedHashMap<String, Object>();
            n.put("id", s.getCode());
            n.put("zh", s.getZh());
            n.put("image", s.getImage());
            n.put("center", s.getCode().equals(centerCode));
            nodes.add(n);
        }
        Map<String, Object> result = new LinkedHashMap<String, Object>();
        result.put("center", centerCode);
        result.put("nodes", nodes);
        result.put("edges", edges);
        result.put("centerRelations", centerRelations);
        return result;
    }
}