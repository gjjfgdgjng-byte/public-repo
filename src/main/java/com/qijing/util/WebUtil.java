package com.qijing.util;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.io.PrintWriter;
import java.net.URLEncoder;

/**
 * Web 层小工具：参数读取、JSON 输出、重定向等。
 */
public final class WebUtil {

    private WebUtil() {
    }

    public static String trim(HttpServletRequest req, String name) {
        String v = req.getParameter(name);
        return v == null ? "" : v.trim();
    }

    public static String trim(HttpServletRequest req, String name, String def) {
        String v = req.getParameter(name);
        return (v == null || v.trim().isEmpty()) ? def : v.trim();
    }

    public static String trim(String v) {
        return v == null ? "" : v.trim();
    }

    public static int intParam(String v, int def) {
        try {
            return Integer.parseInt(v == null ? "" : v.trim());
        } catch (Exception e) {
            return def;
        }
    }

    public static int intParam(HttpServletRequest req, String name, int def) {
        try {
            return Integer.parseInt(trim(req, name));
        } catch (Exception e) {
            return def;
        }
    }

    /** 输出 JSON 字符串 */
    public static void writeJson(HttpServletResponse resp, Object data) throws IOException {
        resp.setContentType("application/json;charset=UTF-8");
        resp.setHeader("Cache-Control", "no-store");
        PrintWriter out = resp.getWriter();
        out.write(JsonUtil.toJson(data));
        out.flush();
    }

    public static void redirect(HttpServletRequest req, HttpServletResponse resp, String path) throws IOException {
        resp.sendRedirect(req.getContextPath() + path);
    }

    /**
     * 后台 Windows 11 桌面内嵌模式：当前请求带 embed=1 时，在重定向地址末尾追加 embed=1，
     * 让窗口内页面提交后仍停留在桌面应用窗口中。
     */
    public static String embedSuffix(HttpServletRequest req) {
        return "1".equals(trim(req, "embed")) ? "&embed=1" : "";
    }

    public static String urlEncode(String s) {
        try {
            return URLEncoder.encode(s, "UTF-8");
        } catch (Exception e) {
            return s;
        }
    }

    /** 校验登录后的跳转地址，只允许站内相对路径，防止开放重定向 */
    public static String safeRedirect(String redirect, String defaultPath) {
        if (redirect == null || redirect.trim().isEmpty()) {
            return defaultPath;
        }
        String r = redirect.trim();
        if (!r.startsWith("/") || r.startsWith("//") || r.contains("\r") || r.contains("\n")) {
            return defaultPath;
        }
        return r;
    }
}
