package com.qijing.service;

import java.util.ArrayList;
import java.util.List;

/**
 * 数据看板统计数据：总物种数、类群占比、IUCN 等级、地区排行、食性分布。
 */
public class DashboardData {

    public static class Item {
        private String name;
        private int value;
        private int pct;
        private String color;

        public Item(String name, int value, int pct, String color) {
            this.name = name;
            this.value = value;
            this.pct = pct;
            this.color = color;
        }

        public String getName() {
            return name;
        }

        public int getValue() {
            return value;
        }

        public int getPct() {
            return pct;
        }

        public String getColor() {
            return color;
        }
    }

    private int total;
    private List<Item> groupItems = new ArrayList<Item>();
    private List<Item> iucnItems = new ArrayList<Item>();
    private List<Item> provItems = new ArrayList<Item>();
    private List<Item> dietItems = new ArrayList<Item>();
    private String groupDonutStyle = "";
    private String iucnDonutStyle = "";
    private String dietDonutStyle = "";

    public int getTotal() {
        return total;
    }

    public void setTotal(int total) {
        this.total = total;
    }

    public List<Item> getGroupItems() {
        return groupItems;
    }

    public List<Item> getIucnItems() {
        return iucnItems;
    }

    public List<Item> getProvItems() {
        return provItems;
    }

    public void setGroupItems(List<Item> groupItems) {
        this.groupItems = groupItems;
    }

    public void setIucnItems(List<Item> iucnItems) {
        this.iucnItems = iucnItems;
    }

    public void setProvItems(List<Item> provItems) {
        this.provItems = provItems;
    }

    public void setDietItems(List<Item> dietItems) {
        this.dietItems = dietItems;
    }

    public List<Item> getDietItems() {
        return dietItems;
    }

    public String getGroupDonutStyle() {
        return groupDonutStyle;
    }

    public void setGroupDonutStyle(String groupDonutStyle) {
        this.groupDonutStyle = groupDonutStyle;
    }

    public String getIucnDonutStyle() {
        return iucnDonutStyle;
    }

    public void setIucnDonutStyle(String iucnDonutStyle) {
        this.iucnDonutStyle = iucnDonutStyle;
    }

    public String getDietDonutStyle() {
        return dietDonutStyle;
    }

    public void setDietDonutStyle(String dietDonutStyle) {
        this.dietDonutStyle = dietDonutStyle;
    }
}