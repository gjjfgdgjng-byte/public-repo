package com.qijing.service;

import com.qijing.dao.FavoriteDao;
import com.qijing.entity.User;

import java.util.Collections;
import java.util.LinkedHashMap;
import java.util.Map;
import java.util.Set;

/**
 * 收藏业务类：收藏、取消收藏、查询收藏列表。
 */
public class FavoriteService {

    private final FavoriteDao favoriteDao = new FavoriteDao();

    public Set<Integer> idsOf(User user) {
        if (user == null) {
            return Collections.emptySet();
        }
        return favoriteDao.findSpeciesIdsByUser(user.getId());
    }

    /** 切换收藏状态，返回 {faved, count, message} */
    public Map<String, Object> toggle(User user, int speciesId) {
        boolean faved;
        if (favoriteDao.exists(user.getId(), speciesId)) {
            favoriteDao.delete(user.getId(), speciesId);
            faved = false;
        } else {
            favoriteDao.insert(user.getId(), speciesId);
            faved = true;
        }
        Map<String, Object> res = new LinkedHashMap<String, Object>();
        res.put("faved", faved);
        res.put("count", favoriteDao.countByUser(user.getId()));
        res.put("message", faved ? "已加入收藏" : "已取消收藏");
        return res;
    }
}