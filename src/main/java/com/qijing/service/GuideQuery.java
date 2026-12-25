package com.qijing.service;

import java.util.ArrayList;
import java.util.List;

/**
 * 识物向导的筛选条件（地区 code、类群、体型、体色、栖息环境、识别特征）。
 */
public class GuideQuery {

    private String region = "";
    private String group = "";
    private String size = "";
    private List<String> colors = new ArrayList<String>();
    private List<String> envs = new ArrayList<String>();
    private List<String> features = new ArrayList<String>();

    public String getRegion() {
        return region;
    }

    public void setRegion(String region) {
        this.region = region == null ? "" : region;
    }

    public String getGroup() {
        return group;
    }

    public void setGroup(String group) {
        this.group = group == null ? "" : group;
    }

    public String getSize() {
        return size;
    }

    public void setSize(String size) {
        this.size = size == null ? "" : size;
    }

    public List<String> getColors() {
        return colors;
    }

    public void setColors(List<String> colors) {
        this.colors = colors == null ? new ArrayList<String>() : colors;
    }

    public List<String> getEnvs() {
        return envs;
    }

    public void setEnvs(List<String> envs) {
        this.envs = envs == null ? new ArrayList<String>() : envs;
    }

    public List<String> getFeatures() {
        return features;
    }

    public void setFeatures(List<String> features) {
        this.features = features == null ? new ArrayList<String>() : features;
    }

    public int conditionCount() {
        int n = 0;
        if (!region.isEmpty()) n++;
        if (!group.isEmpty()) n++;
        if (!size.isEmpty()) n++;
        if (!colors.isEmpty()) n++;
        if (!envs.isEmpty()) n++;
        if (!features.isEmpty()) n++;
        return n;
    }
}