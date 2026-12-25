package com.qijing.service;

import com.qijing.dao.QuestionDao;
import com.qijing.dao.QuizRecordDao;
import com.qijing.entity.Question;
import com.qijing.entity.QuizRecord;
import com.qijing.util.JsonUtil;

import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * 知识竞答业务类：抽题、判分、记录成绩。
 */
public class QuizService {

    public static final int QUIZ_SIZE = 10;
    private final QuestionDao questionDao = new QuestionDao();
    private final QuizRecordDao quizRecordDao = new QuizRecordDao();

    public List<Question> startQuiz() {
        return questionDao.findRandom(QUIZ_SIZE);
    }

    public int questionCount() {
        return questionDao.count();
    }

    /**
     * 判分。questions 为本轮题目，picks 为与之一一对应的用户选项（-1 表示未作答）。
     * 返回 {score, correctCount, totalCount, detail(JSON), rows}
     */
    public Map<String, Object> grade(List<Question> questions, int[] picks) {
        int correct = 0;
        int total = questions.size();
        List<Map<String, Object>> rows = new ArrayList<Map<String, Object>>();
        List<Map<String, Object>> detail = new ArrayList<Map<String, Object>>();
        for (int i = 0; i < total; i++) {
            Question q = questions.get(i);
            int pick = (picks != null && i < picks.length) ? picks[i] : -1;
            boolean ok = pick == q.getAnswer();
            if (ok) {
                correct++;
            }
            Map<String, Object> row = new LinkedHashMap<String, Object>();
            row.put("question", q);
            row.put("pick", pick);
            row.put("pickText", optionText(q, pick));
            row.put("answerText", optionText(q, q.getAnswer()));
            row.put("ok", ok);
            rows.add(row);

            Map<String, Object> d = new LinkedHashMap<String, Object>();
            d.put("qid", q.getId());
            d.put("pick", pick);
            d.put("answer", q.getAnswer());
            d.put("ok", ok);
            detail.add(d);
        }
        int score = total == 0 ? 0 : (int) Math.round(correct * 100.0 / total);
        Map<String, Object> res = new LinkedHashMap<String, Object>();
        res.put("score", score);
        res.put("correctCount", correct);
        res.put("totalCount", total);
        res.put("detail", JsonUtil.toJson(detail));
        res.put("rows", rows);
        return res;
    }

    private String optionText(Question q, int pick) {
        List<String> opts = q.getOptionTexts();
        if (opts == null || pick < 0 || pick >= opts.size()) {
            return "未作答";
        }
        return ((char) ('A' + pick)) + ". " + opts.get(pick);
    }

    public void saveRecord(int userId, Map<String, Object> gradeResult) {
        QuizRecord r = new QuizRecord();
        r.setUserId(userId);
        r.setScore((Integer) gradeResult.get("score"));
        r.setCorrectCount((Integer) gradeResult.get("correctCount"));
        r.setTotalCount((Integer) gradeResult.get("totalCount"));
        r.setDetail((String) gradeResult.get("detail"));
        quizRecordDao.insert(r);
    }

    public List<QuizRecord> history(int userId) {
        return quizRecordDao.findByUser(userId, 10);
    }

    /** 删除自己的答题记录（按用户 ID 限定，不能删除他人记录） */
    public boolean deleteRecord(int userId, int recordId) {
        if (userId <= 0 || recordId <= 0) {
            return false;
        }
        return quizRecordDao.deleteByIdAndUser(recordId, userId) > 0;
    }

    public int bestScore(int userId) {
        return quizRecordDao.bestScore(userId);
    }
}