package com.qijing.service;

import com.qijing.entity.Species;

import java.util.ArrayList;
import java.util.List;

/**
 * 识物向导匹配结果项。
 */
public class GuideMatch {

    private Species species;
    private int score;
    private int weightSum;
    private int pct;
    private List<String> hits = new ArrayList<String>();
    private List<String> misses = new ArrayList<String>();

    public Species getSpecies() {
        return species;
    }

    public void setSpecies(Species species) {
        this.species = species;
    }

    public int getScore() {
        return score;
    }

    public void setScore(int score) {
        this.score = score;
    }

    public int getWeightSum() {
        return weightSum;
    }

    public void setWeightSum(int weightSum) {
        this.weightSum = weightSum;
    }

    public int getPct() {
        return pct;
    }

    public void setPct(int pct) {
        this.pct = pct;
    }

    public List<String> getHits() {
        return hits;
    }

    public List<String> getMisses() {
        return misses;
    }
}