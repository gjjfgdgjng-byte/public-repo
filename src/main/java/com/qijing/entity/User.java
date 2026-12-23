package com.qijing.entity;

import java.util.Date;

/**
 * 用户实体类，对应表 t_user。
 */
public class User {

    private Integer id;
    private String username;
    private String password;
    private String salt;
    private String nickname;
    private String email;
    private String role;
    private Integer status;
    private Date createTime;

    /** 后台用户管理统计字段（非 t_user 表字段） */
    private Integer journalCount;
    private Integer clueCount;
    private Integer favCount;

    public Integer getId() {
        return id;
    }

    public void setId(Integer id) {
        this.id = id;
    }

    public String getUsername() {
        return username;
    }

    public void setUsername(String username) {
        this.username = username;
    }

    public String getPassword() {
        return password;
    }

    public void setPassword(String password) {
        this.password = password;
    }

    public String getSalt() {
        return salt;
    }

    public void setSalt(String salt) {
        this.salt = salt;
    }

    public String getNickname() {
        return nickname;
    }

    public void setNickname(String nickname) {
        this.nickname = nickname;
    }

    public String getEmail() {
        return email;
    }

    public void setEmail(String email) {
        this.email = email;
    }

    public String getRole() {
        return role;
    }

    public void setRole(String role) {
        this.role = role;
    }

    public Integer getStatus() {
        return status;
    }

    public void setStatus(Integer status) {
        this.status = status;
    }

    public Date getCreateTime() {
        return createTime;
    }

    public void setCreateTime(Date createTime) {
        this.createTime = createTime;
    }

    public Integer getJournalCount() { return journalCount; }
    public void setJournalCount(Integer journalCount) { this.journalCount = journalCount; }

    public Integer getClueCount() { return clueCount; }
    public void setClueCount(Integer clueCount) { this.clueCount = clueCount; }

    public Integer getFavCount() { return favCount; }
    public void setFavCount(Integer favCount) { this.favCount = favCount; }

    /** 页面显示名：优先昵称 */
    public String getDisplayName() {
        return (nickname == null || nickname.trim().isEmpty()) ? username : nickname;
    }

    public boolean isAdmin() {
        return "admin".equals(role);
    }
}
