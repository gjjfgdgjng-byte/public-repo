package com.qijing.entity;

import java.util.ArrayList;
import java.util.Date;
import java.util.List;

/**
 * 用户动物线索实体类，对应表 t_clue。
 * 普通用户在识物向导提交未知动物照片与特征，管理员在后台处理并给出鉴定结果。
 */
public class Clue {

    private Integer id;
    private Integer userId;
    private String title;
    private String photoPath;
    private String provinceCode;
    private String location;
    private String obsDate;
    private String habitat;
    private String bodySize;
    private String animalGroup;
    private List<String> colors = new ArrayList<String>();
    private List<String> features = new ArrayList<String>();
    private String description;
    private String contact;
    private String status;
    private String adminReply;
    private Integer resultSpeciesId;
    private Integer handledBy;
    private Date handleTime;
    private Date createTime;
    private Date updateTime;

    /** 联表展示字段 */
    private String username;
    private String nickname;
    private String userEmail;
    private String provinceName;
    private String resultSpeciesZh;
    private String resultSpeciesCode;
    private String resultSpeciesImage;
    private String handlerName;

    public Integer getId() { return id; }
    public void setId(Integer id) { this.id = id; }

    public Integer getUserId() { return userId; }
    public void setUserId(Integer userId) { this.userId = userId; }

    public String getTitle() { return title; }
    public void setTitle(String title) { this.title = title; }

    public String getPhotoPath() { return photoPath; }
    public void setPhotoPath(String photoPath) { this.photoPath = photoPath; }

    public String getProvinceCode() { return provinceCode; }
    public void setProvinceCode(String provinceCode) { this.provinceCode = provinceCode; }

    public String getLocation() { return location; }
    public void setLocation(String location) { this.location = location; }

    public String getObsDate() { return obsDate; }
    public void setObsDate(String obsDate) { this.obsDate = obsDate; }

    public String getHabitat() { return habitat; }
    public void setHabitat(String habitat) { this.habitat = habitat; }

    public String getBodySize() { return bodySize; }
    public void setBodySize(String bodySize) { this.bodySize = bodySize; }

    public String getAnimalGroup() { return animalGroup; }
    public void setAnimalGroup(String animalGroup) { this.animalGroup = animalGroup; }

    public List<String> getColors() { return colors; }
    public void setColors(List<String> colors) { this.colors = colors == null ? new ArrayList<String>() : colors; }

    public List<String> getFeatures() { return features; }
    public void setFeatures(List<String> features) { this.features = features == null ? new ArrayList<String>() : features; }

    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }

    public String getContact() { return contact; }
    public void setContact(String contact) { this.contact = contact; }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }

    public String getAdminReply() { return adminReply; }
    public void setAdminReply(String adminReply) { this.adminReply = adminReply; }

    public Integer getResultSpeciesId() { return resultSpeciesId; }
    public void setResultSpeciesId(Integer resultSpeciesId) { this.resultSpeciesId = resultSpeciesId; }

    public Integer getHandledBy() { return handledBy; }
    public void setHandledBy(Integer handledBy) { this.handledBy = handledBy; }

    public Date getHandleTime() { return handleTime; }
    public void setHandleTime(Date handleTime) { this.handleTime = handleTime; }

    public Date getCreateTime() { return createTime; }
    public void setCreateTime(Date createTime) { this.createTime = createTime; }

    public Date getUpdateTime() { return updateTime; }
    public void setUpdateTime(Date updateTime) { this.updateTime = updateTime; }

    public String getUsername() { return username; }
    public void setUsername(String username) { this.username = username; }

    public String getNickname() { return nickname; }
    public void setNickname(String nickname) { this.nickname = nickname; }

    public String getUserEmail() { return userEmail; }
    public void setUserEmail(String userEmail) { this.userEmail = userEmail; }

    public String getProvinceName() { return provinceName; }
    public void setProvinceName(String provinceName) { this.provinceName = provinceName; }

    public String getResultSpeciesZh() { return resultSpeciesZh; }
    public void setResultSpeciesZh(String resultSpeciesZh) { this.resultSpeciesZh = resultSpeciesZh; }

    public String getResultSpeciesCode() { return resultSpeciesCode; }
    public void setResultSpeciesCode(String resultSpeciesCode) { this.resultSpeciesCode = resultSpeciesCode; }

    public String getResultSpeciesImage() { return resultSpeciesImage; }
    public void setResultSpeciesImage(String resultSpeciesImage) { this.resultSpeciesImage = resultSpeciesImage; }

    public String getHandlerName() { return handlerName; }
    public void setHandlerName(String handlerName) { this.handlerName = handlerName; }

    /** 提交人显示名：优先昵称 */
    public String getSubmitterName() {
        return (nickname == null || nickname.trim().isEmpty()) ? username : nickname;
    }

    /** 状态中文名 */
    public String getStatusLabel() {
        if ("processing".equals(status)) return "处理中";
        if ("resolved".equals(status)) return "已鉴定";
        if ("rejected".equals(status)) return "未采纳";
        return "待处理";
    }
}
