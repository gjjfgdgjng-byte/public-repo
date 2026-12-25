package com.qijing.service;

import com.qijing.entity.Species;
import com.qijing.util.Dict;

import java.util.ArrayList;
import java.util.Collections;
import java.util.Comparator;
import java.util.List;
import java.util.Map;

/**
 * 识物向导业务类：按勾选特征对物种加权打分，返回相似度排序结果。
 * 权重：类群 12、地区 10、体型 12、体色 20、栖息环境 16、识别特征 30。
 */
public class GuideService {

    public List<GuideMatch> match(GuideQuery q, List<Species> all, Map<String, String> provinces) {
        List<GuideMatch> list = new ArrayList<GuideMatch>();
        if (q == null || q.conditionCount() == 0) {
            return list;
        }
        for (Species s : all) {
            GuideMatch m = new GuideMatch();
            m.setSpecies(s);
            int score = 0;
            int weightSum = 0;

            if (!q.getGroup().isEmpty() && !"全部".equals(q.getGroup())) {
                weightSum += Dict.W_GROUP;
                if (q.getGroup().equals(s.getClassName())) {
                    score += Dict.W_GROUP;
                    m.getHits().add("类群：" + s.getClassName());
                } else {
                    m.getMisses().add("类群：属于" + s.getClassName());
                }
            }
            if (!q.getRegion().isEmpty() && !"全部".equals(q.getRegion())) {
                weightSum += Dict.W_REGION;
                String pname = provinces.get(q.getRegion());
                if (pname == null) {
                    pname = q.getRegion();
                }
                if (s.getProvinceCodes().contains(q.getRegion())) {
                    score += Dict.W_REGION;
                    m.getHits().add("分布：" + pname);
                } else {
                    String dist = s.getProvinceNames().isEmpty() ? "未知" : s.getProvinceNames().get(0)
                            + (s.getProvinceNames().size() > 1 ? "等地" : "");
                    m.getMisses().add("分布：" + dist);
                }
            }
            if (!q.getSize().isEmpty() && !"全部".equals(q.getSize())) {
                weightSum += Dict.W_SIZE;
                if (q.getSize().equals(s.getSize())) {
                    score += Dict.W_SIZE;
                    m.getHits().add("体型：" + s.getSize());
                } else {
                    m.getMisses().add("体型：" + s.getSize());
                }
            }
            if (!q.getColors().isEmpty()) {
                weightSum += Dict.W_COLOR;
                String hit = firstHit(q.getColors(), s.getColors());
                if (hit != null) {
                    score += Dict.W_COLOR;
                    m.getHits().add("体色：" + hit);
                } else {
                    m.getMisses().add("体色：" + joinOr(s.getColors(), "较单一"));
                }
            }
            if (!q.getEnvs().isEmpty()) {
                weightSum += Dict.W_ENV;
                String hit = firstHit(q.getEnvs(), s.getEnvs());
                if (hit != null) {
                    score += Dict.W_ENV;
                    m.getHits().add("环境：" + hit);
                } else {
                    m.getMisses().add("环境：" + joinOr(s.getEnvs(), "未知"));
                }
            }
            if (!q.getFeatures().isEmpty()) {
                weightSum += Dict.W_FEATURE;
                String hit = firstHit(q.getFeatures(), s.getFeatures());
                if (hit != null) {
                    score += Dict.W_FEATURE;
                    m.getHits().add("特征：" + hit);
                } else {
                    m.getMisses().add("特征：不太符合");
                }
            }
            if (weightSum == 0) {
                continue;
            }
            m.setScore(score);
            m.setWeightSum(weightSum);
            m.setPct((int) Math.round(score * 100.0 / weightSum));
            list.add(m);
        }
        Collections.sort(list, new Comparator<GuideMatch>() {
            @Override
            public int compare(GuideMatch a, GuideMatch b) {
                if (b.getScore() != a.getScore()) {
                    return b.getScore() - a.getScore();
                }
                int pa = a.getSpecies().getPinyin() == null ? 0 : a.getSpecies().getPinyin().compareTo(
                        b.getSpecies().getPinyin() == null ? "" : b.getSpecies().getPinyin());
                if (pa != 0) {
                    return pa;
                }
                return a.getSpecies().getId() - b.getSpecies().getId();
            }
        });
        List<GuideMatch> result = new ArrayList<GuideMatch>();
        for (GuideMatch m : list) {
            if (m.getPct() >= 50) {
                result.add(m);
            }
        }
        return result;
    }

    private String firstHit(List<String> selected, List<String> owned) {
        for (String s : selected) {
            if (owned != null && owned.contains(s)) {
                return s;
            }
        }
        return null;
    }

    private String joinOr(List<String> list, String fallback) {
        if (list == null || list.isEmpty()) {
            return fallback;
        }
        StringBuilder sb = new StringBuilder();
        for (int i = 0; i < list.size(); i++) {
            if (i > 0) {
                sb.append(" / ");
            }
            sb.append(list.get(i));
        }
        return sb.toString();
    }
}