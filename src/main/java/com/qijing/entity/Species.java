package com.qijing.entity;

import java.util.ArrayList;
import java.util.Date;
import java.util.List;

/**
 * 物种档案实体类，对应表 t_species 及关联的分布省区、标签、相似物种。
 */
public class Species {

    private Integer id;
    private String code;
    private String zh;
    private String en;
    private String latin;
    private String pinyin;
    private List<String> aliases = new ArrayList<String>();
    private String className;
    private String orderName;
    private String family;
    private String size;
    private String protection;
    private String iucn;
    private String dietType;
    private String intro;
    private String bodyLen;
    private String bodyWeight;
    private String bodyExtra;
    private String bodyLife;
    private List<String> appearance = new ArrayList<String>();
    private String habitat;
    private String diet;
    private String activity;
    private List<String> threats = new ArrayList<String>();
    private List<String> measures = new ArrayList<String>();
    private List<String> facts = new ArrayList<String>();
    private List<String> refs = new ArrayList<String>();
    private List<TimelineItem> timeline = new ArrayList<TimelineItem>();
    private String image;

    /** 关联数据 */
    private List<String> provinceCodes = new ArrayList<String>();
    private List<String> provinceNames = new ArrayList<String>();
    private List<String> colors = new ArrayList<String>();
    private List<String> envs = new ArrayList<String>();
    private List<String> features = new ArrayList<String>();
    private List<String> similarCodes = new ArrayList<String>();
    private List<Species> similar = new ArrayList<Species>();
    private int relCount;

    /** 繁殖与成长时间轴节点 */
    public static class TimelineItem {
        private String time;
        private String stage;
        private String desc;

        public String getTime() {
            return time;
        }

        public void setTime(String time) {
            this.time = time;
        }

        public String getStage() {
            return stage;
        }

        public void setStage(String stage) {
            this.stage = stage;
        }

        public String getDesc() {
            return desc;
        }

        public void setDesc(String desc) {
            this.desc = desc;
        }
    }

    public Integer getId() {
        return id;
    }

    public void setId(Integer id) {
        this.id = id;
    }

    public String getCode() {
        return code;
    }

    public void setCode(String code) {
        this.code = code;
    }

    public String getZh() {
        return zh;
    }

    public void setZh(String zh) {
        this.zh = zh;
    }

    public String getEn() {
        return en;
    }

    public void setEn(String en) {
        this.en = en;
    }

    public String getLatin() {
        return latin;
    }

    public void setLatin(String latin) {
        this.latin = latin;
    }

    public String getPinyin() {
        return pinyin;
    }

    public void setPinyin(String pinyin) {
        this.pinyin = pinyin;
    }

    public List<String> getAliases() {
        return aliases;
    }

    public void setAliases(List<String> aliases) {
        this.aliases = aliases;
    }

    public String getClassName() {
        return className;
    }

    public void setClassName(String className) {
        this.className = className;
    }

    public String getOrderName() {
        return orderName;
    }

    public void setOrderName(String orderName) {
        this.orderName = orderName;
    }

    public String getFamily() {
        return family;
    }

    public void setFamily(String family) {
        this.family = family;
    }

    public String getSize() {
        return size;
    }

    public void setSize(String size) {
        this.size = size;
    }

    public String getProtection() {
        return protection;
    }

    public void setProtection(String protection) {
        this.protection = protection;
    }

    public String getIucn() {
        return iucn;
    }

    public void setIucn(String iucn) {
        this.iucn = iucn;
    }

    public String getDietType() {
        return dietType;
    }

    public void setDietType(String dietType) {
        this.dietType = dietType;
    }

    public String getIntro() {
        return intro;
    }

    public void setIntro(String intro) {
        this.intro = intro;
    }

    public String getBodyLen() {
        return bodyLen;
    }

    public void setBodyLen(String bodyLen) {
        this.bodyLen = bodyLen;
    }

    public String getBodyWeight() {
        return bodyWeight;
    }

    public void setBodyWeight(String bodyWeight) {
        this.bodyWeight = bodyWeight;
    }

    public String getBodyExtra() {
        return bodyExtra;
    }

    public void setBodyExtra(String bodyExtra) {
        this.bodyExtra = bodyExtra;
    }

    public String getBodyLife() {
        return bodyLife;
    }

    public void setBodyLife(String bodyLife) {
        this.bodyLife = bodyLife;
    }

    public List<String> getAppearance() {
        return appearance;
    }

    public void setAppearance(List<String> appearance) {
        this.appearance = appearance;
    }

    public String getHabitat() {
        return habitat;
    }

    public void setHabitat(String habitat) {
        this.habitat = habitat;
    }

    public String getDiet() {
        return diet;
    }

    public void setDiet(String diet) {
        this.diet = diet;
    }

    public String getActivity() {
        return activity;
    }

    public void setActivity(String activity) {
        this.activity = activity;
    }

    public List<String> getThreats() {
        return threats;
    }

    public void setThreats(List<String> threats) {
        this.threats = threats;
    }

    public List<String> getMeasures() {
        return measures;
    }

    public void setMeasures(List<String> measures) {
        this.measures = measures;
    }

    public List<String> getFacts() {
        return facts;
    }

    public void setFacts(List<String> facts) {
        this.facts = facts;
    }

    public List<String> getRefs() {
        return refs;
    }

    public void setRefs(List<String> refs) {
        this.refs = refs;
    }

    public List<TimelineItem> getTimeline() {
        return timeline;
    }

    public void setTimeline(List<TimelineItem> timeline) {
        this.timeline = timeline;
    }

    public String getImage() {
        return image;
    }

    public void setImage(String image) {
        this.image = image;
    }

    public List<String> getProvinceCodes() {
        return provinceCodes;
    }

    public void setProvinceCodes(List<String> provinceCodes) {
        this.provinceCodes = provinceCodes;
    }

    public List<String> getProvinceNames() {
        return provinceNames;
    }

    public void setProvinceNames(List<String> provinceNames) {
        this.provinceNames = provinceNames;
    }

    public List<String> getColors() {
        return colors;
    }

    public void setColors(List<String> colors) {
        this.colors = colors;
    }

    public List<String> getEnvs() {
        return envs;
    }

    public void setEnvs(List<String> envs) {
        this.envs = envs;
    }

    public List<String> getFeatures() {
        return features;
    }

    public void setFeatures(List<String> features) {
        this.features = features;
    }

    public List<String> getSimilarCodes() {
        return similarCodes;
    }

    public void setSimilarCodes(List<String> similarCodes) {
        this.similarCodes = similarCodes;
    }

    public List<Species> getSimilar() {
        return similar;
    }

    public void setSimilar(List<Species> similar) {
        this.similar = similar;
    }

    public int getRelCount() {
        return relCount;
    }

    public void setRelCount(int relCount) {
        this.relCount = relCount;
    }

    /** 页面显示用的简介截断（避免卡片过长） */
    public String getShortIntro() {
        if (intro == null) {
            return "";
        }
        return intro.length() > 60 ? intro.substring(0, 60) + "…" : intro;
    }

    public Date getDummy() {
        return null;
    }
}
