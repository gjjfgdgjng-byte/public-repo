package com.qijing.entity;

/**
 * 生态关系实体类，对应表 t_relation。
 */
public class Relation {

    private Integer id;
    private Integer speciesAId;
    private Integer speciesBId;
    private String relType;
    private String note;

    /** 联表查询得到的展示字段 */
    private String aCode;
    private String aZh;
    private String bCode;
    private String bZh;

    public Integer getId() {
        return id;
    }

    public void setId(Integer id) {
        this.id = id;
    }

    public Integer getSpeciesAId() {
        return speciesAId;
    }

    public void setSpeciesAId(Integer speciesAId) {
        this.speciesAId = speciesAId;
    }

    public Integer getSpeciesBId() {
        return speciesBId;
    }

    public void setSpeciesBId(Integer speciesBId) {
        this.speciesBId = speciesBId;
    }

    public String getRelType() {
        return relType;
    }

    public void setRelType(String relType) {
        this.relType = relType;
    }

    public String getNote() {
        return note;
    }

    public void setNote(String note) {
        this.note = note;
    }

    public String getACode() {
        return aCode;
    }

    public void setACode(String aCode) {
        this.aCode = aCode;
    }

    public String getAZh() {
        return aZh;
    }

    public void setAZh(String aZh) {
        this.aZh = aZh;
    }

    public String getBCode() {
        return bCode;
    }

    public void setBCode(String bCode) {
        this.bCode = bCode;
    }

    public String getBZh() {
        return bZh;
    }

    public void setBZh(String bZh) {
        this.bZh = bZh;
    }
}
