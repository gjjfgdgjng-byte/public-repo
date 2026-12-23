package com.qijing.entity;

import com.qijing.util.JsonUtil;

import java.util.ArrayList;
import java.util.Date;
import java.util.List;
import java.util.Map;

/**
 * 题库题目实体类，对应表 t_question。
 */
public class Question {

    private Integer id;
    private String qtype;
    private String question;
    private String optionsJson;
    private Integer answer;
    private String explainText;
    private String source;
    private Date createTime;

    /** 解析后的选项文本与正确标记 */
    private List<String> optionTexts = new ArrayList<String>();
    private List<Boolean> optionOk = new ArrayList<Boolean>();

    public void parseOptions() {
        optionTexts = new ArrayList<String>();
        optionOk = new ArrayList<Boolean>();
        if (optionsJson == null) {
            return;
        }
        try {
            List<Map<String, Object>> list = JsonUtil.mapper().readValue(optionsJson,
                    JsonUtil.mapper().getTypeFactory().constructCollectionType(List.class, Map.class));
            for (Map<String, Object> m : list) {
                optionTexts.add(String.valueOf(m.get("t")));
                Object ok = m.get("ok");
                optionOk.add(Boolean.TRUE.equals(ok) || "true".equalsIgnoreCase(String.valueOf(ok)));
            }
        } catch (Exception ignored) {
        }
    }

    public Integer getId() {
        return id;
    }

    public void setId(Integer id) {
        this.id = id;
    }

    public String getQtype() {
        return qtype;
    }

    public void setQtype(String qtype) {
        this.qtype = qtype;
    }

    public String getQuestion() {
        return question;
    }

    public void setQuestion(String question) {
        this.question = question;
    }

    public String getOptionsJson() {
        return optionsJson;
    }

    public void setOptionsJson(String optionsJson) {
        this.optionsJson = optionsJson;
    }

    public Integer getAnswer() {
        return answer;
    }

    public void setAnswer(Integer answer) {
        this.answer = answer;
    }

    public String getExplainText() {
        return explainText;
    }

    public void setExplainText(String explainText) {
        this.explainText = explainText;
    }

    public String getSource() {
        return source;
    }

    public void setSource(String source) {
        this.source = source;
    }

    public Date getCreateTime() {
        return createTime;
    }

    public void setCreateTime(Date createTime) {
        this.createTime = createTime;
    }

    public List<String> getOptionTexts() {
        return optionTexts;
    }

    public List<Boolean> getOptionOk() {
        return optionOk;
    }
}
