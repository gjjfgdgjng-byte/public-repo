# 栖境 · 中国野生动物图鉴

> 课程项目 —— 前后端不分离的 JavaWeb 工程（JSP + Servlet + JavaBean + JDBC + MySQL，MVC 分层，Maven 构建）。

「栖境」取意“栖息之地”，是一套面向公众的生态知识探索系统：收录 44 种中国国家重点保护野生动物档案，串联物种图鉴、地理分布、识别线索、生态关系、观察手账、知识竞答与数据看板，并提供一套仿 Windows 11 桌面的后台管理系统。

## 一、技术栈

| 层次 | 技术选型 |
| --- | --- |
| 前端视图 | JSP + JSTL 1.2 + 自定义标签文件（`spCard.tag` / `ico.tag`）+ 原生 HTML / CSS / JavaScript |
| 后端控制 | Servlet 4.0（`@WebServlet` 注解映射）+ Filter（编码 / 公共数据 / 登录鉴权 / 后台权限）+ Listener |
| 后端模型 | JavaBean 实体 + DAO（JDBC + PreparedStatement）+ Service 业务层，严格 MVC 分层 |
| 数据库 | MySQL 8.0（`utf8mb4`），Druid 连接池，共 13 张表 |
| 构建工具 | Maven（war，`finalName=qijing`） |
| 开发环境 | IDEA + Maven + Git + Navicat，JDK 8（兼容 JDK 11+），Tomcat 9.x |

## 二、功能模块

- **用户模块**：注册（用户名 / 昵称 / 邮箱校验，随机盐 + SHA-256 密码哈希）、登录（图形验证码）、退出登录、登录鉴权过滤器（页面未登录跳转登录页，`/api/*` 返回 401 JSON）。
- **首页**：旗舰物种轮播、物种卡片（点击弹出**水平垂直居中**的物种详情弹窗，AJAX 异步加载 `/api/species`）、平台数据统计。
- **动物图鉴**：关键词搜索、按类群 / 分布地区筛选、排序、卡片 / 列表两种视图、分页。
- **物种详情**：识别特征、栖息环境、食性、威胁与保护、冷知识、时间线、相似物种、参考资料、分布省区小地图、生态关系列表、上一个 / 下一个物种。
- **站内搜索**：跨物种名称、别名、拉丁名、分布地、保护级别的综合搜索与结果分区展示。
- **分布地图**：中国省级行政区轮廓 SVG 地图，支持缩放 / 平移，点击省份查看该省收录物种，选择物种反向高亮分布省区。
- **识物向导**：按类群、体型、体色、栖息环境、识别特征、食性等条件逐步筛选，输出按匹配度排序的候选物种；找不到结果时可提交未知动物线索（照片 + 特征描述）。
- **生态关系图谱**：以物种为中心的力导向 / 环绕式网络图，支持拖动节点、缩放画布、按关系类型过滤、点击节点切换中心物种。
- **物种对比**：最多同时对比 4 种动物，生成差异一览表；游客对比清单存 Session，登录用户持久化到数据库。
- **保护行动**：保护级别科普、IUCN 红色名录等级说明、收录物种保护概况与行动倡议。
- **数据看板**：由数据库实时统计生成的类群占比、IUCN 濒危等级分布、地区排行、食性构成等图表，支持条件筛选与 CSV 导出。
- **观察手账**：登录用户新增 / 编辑 / 删除野外观察记录，支持上传观察照片（`multipart`，≤5MB）、按关键词 / 地区筛选、统计概览。
- **知识竞答**：随机抽题（10 题）、逐题作答、自动判分、结果回顾与解析，登录用户成绩写入数据库并展示最佳成绩与历史记录。
- **我的收藏**：收藏 / 取消收藏物种，展示收藏列表与统计。
- **后台管理（Windows 11 桌面）**：管理员访问 `/admin` 进入仿 Windows 11 桌面，功能菜单作为桌面图标，双击打开对应功能窗口（管理概览、动物线索、收录动物、用户管理），支持窗口拖动 / 缩放 / 最大化 / 最小化、任务栏、开始菜单与右键菜单。
- **错误页**：404 / 500 / 405 等统一错误页面。

