package com.qijing.service;

import com.qijing.dao.UserDao;
import com.qijing.entity.User;
import com.qijing.util.PasswordUtil;

/**
 * 用户业务类：注册、登录校验、资料修改。
 */
public class UserService {

    private final UserDao userDao = new UserDao();

    /**
     * 注册用户。成功返回 null，失败返回错误提示。
     */
    public String register(String username, String password, String confirm, String nickname, String email) {
        if (username == null || username.trim().length() < 3 || username.trim().length() > 20) {
            return "用户名长度需为 3～20 个字符";
        }
        if (!username.trim().matches("[A-Za-z0-9_]+")) {
            return "用户名只能包含字母、数字和下划线";
        }
        if (password == null || password.length() < 6 || password.length() > 20) {
            return "密码长度需为 6～20 位";
        }
        if (!password.equals(confirm)) {
            return "两次输入的密码不一致";
        }
        if (email != null && !email.trim().isEmpty() && !email.trim().matches("^[\\w.+-]+@[\\w-]+(\\.[\\w-]+)+$")) {
            return "邮箱格式不正确";
        }
        String name = username.trim();
        if (userDao.findByUsername(name) != null) {
            return "该用户名已被注册，请更换一个";
        }
        User user = new User();
        String salt = PasswordUtil.newSalt();
        user.setUsername(name);
        user.setSalt(salt);
        user.setPassword(PasswordUtil.hash(password, salt));
        user.setNickname((nickname == null || nickname.trim().isEmpty()) ? name : nickname.trim());
        user.setEmail(email == null ? "" : email.trim());
        user.setRole("user");
        user.setStatus(1);
        userDao.insert(user);
        return null;
    }

    /**
     * 登录校验：成功返回 User，失败返回 null。
     */
    public User login(String username, String password) {
        if (username == null || password == null) {
            return null;
        }
        User user = userDao.findByUsername(username.trim());
        if (user == null) {
            return null;
        }
        if (user.getStatus() == null || user.getStatus() != 1) {
            return null;
        }
        if (!PasswordUtil.verify(password, user.getSalt(), user.getPassword())) {
            return null;
        }
        return user;
    }

    public void updateProfile(User user, String nickname, String email) {
        userDao.updateProfile(user.getId(), nickname, email);
        user.setNickname(nickname);
        user.setEmail(email);
    }

    /** 修改密码，成功返回 null，失败返回错误提示 */
    public String changePassword(User user, String oldPwd, String newPwd, String confirm) {
        User db = userDao.findById(user.getId());
        if (db == null || !PasswordUtil.verify(oldPwd, db.getSalt(), db.getPassword())) {
            return "原密码不正确";
        }
        if (newPwd == null || newPwd.length() < 6 || newPwd.length() > 20) {
            return "新密码长度需为 6～20 位";
        }
        if (!newPwd.equals(confirm)) {
            return "两次输入的新密码不一致";
        }
        String salt = PasswordUtil.newSalt();
        userDao.updatePassword(user.getId(), PasswordUtil.hash(newPwd, salt), salt);
        return null;
    }
}