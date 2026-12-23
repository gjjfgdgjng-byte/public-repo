package com.qijing.util;

import java.util.Arrays;
import java.util.Collections;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * 系统字典：动物类群、体型、体色、栖息环境、识别特征、IUCN 等级、生态关系类型等。
 */
public final class Dict {

    private Dict() {
    }

    public static final List<String> GROUPS = Collections.unmodifiableList(Arrays.asList("哺乳纲", "鸟纲", "爬行纲", "两栖纲", "硬骨鱼纲", "昆虫纲"));
    public static final List<String> SIZES = Collections.unmodifiableList(Arrays.asList("小型", "中型", "大型"));
    public static final List<String> COLORS = Collections.unmodifiableList(Arrays.asList("黑白", "灰白", "棕黄", "金黄", "橙红", "翠绿", "粉红", "深褐", "蓝绿", "斑斓"));
    public static final List<String> ENVS = Collections.unmodifiableList(Arrays.asList("森林", "竹林", "高山雪线", "湿地沼泽", "高原草原", "热带雨林", "溪流河流", "近岸海域", "灌丛草地", "农田稻田"));
    public static final List<String> FEATURES = Collections.unmodifiableList(Arrays.asList("黑白配色", "黑眼圈", "豹纹斑块", "虎纹", "金色毛发", "红色脸颊", "长鼻", "长角", "鳞甲", "蓝绿尾屏", "粉红体色", "高挑长腿", "头顶红冠", "蓬松长尾", "圆耳", "背部骨板", "背鳍长尾", "翠绿金斑", "细长尾突", "扁头黏滑"));
    public static final List<String> DIET_TYPES = Collections.unmodifiableList(Arrays.asList("植食性", "肉食性", "杂食性", "食虫性"));
    public static final List<String> WEATHERS = Collections.unmodifiableList(Arrays.asList("晴", "多云", "阴", "小雨", "中雨", "雪", "雾", "大风"));

    /** IUCN 等级：code -> {label, color, desc} */
    public static final Map<String, Map<String, String>> IUCN_META = new LinkedHashMap<String, Map<String, String>>();

    static {
        putIucn("CR", "极危", "#b23a2f", "野外种群面临极高的灭绝风险");
        putIucn("EN", "濒危", "#d86a3a", "野外种群面临很高的灭绝风险");
        putIucn("VU", "易危", "#d9a441", "野外种群面临较高的灭绝风险");
        putIucn("NT", "近危", "#8a9a5b", "目前尚不达标，但接近受威胁标准");
        putIucn("EW", "野外灭绝", "#7b6f8f", "野外已无存活个体，仅存人工种群");
        putIucn("DD", "数据缺乏", "#9aa5a0", "缺乏足够数据评估其灭绝风险");
    }

    private static void putIucn(String code, String label, String color, String desc) {
        Map<String, String> m = new LinkedHashMap<String, String>();
        m.put("label", label);
        m.put("color", color);
        m.put("desc", desc);
        IUCN_META.put(code, m);
    }

    /** 生态关系类型：type -> {label, color} */
    public static final Map<String, Map<String, String>> REL_TYPES = new LinkedHashMap<String, Map<String, String>>();

    static {
        putRel("predation", "捕食关系", "#c0563b");
        putRel("food", "食物关系", "#d9933a");
        putRel("taxon", "分类关系", "#4a7fb5");
        putRel("habitat", "栖息环境", "#5a9e6f");
        putRel("region", "共同收录地区", "#8a6fb0");
    }

    private static void putRel(String type, String label, String color) {
        Map<String, String> m = new LinkedHashMap<String, String>();
        m.put("label", label);
        m.put("color", color);
        REL_TYPES.put(type, m);
    }

    /** 国家保护级别说明 */
    public static final Map<String, String> PROT_TEXT = new LinkedHashMap<String, String>();

    static {
        PROT_TEXT.put("国家一级", "依据《国家重点保护野生动物名录》（2021 年版），列为国家一级保护野生动物，禁止猎捕、杀害、出售、购买、利用和食用（法律法规另有规定的除外）。");
        PROT_TEXT.put("国家二级", "依据《国家重点保护野生动物名录》（2021 年版），列为国家二级保护野生动物，猎捕、出售、购买、利用等须依法取得许可。");
    }

    /** 线索识别六维权重 */
    public static final int W_REGION = 10;
    public static final int W_GROUP = 12;
    public static final int W_SIZE = 12;
    public static final int W_COLOR = 20;
    public static final int W_ENV = 16;
    public static final int W_FEATURE = 30;
}