### 本地配置

以下说明适用于完整工程。只编译本地启动器时，在项目根目录运行 `mvn -f local-runner/pom.xml compile` 即可，无需连接数据库。

1. 准备独立的 MySQL 开发环境。**`sql/qijing.sql` 会先删除并重建 `qijing` 数据库。** 请确认目标实例中没有需要保留的同名库，再执行初始化脚本。
2. 将 `src/main/resources/db.properties.example` 复制为同目录下的 `db.properties`，填写本机数据库连接信息。Git 会忽略本机配置文件。
3. 在项目根目录运行 `mvn package`，将生成的 `target/qijing.war` 部署到 Tomcat 9。默认端口为 8080 时，访问 [栖境首页](http://localhost:8080/qijing/home)。
4. 通过注册页创建个人账号。公开版本不附带预置账号，后台管理需要管理员权限。

## 三、项目结构

```
qijing-web/
├── pom.xml                          Maven 配置（war，finalName=qijing，JDK8）
├── sql/
│   └── qijing.sql                   建库建表 + 初始数据脚本
├── local-runner/                    本地调试用内嵌 Tomcat 启动器（可选，不打进 war）
│   ├── pom.xml
│   └── src/main/java/QijingServer.java
├── src/main/
│   ├── resources/
│   │   └── db.properties.example    数据库连接与 Druid 连接池配置示例
│   ├── java/com/qijing/
│   │   ├── util/                    DBUtil、PasswordUtil、JsonUtil、PageBean、WebUtil、Dict
│   │   ├── entity/                  User、Species、Relation、Journal、Question、QuizRecord、Clue 等
│   │   ├── dao/                     UserDao、SpeciesDao、ProvinceDao、RelationDao、FavoriteDao、
│   │   │                            CompareDao、JournalDao、QuestionDao、QuizRecordDao、ClueDao 等
│   │   ├── service/                 UserService、SpeciesService、FavoriteService、CompareService、
│   │   │                            GuideService、RelationService、QuizService、JournalService、
│   │   │                            ClueService、DashboardData
│   │   ├── filter/                  EncodingFilter（UTF-8）→ CommonFilter（公共数据）→ AuthFilter（登录鉴权）
│   │   │                            / AdminFilter（后台权限与桌面重定向）
│   │   ├── listener/                AppListener（启动时把字典、省份数据放入 ServletContext，初始化连接池）
│   │   └── servlet/                 前台：Home/Catalog/Species/SpeciesApi/FavoriteApi/CompareApi/Compare/
│   │                                Search/Map/Guide/Graph/Protect/Dashboard/Journal/Quiz/Favorites/
│   │                                Login/Register/Logout/Captcha/ClueSubmit/Sitemap
│   │                                后台：AdminDashboard/AdminClue/AdminClueDetail/AdminSpecies/
│   │                                AdminSpeciesEdit/AdminUsers/AdminUserStatus
│   └── webapp/
│       ├── static/                  前台：css/styles.css、css/qijing.css、js/china-map.js、js/qijing.js、
│       │                            js/map.js、js/graph.js、images/species/*.jpg
│       │                            后台：css/win11-admin.css、js/win11-desktop.js、js/admin-embed.js、
│       │                            images/admin/win11-bloom.jpg
│       ├── uploads/journal/         手账照片上传目录
│       └── WEB-INF/
│           ├── web.xml              监听器、过滤器、欢迎页、错误页配置
│           ├── jsp/                 common(head/header/footer) + home、catalog、species、search、map、
│           │                        guide、graph、compare、protect、dashboard、journal、favorites、
│           │                        quiz、login、register、error
│           │                        admin/（desktop、dashboard、clues、clue-detail、species、
│           │                        species-edit、users、embed-head、embed-sprite、side）
│           └── tags/                ico.tag（图标）、spCard.tag（物种卡片）
```

## 四、数据库设计（库名 `qijing`，13 张表）

| 表名 | 说明 |
| --- | --- |
| `t_user` | 用户表（用户名、随机盐、SHA-256 密码、昵称、邮箱、角色、状态） |
| `t_species` | 物种档案表（44 条：分类、体型、保护级别、IUCN 等级、简介、栖息地、食性、威胁、措施、冷知识等，数组/对象字段以 JSON 文本存储） |
| `t_province` | 省级行政区表（34 条，含行政区代码） |
| `t_species_province` | 物种 — 分布省区关联表（251 条） |
| `t_species_tag` | 物种标签表（`color` / `env` / `feature` 三类标签，201 条） |
| `t_relation` | 生态关系表（捕食 / 食物 / 分类 / 栖息环境 / 共同收录地区，48 条） |
| `t_favorite` | 用户收藏表 |
| `t_compare_item` | 用户对比清单表 |
| `t_journal` | 观察手账表（含照片相对路径） |
| `t_question` | 知识竞答题库（68 题，`explain_text` 为解析） |
| `t_quiz_record` | 竞答成绩记录表 |
| `t_similar_species` | 相似物种关联表（初始化脚本有 88 条插入语句，按当前顺序预计写入 87 条。建立云豹到豹的关联时，豹的档案尚未写入。） |
| `t_clue` | 动物线索表（用户提交的未知动物照片、标题、描述、地点与处理状态 / 管理员回复） |

## 五、请求路由与分层说明

| 路径 | 方法 | 说明 |
| --- | --- | --- |
| `/`、`/home` | GET | 首页 |
| `/catalog` | GET | 动物图鉴（`q` 关键词、`group` 类群、`prov` 地区、`sort` 排序、`view` 视图、`page` 分页） |
| `/species?code=xxx` | GET | 物种详情页 |
| `/api/species?code=xxx` | GET | 物种详情 JSON（首页弹窗异步加载） |
| `/api/favorite` | POST | 收藏切换（需登录，否则 401 JSON） |
| `/api/compare` | POST | 对比清单 `toggle` / `remove` / `clear` |
| `/search` | GET | 站内搜索 |
| `/map` | GET | 分布地图（`prov`、`sp`、`group`） |
| `/guide` | GET | 识物向导分步筛选 |
| `/guide/clue` | POST | 提交未知动物线索（需登录，支持照片上传） |
| `/graph` | GET | 生态关系图谱（`center`、`types`） |
| `/compare` | GET | 物种对比页 |
| `/protect` | GET | 保护行动 |
| `/dashboard` | GET | 数据看板（`export=csv` 导出 CSV） |
| `/journal` | GET / POST(multipart) | 观察手账（需登录）新增 / 编辑 / 删除 |
| `/quiz` | GET / POST | 知识竞答流程（intro → start → step → answer → result） |
| `/favorites` | GET | 我的收藏（需登录） |
| `/login`、`/register`、`/logout` | GET / POST | 登录（含图形验证码）、注册、退出 |
| `/captcha` | GET | 登录图形验证码图片 |
| `/sitemap.xml` | GET | 站点地图 |
| `/admin` | GET | 后台 Win11 桌面（`?embed=1` 输出管理概览内容；`?path=...` / `?open=...` 自动打开对应窗口） |
| `/admin/clues` | GET | 动物线索列表（搜索、状态筛选） |
| `/admin/clue` | GET / POST | 线索详情查看与鉴定处理 |
| `/admin/species` | GET | 收录动物列表（搜索、类群筛选、分页） |
| `/admin/species/edit` | GET / POST | 编辑物种档案 |
| `/admin/users` | GET | 用户管理（搜索、状态筛选） |
| `/admin/user/status` | POST | 启用 / 禁用普通用户账号 |

请求处理链路：`EncodingFilter`（统一 UTF-8）→ `CommonFilter`（注入 `ctx / loginUser / cmpCount / favCount / favIds / cmpIds / activeNav`）→ `AuthFilter`（保护 `/favorites`、`/journal`、`/api/favorite`、`/guide/clue`）→ `AdminFilter`（保护 `/admin/*`；非内嵌 GET 自动重定向到桌面并定位到对应功能窗口）→ Servlet（Controller）→ Service → DAO（JDBC 访问 MySQL）→ 转发 JSP 渲染（View）。

## 六、后台管理系统（Windows 11 风格桌面）

管理员登录后访问 `/admin`，不再进入传统侧边栏后台，而是进入一个仿 Windows 11 的桌面环境（参考 SkirtOS 交互，纯原生 JSP + CSS + JS 实现，不引入前端框架）：

- **桌面**：Windows 11 Bloom 壁纸、左列桌面应用图标（管理概览 / 动物线索 / 收录动物 / 用户管理 / 返回前台首页 / 退出登录），图标可拖动、框选、右键菜单、双击打开对应功能窗口，位置保存在浏览器 `localStorage`。
- **窗口**：功能页以 iframe 形式嵌入可拖动、八向缩放、最大化 / 最小化 / 关闭的窗口，支持拖到屏幕边缘半屏 / 四分屏吸附、标题栏双击最大化；底部任务栏显示已打开应用与运行状态。
- **开始菜单**：搜索应用、已固定应用、推荐项目（待处理线索 / 收录动物 / 注册用户 / 已鉴定线索，来自数据库实时统计）与退出登录确认。
- **后台功能**：管理概览（数据统计 + 最新线索 / 最新用户）、动物线索（搜索、状态筛选）、线索详情与处理、收录动物（搜索 / 类群筛选 / 分页）、物种档案编辑、用户管理（搜索 / 状态筛选 / 启用禁用）。
- **兼容旧地址**：直接访问 `/admin/clues`、`/admin/species`、`/admin/species/edit?id=1` 等原后台地址时，`AdminFilter` 会重定向到 `/admin?path=...`，桌面自动打开对应功能窗口并保留原查询参数（如 `/admin/clues?status=pending` 会打开“动物线索”窗口并筛选待处理）。
- **内嵌页约定**：功能页带 `?embed=1` 时只输出纯内容（`body.w11-embed`），不加载前台 `styles.css` 与旧 `admin.css`；`admin-embed.js` 会自动为页内链接与表单补 `embed=1`，并把站内前台链接改为整页跳转。
- **关键文件**：
  - `src/main/webapp/WEB-INF/jsp/admin/desktop.jsp`（桌面外壳 + SVG 图标符号）
  - `.../jsp/admin/embed-head.jsp`、`embed-sprite.jsp`（内嵌功能页公共头与图标精灵）
  - `.../jsp/admin/dashboard.jsp`、`clues.jsp`、`clue-detail.jsp`、`species.jsp`、`species-edit.jsp`、`users.jsp`
  - `src/main/webapp/static/css/win11-admin.css`（桌面外壳 + 内嵌页 Fluent 风格）
  - `src/main/webapp/static/js/win11-desktop.js`（桌面 / 窗口 / 开始菜单 / 任务栏逻辑）
  - `src/main/webapp/static/js/admin-embed.js`（内嵌页链接与表单自动补 `embed=1`）
  - `src/main/webapp/static/images/admin/win11-bloom.jpg`（壁纸，加载失败时回退 CSS 渐变）
  - 服务端：`AdminFilter`（非 embed 的 GET 统一重定向桌面）、`AdminDashboardServlet`（按 `embed` 参数分发桌面或概览）、`WebUtil.embedSuffix(req)`（POST 重定向后保留 `embed=1`）。
