import org.apache.catalina.Context;
import org.apache.catalina.startup.Tomcat;

import java.io.File;

/**
 * 使用内嵌 Tomcat 运行栖境 Web 应用。
 *
 * 用法：
 *   java -Dfile.encoding=UTF-8 -cp ... QijingServer [docBase] [port] [baseDir]
 * 默认值：docBase 自动查找 qijing-web/target/qijing，port=8080，上下文路径=/qijing。
 * 启动成功后访问：http://localhost:8080/qijing/home
 */
public class QijingServer {

    public static void main(String[] args) throws Exception {
        File projectDir = locateProjectDir();
        String docBase = args.length > 0 ? args[0] : locateDocBase(projectDir);
        if (!new File(docBase).isDirectory()) {
            System.err.println("[栖境] 未找到展开的 Web 应用目录：" + docBase);
            System.err.println("[栖境] 请先在 qijing-web 目录执行：mvn package -DskipTests，然后尝试启动。");
            System.exit(1);
        }
        String portEnv = System.getenv("QIJING_PORT");
        int port = args.length > 1 ? Integer.parseInt(args[1]) : (portEnv == null || portEnv.isEmpty() ? 8080 : Integer.parseInt(portEnv));
        File base = args.length > 2
                ? new File(args[2])
                : new File(System.getProperty("java.io.tmpdir"), "qijing-tomcat-base");
        base.mkdirs();

        Tomcat tomcat = new Tomcat();
        tomcat.setBaseDir(base.getAbsolutePath());
        tomcat.setPort(port);
        tomcat.getConnector();
        Context ctx = tomcat.addWebapp("/qijing", new File(docBase).getAbsolutePath());
        tomcat.start();
        System.out.println("========================================================");
        System.out.println("  Qijing · Embedded Tomcat " + org.apache.catalina.util.ServerInfo.getServerInfo() + " started");
        System.out.println("  Web root : " + new File(docBase).getAbsolutePath());
        System.out.println("  URL      : http://localhost:" + port + "/qijing/home");
        System.out.println("  Stop     : press Ctrl + C in this window");
        System.out.println("========================================================");
        tomcat.getServer().await();
    }

    /** 定位 qijing-web 工程目录（包含 pom.xml 与 target/qijing 的目录） */
    private static File locateProjectDir() {
        String userDir = System.getProperty("user.dir");
        File[] candidates = new File[]{
                new File(userDir),
                new File(userDir, "qijing-web"),
                new File(userDir).getParentFile(),
                new File(new File(userDir).getParentFile() == null ? userDir : new File(userDir).getParentFile().getPath(), "qijing-web")
        };
        for (File c : candidates) {
            if (c != null && new File(c, "target/qijing").isDirectory()) {
                return c;
            }
        }
        for (File c : candidates) {
            if (c != null && new File(c, "pom.xml").isFile() && new File(c, "src/main/webapp").isDirectory()) {
                return c;
            }
        }
        return new File(userDir);
    }

    private static String locateDocBase(File projectDir) {
        String prop = System.getProperty("qijing.docbase");
        if (prop != null && !prop.trim().isEmpty()) {
            return prop;
        }
        File exploded = new File(projectDir, "target/qijing");
        if (exploded.isDirectory()) {
            return exploded.getAbsolutePath();
        }
        return new File(projectDir, "../target/qijing").getAbsolutePath();
    }
}
