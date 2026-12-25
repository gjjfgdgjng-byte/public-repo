package com.qijing.service;

import com.qijing.dao.JournalDao;
import com.qijing.entity.Journal;

import java.util.HashSet;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;

/**
 * 观察手账业务类。
 */
public class JournalService {

    private final JournalDao journalDao = new JournalDao();

    public List<Journal> list(int userId, String keyword, String provinceCode) {
        return journalDao.findByUser(userId, keyword, provinceCode);
    }

    public Journal get(int id, int userId) {
        return journalDao.findById(id, userId);
    }

    public int add(Journal j) {
        return journalDao.insert(j);
    }

    public int update(Journal j) {
        return journalDao.update(j);
    }

    public int delete(int id, int userId) {
        return journalDao.delete(id, userId);
    }

    /** 手账统计：记录条数、物种种数、地区数、累计观察次数 */
    public Map<String, Object> stats(List<Journal> list) {
        Set<String> species = new HashSet<String>();
        Set<String> provs = new HashSet<String>();
        int totalCount = 0;
        for (Journal j : list) {
            if (j.getSpeciesZh() != null) {
                species.add(j.getSpeciesZh());
            }
            if (j.getProvinceName() != null) {
                provs.add(j.getProvinceName());
            }
            totalCount += j.getObsCount() == null ? 1 : j.getObsCount();
        }
        Map<String, Object> map = new LinkedHashMap<String, Object>();
        map.put("recordCount", list.size());
        map.put("speciesKinds", species.size());
        map.put("provinceKinds", provs.size());
        map.put("totalObs", totalCount);
        return map;
    }
}