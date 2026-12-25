package com.qijing.service;

import com.qijing.dao.CompareDao;
import com.qijing.entity.User;

import javax.servlet.http.HttpSession;
import java.util.ArrayList;
import java.util.Collections;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * 物种对比业务类：登录用户的对比清单保存在 t_compare_item，游客保存在 Session 中，最多 4 种。
 */
public class CompareService {

    public static final int MAX_SIZE = 4;
    private static final String SESSION_KEY = "compareIds";
    private final CompareDao compareDao = new CompareDao();

    @SuppressWarnings("unchecked")
    public List<Integer> getIds(User user, HttpSession session) {
        if (user != null) {
            return compareDao.findSpeciesIdsByUser(user.getId());
        }
        Object obj = session.getAttribute(SESSION_KEY);
        if (!(obj instanceof List)) {
            List<Integer> list = new ArrayList<Integer>();
            session.setAttribute(SESSION_KEY, list);
            return list;
        }
        return (List<Integer>) obj;
    }

    /** 切换对比状态，返回 {inCompare, count, limit, ids, message} */
    @SuppressWarnings("unchecked")
    public Map<String, Object> toggle(User user, HttpSession session, int speciesId) {
        boolean inCompare;
        boolean limitReached = false;
        if (user != null) {
            List<Integer> ids = compareDao.findSpeciesIdsByUser(user.getId());
            if (ids.contains(speciesId)) {
                compareDao.delete(user.getId(), speciesId);
                inCompare = false;
            } else if (ids.size() >= MAX_SIZE) {
                inCompare = false;
                limitReached = true;
            } else {
                compareDao.insert(user.getId(), speciesId);
                inCompare = true;
            }
            ids = compareDao.findSpeciesIdsByUser(user.getId());
            Map<String, Object> res = result(inCompare, limitReached, ids);
            return res;
        }
        List<Integer> ids = getIds(null, session);
        if (ids.contains(speciesId)) {
            ids.remove(Integer.valueOf(speciesId));
            inCompare = false;
        } else if (ids.size() >= MAX_SIZE) {
            inCompare = false;
            limitReached = true;
        } else {
            ids.add(speciesId);
            inCompare = true;
        }
        return result(inCompare, limitReached, ids);
    }

    public Map<String, Object> clear(User user, HttpSession session) {
        if (user != null) {
            compareDao.deleteAll(user.getId());
        } else {
            session.setAttribute(SESSION_KEY, new ArrayList<Integer>());
        }
        Map<String, Object> res = new LinkedHashMap<String, Object>();
        res.put("ok", true);
        res.put("count", 0);
        res.put("ids", Collections.emptyList());
        return res;
    }

    private Map<String, Object> result(boolean inCompare, boolean limitReached, List<Integer> ids) {
        Map<String, Object> res = new LinkedHashMap<String, Object>();
        res.put("inCompare", inCompare);
        res.put("limit", limitReached);
        res.put("count", ids.size());
        res.put("ids", ids);
        res.put("message", limitReached ? "最多同时对比 4 种动物" : (inCompare ? "已加入对比" : "已移出对比"));
        return res;
    }
}