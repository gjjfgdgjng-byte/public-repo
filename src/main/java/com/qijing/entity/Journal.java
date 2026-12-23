package com.qijing.entity;

import java.util.Date;

/**
 * 观察手账实体类，对应表 t_journal。
 */
public class Journal {

    private Integer id;
    private Integer userId;
    private Integer speciesId;
    private String obsDate;
    private String provinceCode;
    private Integer obsCount;
    private String weather;
    private String behavior;
    private String note;
    private String photoPath;
    private Date createTime;
    private Date updateTime;

    /** 联表展示字段 */
    private String speciesCode;
    private String speciesZh;
    private String provinceName;

    public Integer getId() {
        return id;
    }

    public void setId(Integer id) {
        this.id = id;
    }

    public Integer getUserId() {
        return userId;
    }

    public void setUserId(Integer userId) {
        this.userId = userId;
    }

    public Integer getSpeciesId() {
        return speciesId;
    }

    public void setSpeciesId(Integer speciesId) {
        this.speciesId = speciesId;
    }

    public String getObsDate() {
        return obsDate;
    }

    public void setObsDate(String obsDate) {
        this.obsDate = obsDate;
    }

    public String getProvinceCode() {
        return provinceCode;
    }

    public void setProvinceCode(String provinceCode) {
        this.provinceCode = provinceCode;
    }

    public Integer getObsCount() {
        return obsCount;
    }

    public void setObsCount(Integer obsCount) {
        this.obsCount = obsCount;
    }

    public String getWeather() {
        return weather;
    }

    public void setWeather(String weather) {
        this.weather = weather;
    }

    public String getBehavior() {
        return behavior;
    }

    public void setBehavior(String behavior) {
        this.behavior = behavior;
    }

    public String getNote() {
        return note;
    }

    public void setNote(String note) {
        this.note = note;
    }

    public String getPhotoPath() {
        return photoPath;
    }

    public void setPhotoPath(String photoPath) {
        this.photoPath = photoPath;
    }

    public Date getCreateTime() {
        return createTime;
    }

    public void setCreateTime(Date createTime) {
        this.createTime = createTime;
    }

    public Date getUpdateTime() {
        return updateTime;
    }

    public void setUpdateTime(Date updateTime) {
        this.updateTime = updateTime;
    }

    public String getSpeciesCode() {
        return speciesCode;
    }

    public void setSpeciesCode(String speciesCode) {
        this.speciesCode = speciesCode;
    }

    public String getSpeciesZh() {
        return speciesZh;
    }

    public void setSpeciesZh(String speciesZh) {
        this.speciesZh = speciesZh;
    }

    public String getProvinceName() {
        return provinceName;
    }

    public void setProvinceName(String provinceName) {
        this.provinceName = provinceName;
    }
}
