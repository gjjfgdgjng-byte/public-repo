package com.qijing.util;

import java.awt.BasicStroke;
import java.awt.Color;
import java.awt.Font;
import java.awt.Graphics2D;
import java.awt.RenderingHints;
import java.awt.geom.AffineTransform;
import java.awt.image.BufferedImage;
import java.security.SecureRandom;

/**
 * 图形字母验证码工具：生成 4 位大写字母验证码图片（含干扰线与噪点）。
 */
public final class CaptchaUtil {

    /** 去掉容易混淆的 I、O，避免用户看错 */
    private static final char[] POOL = "ABCDEFGHJKLMNPQRSTUVWXYZ".toCharArray();
    private static final int CODE_LEN = 4;
    private static final int WIDTH = 112;
    private static final int HEIGHT = 44;
    private static final SecureRandom RND = new SecureRandom();

    private CaptchaUtil() {
    }

    /** 随机生成 4 位字母验证码 */
    public static String randomCode() {
        StringBuilder sb = new StringBuilder(CODE_LEN);
        for (int i = 0; i < CODE_LEN; i++) {
            sb.append(POOL[RND.nextInt(POOL.length)]);
        }
        return sb.toString();
    }

    /** 把验证码绘制成图片 */
    public static BufferedImage draw(String code) {
        BufferedImage img = new BufferedImage(WIDTH, HEIGHT, BufferedImage.TYPE_INT_RGB);
        Graphics2D g = img.createGraphics();
        g.setRenderingHint(RenderingHints.KEY_ANTIALIASING, RenderingHints.VALUE_ANTIALIAS_ON);
        g.setRenderingHint(RenderingHints.KEY_TEXT_ANTIALIASING, RenderingHints.VALUE_TEXT_ANTIALIAS_ON);

        // 浅色渐变底
        g.setColor(new Color(238, 246, 236));
        g.fillRect(0, 0, WIDTH, HEIGHT);
        g.setColor(new Color(222, 238, 224));
        g.fillOval(-18, -14, 70, 60);
        g.setColor(new Color(245, 236, 214));
        g.fillOval(WIDTH - 52, HEIGHT - 30, 70, 56);

        // 干扰线
        for (int i = 0; i < 5; i++) {
            g.setColor(new Color(60 + RND.nextInt(90), 110 + RND.nextInt(70), 80 + RND.nextInt(80), 130));
            g.setStroke(new BasicStroke(1.2f + RND.nextFloat() * 0.8f));
            int x1 = RND.nextInt(WIDTH);
            int y1 = RND.nextInt(HEIGHT);
            int x2 = x1 + RND.nextInt(50) - 25 + (RND.nextBoolean() ? 30 : -30);
            int y2 = RND.nextInt(HEIGHT);
            g.drawLine(x1, y1, x2, y2);
        }

        // 噪点
        for (int i = 0; i < 42; i++) {
            g.setColor(new Color(40 + RND.nextInt(120), 90 + RND.nextInt(90), 60 + RND.nextInt(90), 90));
            int x = RND.nextInt(WIDTH);
            int y = RND.nextInt(HEIGHT);
            g.fillOval(x, y, 2, 2);
        }

        // 逐字绘制：随机字号、颜色、旋转与上下偏移
        int charW = (WIDTH - 14) / CODE_LEN;
        Font base = new Font("SansSerif", Font.BOLD, 26);
        for (int i = 0; i < CODE_LEN; i++) {
            String s = String.valueOf(code.charAt(i));
            int size = 24 + RND.nextInt(5);
            Font f = base.deriveFont(Font.BOLD, size);
            g.setFont(f);
            g.setColor(new Color(18 + RND.nextInt(40), 60 + RND.nextInt(50), 42 + RND.nextInt(50)));
            AffineTransform old = g.getTransform();
            int cx = 10 + i * charW + charW / 2;
            int cy = HEIGHT / 2 + 8 + RND.nextInt(5) - 2;
            double angle = (RND.nextDouble() - 0.5) * 0.5; // ±14°
            g.rotate(angle, cx, cy);
            g.drawString(s, cx - size / 3, cy);
            g.setTransform(old);
        }
        g.dispose();
        return img;
    }
}
