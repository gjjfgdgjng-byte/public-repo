-- ============================================================
-- 栖境 · 中国野生动物图鉴与生态知识探索系统 数据库初始化脚本
-- 数据库：qijing  字符集：utf8mb4  引擎：InnoDB
-- 用法：mysql -uroot -p < qijing.sql   或在 Navicat 中运行本脚本
-- ============================================================
SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;
DROP DATABASE IF EXISTS qijing;
CREATE DATABASE qijing DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
USE qijing;

-- 1. 用户表
CREATE TABLE t_user (
  id INT NOT NULL AUTO_INCREMENT COMMENT '用户ID',
  username VARCHAR(30) NOT NULL COMMENT '登录名',
  password VARCHAR(128) NOT NULL COMMENT '加盐SHA-256密码',
  salt VARCHAR(32) NOT NULL COMMENT '随机盐',
  nickname VARCHAR(40) DEFAULT NULL COMMENT '昵称',
  email VARCHAR(80) DEFAULT NULL COMMENT '邮箱',
  role VARCHAR(10) NOT NULL DEFAULT 'user' COMMENT '角色：user/admin',
  status TINYINT NOT NULL DEFAULT 1 COMMENT '状态：1启用 0禁用',
  create_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uk_user_username (username)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户表';

-- 2. 物种档案表
CREATE TABLE t_species (
  id INT NOT NULL AUTO_INCREMENT,
  code VARCHAR(40) NOT NULL COMMENT '物种编码（英文标识）',
  zh VARCHAR(40) NOT NULL COMMENT '中文名',
  en VARCHAR(80) DEFAULT NULL COMMENT '英文名',
  latin VARCHAR(120) DEFAULT NULL COMMENT '拉丁学名',
  pinyin VARCHAR(60) DEFAULT NULL COMMENT '拼音',
  aliases TEXT COMMENT '别名（JSON数组）',
  class_name VARCHAR(30) DEFAULT NULL COMMENT '纲',
  order_name VARCHAR(30) DEFAULT NULL COMMENT '目',
  family VARCHAR(30) DEFAULT NULL COMMENT '科',
  size VARCHAR(10) DEFAULT NULL COMMENT '体型：小型/中型/大型',
  protection VARCHAR(10) DEFAULT NULL COMMENT '国家保护级别',
  iucn VARCHAR(4) DEFAULT NULL COMMENT 'IUCN等级',
  diet_type VARCHAR(10) DEFAULT NULL COMMENT '食性类型',
  intro VARCHAR(500) DEFAULT NULL COMMENT '简介',
  body_len VARCHAR(60) DEFAULT NULL COMMENT '体长/翅展',
  body_weight VARCHAR(60) DEFAULT NULL COMMENT '体重',
  body_extra VARCHAR(60) DEFAULT NULL COMMENT '尾长/翼展等',
  body_life VARCHAR(80) DEFAULT NULL COMMENT '寿命',
  appearance TEXT COMMENT '识别特征（JSON数组）',
  habitat TEXT COMMENT '栖息环境',
  diet TEXT COMMENT '食性描述',
  activity TEXT COMMENT '活动规律',
  threats TEXT COMMENT '生存威胁（JSON数组）',
  measures TEXT COMMENT '保护措施（JSON数组）',
  facts TEXT COMMENT '趣味知识（JSON数组）',
  refs TEXT COMMENT '参考资料（JSON数组）',
  timeline TEXT COMMENT '繁殖与成长时间轴（JSON数组）',
  image VARCHAR(80) DEFAULT NULL COMMENT '图片文件名',
  PRIMARY KEY (id),
  UNIQUE KEY uk_species_code (code),
  KEY idx_species_class (class_name),
  KEY idx_species_protection (protection),
  KEY idx_species_iucn (iucn)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='物种档案表';

-- 3. 省级行政区字典表
CREATE TABLE t_province (
  code VARCHAR(4) NOT NULL COMMENT '行政区划代码',
  name VARCHAR(20) NOT NULL COMMENT '名称',
  PRIMARY KEY (code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='省级行政区字典表';

-- 4. 物种分布省区关联表
CREATE TABLE t_species_province (
  id INT NOT NULL AUTO_INCREMENT,
  species_id INT NOT NULL,
  province_code VARCHAR(4) NOT NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uk_sp_prov (species_id, province_code),
  KEY idx_sp_prov_prov (province_code),
  CONSTRAINT fk_sp_prov_species FOREIGN KEY (species_id) REFERENCES t_species (id) ON DELETE CASCADE,
  CONSTRAINT fk_sp_prov_province FOREIGN KEY (province_code) REFERENCES t_province (code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='物种分布省区关联表';

-- 5. 物种标签关联表（体色/栖息环境/识别特征）
CREATE TABLE t_species_tag (
  id INT NOT NULL AUTO_INCREMENT,
  species_id INT NOT NULL,
  tag_type VARCHAR(10) NOT NULL COMMENT 'color/env/feature',
  tag_name VARCHAR(30) NOT NULL,
  PRIMARY KEY (id),
  KEY idx_tag_species (species_id),
  KEY idx_tag_type_name (tag_type, tag_name),
  CONSTRAINT fk_tag_species FOREIGN KEY (species_id) REFERENCES t_species (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='物种标签关联表';

-- 6. 生态关系表
CREATE TABLE t_relation (
  id INT NOT NULL AUTO_INCREMENT,
  species_a_id INT NOT NULL,
  species_b_id INT NOT NULL,
  rel_type VARCHAR(20) NOT NULL COMMENT 'predation/food/taxon/habitat/region',
  note VARCHAR(500) DEFAULT NULL,
  PRIMARY KEY (id),
  KEY idx_rel_a (species_a_id),
  KEY idx_rel_b (species_b_id),
  CONSTRAINT fk_rel_a FOREIGN KEY (species_a_id) REFERENCES t_species (id) ON DELETE CASCADE,
  CONSTRAINT fk_rel_b FOREIGN KEY (species_b_id) REFERENCES t_species (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='生态关系表';

-- 7. 收藏表
CREATE TABLE t_favorite (
  id INT NOT NULL AUTO_INCREMENT,
  user_id INT NOT NULL,
  species_id INT NOT NULL,
  create_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uk_fav_user_species (user_id, species_id),
  KEY idx_fav_species (species_id),
  CONSTRAINT fk_fav_user FOREIGN KEY (user_id) REFERENCES t_user (id) ON DELETE CASCADE,
  CONSTRAINT fk_fav_species FOREIGN KEY (species_id) REFERENCES t_species (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='物种收藏表';

-- 8. 对比清单表
CREATE TABLE t_compare_item (
  id INT NOT NULL AUTO_INCREMENT,
  user_id INT NOT NULL,
  species_id INT NOT NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uk_cmp_user_species (user_id, species_id),
  CONSTRAINT fk_cmp_user FOREIGN KEY (user_id) REFERENCES t_user (id) ON DELETE CASCADE,
  CONSTRAINT fk_cmp_species FOREIGN KEY (species_id) REFERENCES t_species (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='物种对比清单表';

-- 9. 观察手账表
CREATE TABLE t_journal (
  id INT NOT NULL AUTO_INCREMENT,
  user_id INT NOT NULL,
  species_id INT DEFAULT NULL,
  obs_date DATE DEFAULT NULL,
  province_code VARCHAR(4) DEFAULT NULL,
  obs_count INT DEFAULT 1,
  weather VARCHAR(10) DEFAULT NULL,
  behavior VARCHAR(30) DEFAULT NULL,
  note TEXT,
  photo_path VARCHAR(255) DEFAULT NULL,
  create_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  update_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_journal_user (user_id),
  CONSTRAINT fk_journal_user FOREIGN KEY (user_id) REFERENCES t_user (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='观察手账表';

-- 10. 题库表
CREATE TABLE t_question (
  id INT NOT NULL AUTO_INCREMENT,
  qtype VARCHAR(20) NOT NULL COMMENT '题型分类',
  question VARCHAR(300) NOT NULL,
  options TEXT NOT NULL COMMENT '选项（JSON数组：[{t,ok}]）',
  answer INT NOT NULL COMMENT '正确选项下标（从0开始）',
  explain_text VARCHAR(500) DEFAULT NULL,
  source VARCHAR(10) NOT NULL DEFAULT 'system',
  create_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='知识答题题库表';

-- 11. 答题记录表
CREATE TABLE t_quiz_record (
  id INT NOT NULL AUTO_INCREMENT,
  user_id INT NOT NULL,
  score INT NOT NULL,
  correct_count INT NOT NULL,
  total_count INT NOT NULL,
  detail TEXT,
  create_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_quiz_user (user_id),
  CONSTRAINT fk_quiz_user FOREIGN KEY (user_id) REFERENCES t_user (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='答题记录表';

-- 12. 相似物种关联表
CREATE TABLE t_similar_species (
  id INT NOT NULL AUTO_INCREMENT,
  species_id INT NOT NULL,
  similar_species_id INT NOT NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uk_similar (species_id, similar_species_id),
  CONSTRAINT fk_similar_a FOREIGN KEY (species_id) REFERENCES t_species (id) ON DELETE CASCADE,
  CONSTRAINT fk_similar_b FOREIGN KEY (similar_species_id) REFERENCES t_species (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='相似物种关联表';

-- ---------------------------- 用户动物线索（识物向导提交 / 后台处理） ----------------------------
CREATE TABLE t_clue (
  id INT NOT NULL AUTO_INCREMENT,
  user_id INT NOT NULL COMMENT '提交用户ID',
  title VARCHAR(80) NOT NULL COMMENT '线索标题 / 暂定称呼',
  photo_path VARCHAR(255) DEFAULT NULL COMMENT '线索照片相对路径',
  province_code VARCHAR(4) DEFAULT NULL COMMENT 'Observed 省级行政区代码',
  location VARCHAR(120) DEFAULT NULL COMMENT '具体发现地点',
  obs_date DATE DEFAULT NULL COMMENT '观察日期',
  habitat VARCHAR(40) DEFAULT NULL COMMENT '栖息环境',
  body_size VARCHAR(20) DEFAULT NULL COMMENT '体型大小',
  animal_group VARCHAR(20) DEFAULT NULL COMMENT '动物类群',
  colors VARCHAR(255) DEFAULT NULL COMMENT '主要体色（JSON数组）',
  features VARCHAR(600) DEFAULT NULL COMMENT '识别特征（JSON数组）',
  description TEXT COMMENT '详细描述',
  contact VARCHAR(80) DEFAULT NULL COMMENT '联系方式',
  status VARCHAR(16) NOT NULL DEFAULT 'pending' COMMENT 'pending待处理 processing处理中 resolved已鉴定 rejected未采纳',
  admin_reply TEXT COMMENT '管理员处理回复',
  result_species_id INT DEFAULT NULL COMMENT '鉴定结果对应物种ID',
  handled_by INT DEFAULT NULL COMMENT '处理管理员ID',
  handle_time DATETIME DEFAULT NULL COMMENT '处理时间',
  create_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  update_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_clue_user (user_id),
  KEY idx_clue_status (status),
  KEY idx_clue_time (create_time),
  KEY idx_clue_species (result_species_id),
  CONSTRAINT fk_clue_user FOREIGN KEY (user_id) REFERENCES t_user (id) ON DELETE CASCADE,
  CONSTRAINT fk_clue_species FOREIGN KEY (result_species_id) REFERENCES t_species (id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户动物线索表';


-- 公开版不预置账号，请在注册页创建个人账号。

-- ---------------------------- 省级行政区 ----------------------------
INSERT INTO t_province (code, name) VALUES ('11', '北京');
INSERT INTO t_province (code, name) VALUES ('12', '天津');
INSERT INTO t_province (code, name) VALUES ('13', '河北');
INSERT INTO t_province (code, name) VALUES ('14', '山西');
INSERT INTO t_province (code, name) VALUES ('15', '内蒙古');
INSERT INTO t_province (code, name) VALUES ('21', '辽宁');
INSERT INTO t_province (code, name) VALUES ('22', '吉林');
INSERT INTO t_province (code, name) VALUES ('23', '黑龙江');
INSERT INTO t_province (code, name) VALUES ('31', '上海');
INSERT INTO t_province (code, name) VALUES ('32', '江苏');
INSERT INTO t_province (code, name) VALUES ('33', '浙江');
INSERT INTO t_province (code, name) VALUES ('34', '安徽');
INSERT INTO t_province (code, name) VALUES ('35', '福建');
INSERT INTO t_province (code, name) VALUES ('36', '江西');
INSERT INTO t_province (code, name) VALUES ('37', '山东');
INSERT INTO t_province (code, name) VALUES ('41', '河南');
INSERT INTO t_province (code, name) VALUES ('42', '湖北');
INSERT INTO t_province (code, name) VALUES ('43', '湖南');
INSERT INTO t_province (code, name) VALUES ('44', '广东');
INSERT INTO t_province (code, name) VALUES ('45', '广西');
INSERT INTO t_province (code, name) VALUES ('46', '海南');
INSERT INTO t_province (code, name) VALUES ('50', '重庆');
INSERT INTO t_province (code, name) VALUES ('51', '四川');
INSERT INTO t_province (code, name) VALUES ('52', '贵州');
INSERT INTO t_province (code, name) VALUES ('53', '云南');
INSERT INTO t_province (code, name) VALUES ('54', '西藏');
INSERT INTO t_province (code, name) VALUES ('61', '陕西');
INSERT INTO t_province (code, name) VALUES ('62', '甘肃');
INSERT INTO t_province (code, name) VALUES ('63', '青海');
INSERT INTO t_province (code, name) VALUES ('64', '宁夏');
INSERT INTO t_province (code, name) VALUES ('65', '新疆');
INSERT INTO t_province (code, name) VALUES ('71', '台湾');
INSERT INTO t_province (code, name) VALUES ('81', '香港');
INSERT INTO t_province (code, name) VALUES ('82', '澳门');

-- ---------------------------- 物种档案 ----------------------------
INSERT INTO t_species (code, zh, en, latin, pinyin, aliases, class_name, order_name, family, size, protection, iucn, diet_type, intro, body_len, body_weight, body_extra, body_life, appearance, habitat, diet, activity, threats, measures, facts, refs, timeline, image) VALUES ('panda', '大熊猫', 'Giant Panda', 'Ailuropoda melanoleuca', 'daxiongmao', '["熊猫","竹熊","食铁兽"]', '哺乳纲', '食肉目', '熊科', '大型', '国家一级', 'VU', '植食性', '中国特有的旗舰物种，以黑白分明的外表和几乎只吃竹子的习性闻名于世，是自然保护的象征。', '体长 120–190 cm', '体重 70–125 kg', '尾长 10–15 cm', '野外约 20 年，圈养可超 30 年', '["体型圆润粗壮，肩高约 65–75 厘米，头部圆大，吻部短而宽。","眼周、耳朵与四肢为黑色，躯干与脸部为白色，形成标志性的“黑白礼服”配色。","前掌有一块特化的腕骨（“伪拇指”），能够灵活握持竹竿；幼崽出生时仅约 100 克，呈粉红色。"]', '栖息于海拔 1200–3400 米的山地竹林，气候凉爽湿润，林下有茂密箭竹或巴山木竹。野生种群分布在四川、陕西、甘肃三省的秦岭、岷山、邛崃山、大相岭、小相岭与凉山等山系。', '高度特化的植食者，食物中约 99% 为竹子（不同季节取食竹笋、竹叶与竹秆），偶尔食用野果、嫩草或动物残骸。', '晨昏活动为主，每天进食时间长达 10–14 小时，其余时间多在倒木或岩洞附近休息，不冬眠，以气味标记维持领域。', '["栖息地破碎化：公路、采伐与村寨把野生种群分割成互不连通的孤立小群体。","竹子大面积开花枯死带来的食物短缺风险。","气候变化可能导致竹林向更高海拔退缩。"]', '["建立大熊猫国家公园，整合川陕甘三省的栖息地并打通生态廊道。","持续开展野外种群监测与红外相机调查，实施栖息地修复与竹林抚育。","加强圈养繁育与野化放归研究，严格控制放归个体来源。"]', '["大熊猫属于食肉目，消化道仍是典型的食肉动物结构，因此只能靠“多吃、快排”从竹子中获取足够能量。","20 世纪下半叶我国启动大熊猫保护工程，世界自然基金会（WWF）自 1961 年起以大熊猫作为会徽。"]', '["《国家重点保护野生动物名录》（2021年）","IUCN Red List: Ailuropoda melanoleuca（VU）","国家林业和草原局：大熊猫国家公园资料"]', '[{"stage":"幼崽出生","time":"8–9 月","desc":"每胎 1–2 仔，幼崽仅约 100 克，全身粉红、眼睛未睁，在洞穴中由母兽搂抱保温。"},{"stage":"快速成长","time":"1–5 月龄","desc":"约 1 月龄睁眼并长出黑白毛，4–5 月龄开始学爬行与啃咬竹笋。"},{"stage":"独立生活","time":"1.5–2 岁","desc":"跟随母亲学习觅食与选择栖息地，之后离开母兽建立自己的家域。"},{"stage":"性成熟","time":"5.5–7 岁","desc":"进入繁殖期，多在春季发情交配，妊娠期约 3–5 个月。"}]', 'panda.jpg');
INSERT INTO t_species (code, zh, en, latin, pinyin, aliases, class_name, order_name, family, size, protection, iucn, diet_type, intro, body_len, body_weight, body_extra, body_life, appearance, habitat, diet, activity, threats, measures, facts, refs, timeline, image) VALUES ('snowleopard', '雪豹', 'Snow Leopard', 'Panthera uncia', 'xuebao', '["艾叶豹","荷叶豹","雪豹子"]', '哺乳纲', '食肉目', '猫科', '大型', '国家一级', 'VU', '肉食性', '“雪山之王”，栖息于亚洲中部的高山裸岩与雪线附近，是高原生态系统健康的重要指示物种。', '体长 90–130 cm', '体重 22–55 kg', '尾长 80–100 cm', '野外约 10–12 年', '["全身灰白色底毛上散布深灰色环状斑块（玫瑰斑），是雪地中的天然伪装。","尾巴又粗又长，几乎与体长相当，既能保持平衡，也可在寒冷时裹住口鼻保暖。","四肢粗壮、脚掌宽大，掌下覆毛如雪鞋；鼻腔宽大，利于加热吸入的冷空气。"]', '活动于海拔 2500–5500 米的高山裸岩、高山草甸与雪线附近，偏好地形崎岖的峭壁与山脊。我国主要分布于新疆、西藏、青海、甘肃、四川、内蒙古与宁夏贺兰山等地。', '顶级捕食者，主要捕食岩羊、北山羊等高山有蹄类，也捕食旱獭、鼠兔、岩羊幼崽，食物短缺时会进入牧民畜圈。', '独居，晨昏与夜间活动较频繁，白天常在岩台或山脊晒太阳；每只个体拥有数百平方公里的家域，善于借助岩石隐蔽伏击猎物。', '["偷猎与非法贸易（皮张、骨骼）仍时有发生。","高原矿业、道路建设与放牧家犬带来的栖息地挤压和冲突。","气候变化导致雪线上升，猎物分布随之改变。"]', '["在三江源、祁连山、羌塘等地设立保护地并开展网格化红外监测。","推行社区共管与防狼措施（如加固畜圈），减少人兽冲突。","开展跨境保护合作，建立雪豹分布与种群数据库。"]', '["雪豹不能像狮、虎那样发出吼声，主要靠低吼、咕噜声和气味进行交流。","我国是世界上雪豹分布范围最广的国家，四川、青海、甘肃等地都有稳定的红外影像记录。"]', '["《国家重点保护野生动物名录》（2021年）","IUCN Red List: Panthera uncia（VU）","国家林业和草原局：雪豹保护相关资料"]', '[{"stage":"交配","time":"1–3 月","desc":"雌雄短暂相伴，妊娠期约 90–100 天。"},{"stage":"产仔","time":"5–6 月","desc":"在岩洞或石隙中产 1–4 仔，幼崽约 300–400 克，闭眼出生。"},{"stage":"学习捕猎","time":"2–3 月龄起","desc":"幼崽在洞口活动，跟随母兽学习潜行与捕猎，约 1 岁开始尝试独立捕食。"},{"stage":"独立扩散","time":"18–22 月龄","desc":"离开母兽，寻找未被占据的高山领地。"}]', 'snowleopard.jpg');
INSERT INTO t_species (code, zh, en, latin, pinyin, aliases, class_name, order_name, family, size, protection, iucn, diet_type, intro, body_len, body_weight, body_extra, body_life, appearance, habitat, diet, activity, threats, measures, facts, refs, timeline, image) VALUES ('redcrown', '丹顶鹤', 'Red-crowned Crane', 'Grus japonensis', 'dandinghe', '["仙鹤","白鹤","红顶鹤"]', '鸟纲', '鹤形目', '鹤科', '大型', '国家一级', 'VU', '杂食性', '体态优雅的大型涉禽，头顶一点鲜红，自古被誉为“仙鹤”，是东亚湿地生态系统的旗舰物种。', '体长 140–160 cm', '体重 4–10 kg', '翼展约 220–250 cm', '野外约 20–30 年', '["全身羽毛以洁白为主，颈部和飞羽为黑色，站立时如身着黑白礼服的绅士。","裸露的头顶呈鲜红色，眼后至枕部有一条白色枕带，嘴长而尖。","腿长而纤细，胫部裸露呈黑色，后趾较小而位置高，适于行走和涉水。"]', '繁殖于芦苇、乌拉草茂密的沼泽湿地，越冬于沿海滩涂、河口、湖泊和稻田。我国分布于黑龙江（扎龙、三江平原）、吉林（向海）、内蒙古、辽宁、山东（黄河三角洲）以及江苏（盐城）等地。', '杂食性，取食水生植物的根茎、种子，以及鱼、虾、螺、昆虫、蛙类等，食物种类随季节和湿地环境变化。', '白天在湿地觅食、理羽；每年秋季南迁至沿海湿地越冬，春季北返繁殖。繁殖期以清脆响亮的鸣叫和“对舞”维系配偶关系，形成稳定的“一夫一妻”制。', '["湿地开垦与水资源开发导致繁殖地和越冬地缩减。","越冬地人为干扰、食物短缺与农药残留带来的中毒风险。","偶发的非法捕猎与禽流感等疫病。"]', '["建立扎龙、向海、盐城等自然保护区并实施湿地补水与退耕还湿。","开展越冬种群同步调查与卫星追踪监测。","在迁徙通道上加强巡护，严惩猎捕候鸟的行为。"]', '["丹顶鹤的“红顶”并非羽毛，而是裸露的皮肤，兴奋时充血会显得更红。","鹤类需要通过“舞蹈”和鸣叫建立感情，丹顶鹤的双鹤对鸣常被认为是和谐美好的象征。"]', '["《国家重点保护野生动物名录》（2021年）","IUCN Red List: Grus japonensis（VU）","中国鸟类学会：中国鹤类保护资料"]', '[{"stage":"迁抵繁殖地","time":"3–4 月","desc":"成对返回扎龙等北方沼泽湿地，在芦苇深处筑巢，每窝产卵 2 枚。"},{"stage":"孵化","time":"约 31–33 天","desc":"雌雄轮流孵卵，雏鸟出壳后数小时即可站立，属于早成鸟。"},{"stage":"育雏学飞","time":"6–9 月","desc":"亲鸟喂食小鱼、昆虫，雏鸟约 2 月龄开始练飞，秋季跟随鹤群练习迁徙。"},{"stage":"南迁越冬","time":"10–11 月","desc":"集群南迁至江苏盐城、山东黄河三角洲等沿海湿地越冬，次年 3 月北返。"}]', 'redcrown.jpg');
INSERT INTO t_species (code, zh, en, latin, pinyin, aliases, class_name, order_name, family, size, protection, iucn, diet_type, intro, body_len, body_weight, body_extra, body_life, appearance, habitat, diet, activity, threats, measures, facts, refs, timeline, image) VALUES ('tiger', '东北虎', 'Siberian Tiger', 'Panthera tigris altaica', 'dongbeihu', '["西伯利亚虎","满洲虎","阿穆尔虎"]', '哺乳纲', '食肉目', '猫科', '大型', '国家一级', 'EN', '肉食性', '现存体型最大的猫科动物，主要分布于我国东北的长白山、完达山与老爷岭林区，是温带针阔混交林的顶级捕食者。', '体长 180–230 cm', '体重 180–300 kg（雄性）', '尾长约 100 cm', '野外约 15 年，圈养可超 20 年', '["毛色橙黄，遍布黑色横纹，腹面与颊部为白色；冬毛比夏毛更长更厚，适应严寒。","额头黑纹常呈“王”字形，耳朵短圆，吻部短而宽，犬齿粗大。","雄虎体型明显大于雌虎，掌垫宽大，爪可伸缩，林间行动几乎无声。"]', '栖息于红松阔叶混交林和针阔混交林中，要求有充足的猎物（马鹿、野猪、狍）与隐蔽环境。我国主要分布于吉林、黑龙江东部山区，是东北虎豹国家公园的核心区域。', '典型的肉食动物，主要捕食马鹿、野猪、狍等大中型有蹄类，也捕食小型兽类，偶尔捕食家畜。', '多独居，晨昏和夜间活动频繁，依靠潜伏接近和短距离突袭捕猎；家域范围常达数百至上千平方公里，会沿山脊和林间道路巡查领地。', '["历史上森林采伐与路网建设导致栖息地缩减和破碎化。","猎物数量不足引发的人虎冲突与报复性猎杀。","盗猎风险及套猎工具的误伤。"]', '["设立东北虎豹国家公园，连通中俄边境的虎豹栖息地。","实施天然林保护与猎物恢复工程，开展有蹄类资源监测。","为周边村屯建立预警与补偿机制，化解人虎冲突。"]', '["每只东北虎的条纹独一无二，如同指纹，可用于个体识别。","我国东北虎豹国家公园内野生东北虎数量已恢复至数十只，并记录到“一家四口”同框的珍贵画面。"]', '["《国家重点保护野生动物名录》（2021年）","IUCN Red List: Panthera tigris（EN）","东北虎豹国家公园管理局资料"]', '[{"stage":"交配与妊娠","time":"全年可繁殖","desc":"雌虎妊娠期约 103 天，多在隐蔽的岩穴或密林灌丛中产仔。"},{"stage":"产仔","time":"每胎 2–4 仔","desc":"幼虎出生时约 1 千克，7–10 天睁眼，前两个月几乎不离巢穴。"},{"stage":"学捕猎","time":"3–6 月龄","desc":"随母虎外出，模仿扑击与隐蔽，逐渐尝试参与捕猎。"},{"stage":"独立生活","time":"2–3 岁","desc":"离开母虎扩散，雄性迁移距离更远，需要寻找数百平方公里的领地。"}]', 'tiger.jpg');
INSERT INTO t_species (code, zh, en, latin, pinyin, aliases, class_name, order_name, family, size, protection, iucn, diet_type, intro, body_len, body_weight, body_extra, body_life, appearance, habitat, diet, activity, threats, measures, facts, refs, timeline, image) VALUES ('goldenmonkey', '川金丝猴', 'Golden Snub-nosed Monkey', 'Rhinopithecus roxellana', 'chuanjinsihou', '["仰鼻猴","金丝猴","蓝面猴"]', '哺乳纲', '灵长目', '猴科', '中型', '国家一级', 'EN', '植食性', '中国特有的珍稀灵长类动物，身披金黄色长毛，面孔呈淡蓝色，成群生活在高山森林之中。', '体长 57–76 cm', '体重 15–35 kg（雄性）', '尾长 51–80 cm', '约 20–25 年', '["肩部、四肢外侧和尾部覆盖金黄色的长毛，成年雄性尤为浓密，在阳光下如披金丝。","面部裸露呈淡蓝色，鼻孔朝天（仰鼻），嘴角至面颊为红色，嘴唇厚实。","尾巴长于或近于体长，雌性体型明显小于雄性，幼崽毛色较淡。"]', '栖息于海拔 1500–3500 米的针阔混交林和亚高山暗针叶林，随季节在山谷与山脊之间做垂直迁移。分布于四川、陕西、甘肃、湖北四省的大巴山、秦岭、岷山及神农架等地。', '以植物性食物为主，取食树叶、芽、花、果实、树皮和地衣，不同季节取食部位有所变化。', '昼行性，白天在林冠层活动与觅食，夜间集中栖息于高大乔木的枝丫上；社群为一个雄猴带领多个雌猴的“一雄多雌”单元，多个单元再组成大群，清晨常有响亮的群内呼唤。', '["栖息地破碎化与低海拔森林采伐。","旅游开发和人类活动带来的干扰。","种群间基因交流受限，小种群面临近交风险。"]', '["在神农架、白河、周至、唐家河等地建立保护区网络。","实施天然林保护和退化栖息地植被恢复。","开展种群遗传学监测与社区生态旅游规范管理。"]', '["川金丝猴“朝天鼻”可减少高原寒冷空气对鼻腔黏膜的刺激。","秦岭的川金丝猴为大巴山、秦岭、岷山一带的独立亚种分化，是研究灵长类社会行为的重要对象。"]', '["《国家重点保护野生动物名录》（2021年）","IUCN Red List: Rhinopithecus roxellana（EN）","《中国动物志》· 兽纲（灵长目）"]', '[{"stage":"出生","time":"3–5 月","desc":"每胎 1 仔，初生幼猴毛色灰暗，约 1 周后开始抓握母猴腹部的毛发。"},{"stage":"成长","time":"0–1 岁","desc":"母猴哺乳约 1 年，幼猴在族群中由多名雌猴共同照料（“阿姨行为”）。"},{"stage":"亚成体","time":"2–4 岁","desc":"学习取食树叶与树皮、攀爬与群体交流；雄性亚成体需离开出生群。"},{"stage":"性成熟","time":"雌性约 4–5 岁，雄性约 5–7 岁","desc":"雄性通过竞争获得带领“一雄多雌”单元的资格。"}]', 'goldenmonkey.jpg');
INSERT INTO t_species (code, zh, en, latin, pinyin, aliases, class_name, order_name, family, size, protection, iucn, diet_type, intro, body_len, body_weight, body_extra, body_life, appearance, habitat, diet, activity, threats, measures, facts, refs, timeline, image) VALUES ('ibis', '朱鹮', 'Crested Ibis', 'Nipponia nippon', 'zhuhuan', '["朱鹭","红鹤","东方宝石"]', '鸟纲', '鹈形目', '鹮科', '中型', '国家一级', 'EN', '肉食性', '被誉为“东方宝石”的濒危鸟类，曾一度被认为野外灭绝，经数十年保护，种群从 7 只逐步恢复壮大。', '体长 55–78 cm', '体重约 1.4–1.9 kg', '翼展约 130–140 cm', '野外约 10–15 年', '["全身羽毛以白色为主，繁殖期颈部、背部羽毛常染上淡灰褐色。","面部裸露呈鲜红色，长而弯曲的黑色嘴向下弧形，腿细长呈橙红色。","枕部有延长下垂的冠羽，飞行时翅膀宽圆，露出淡粉橙色羽色。"]', '栖息于海拔 470–1300 米的温带山地森林与河谷稻田交错带，营巢于高大乔木上，觅食于水田、沼泽和缓流溪沟。野生种群以陕西洋县为中心，并向河南、浙江、湖南、湖北等地扩散与重引入。', '主要取食泥鳅、小鱼、虾、螺、蛙类及水生昆虫，常在浅水稻田与泥滩中用长嘴探入泥中啄食。', '白天多在农田与溪流边觅食，傍晚返回高大乔木上夜宿；繁殖期成对营巢，雌雄共同育雏。每年 3–4 月进入繁殖季，10 月后向低海拔农田集中越冬。', '["湿地与水田环境变化、农药和化肥使用影响食物供应。","营巢大树减少与人为干扰。","小种群阶段曾面临遗传多样性不足的隐患。"]', '["在陕西洋县及周边建立自然保护区，实施就地保护。","开展野化放归与重引入，在河南、浙江、湖南等地建立野外种群。","推广“鹮田”生态农业，减少化肥农药使用。"]', '["1981 年，科研人员在陕西洋县重新发现仅存的 7 只野生朱鹮，这是世界鸟类保护史上的经典事件。","如今全球朱鹮种群已从上世纪 80 年代的个位数恢复到上万只，成为濒危物种拯救的成功范例。"]', '["《国家重点保护野生动物名录》（2021年）","IUCN Red List: Nipponia nippon（EN）","陕西汉中朱鹮国家级自然保护区资料"]', '[{"stage":"配对营巢","time":"3–4 月","desc":"在杨树、马尾松等高大乔木上筑巢，每窝产卵 2–5 枚，多为一雄一雌制。"},{"stage":"孵化","time":"约 28–30 天","desc":"雌雄共同孵卵，雏鸟晚成，出壳后由亲鸟反刍喂食。"},{"stage":"离巢学飞","time":"约 40 天","desc":"幼鸟离巢后仍由亲鸟带领在稻田和溪沟学习觅食。"},{"stage":"扩散与越冬","time":"6–10 月","desc":"幼鸟随群向周边扩散，越冬时集中在水田、河滩等低海拔区域。"}]', 'ibis.jpg');
INSERT INTO t_species (code, zh, en, latin, pinyin, aliases, class_name, order_name, family, size, protection, iucn, diet_type, intro, body_len, body_weight, body_extra, body_life, appearance, habitat, diet, activity, threats, measures, facts, refs, timeline, image) VALUES ('elephant', '亚洲象', 'Asian Elephant', 'Elephas maximus', 'yazhouxiang', '["印度象","大象"]', '哺乳纲', '长鼻目', '象科', '大型', '国家一级', 'EN', '植食性', '亚洲大陆现存体型最大的陆生动物，我国野生种群仅分布于云南南部，是热带雨林生态系统的关键物种。', '体长 5.5–6.4 m', '体重约 3000–5000 kg', '肩高 2.0–2.8 m', '约 60–70 年', '["皮肤粗糙呈灰褐色，布满皱纹，体表毛发稀疏，鼻孔与上唇愈合成灵活的长鼻。","亚洲象耳朵较小，前额有两个明显隆起（“双峰”），部分个体鼻端和耳缘有粉色素斑。","象牙仅雄性有明显外露的门齿；四肢粗壮呈柱状，脚底有厚厚的弹性肉垫。"]', '栖息于热带雨林、季雨林和林间沟谷，需要靠近水源且食物丰富的大片连续森林。我国野生种群分布于云南西双版纳、普洱、临沧等地。', '以植物为食，每天进食量可达 100–150 公斤，取食竹类、草、树叶、嫩枝、树皮、果实和农作物。', '多在晨昏与夜间活动，雌象带领由多代组成的母系家族群，成年雄象多独行或结成小群；每天需要大量饮水和泥浴以降温防虫，迁徙时会“造访”农田。', '["栖息地破碎化与面积缩减，人象活动空间重叠。","人象冲突导致农作物损失与偶发的伤亡事件。","历史上的盗猎与非法象牙贸易。"]', '["建立西双版纳、普洱等自然保护区，严格保护热带雨林。","构建“象道”生态廊道与食物源基地，开展分时段预警监测。","推行野生动物肇事公众责任保险，引导社区参与保护。"]', '["长鼻由数万块肌肉组成，没有骨骼，既能卷起数百公斤重物，也能拾起一颗小小的果实。","2021 年云南“短鼻家族”象群一路北上又平安返回栖息地的迁徙，受到全球关注。"]', '["《国家重点保护野生动物名录》（2021年）","IUCN Red List: Elephas maximus（EN）","国家林业和草原局：亚洲象保护相关资料"]', '[{"stage":"妊娠","time":"18–22 个月","desc":"象的妊娠期是陆生动物中最长的，每胎通常产 1 仔。"},{"stage":"出生","time":"初生约 90–110 千克","desc":"幼象出生后很快即可站立行走，由母亲和家族中其他雌象共同照看。"},{"stage":"哺乳与成长","time":"0–3 岁","desc":"幼象依赖母乳，同时逐渐学习用鼻子卷取嫩叶、竹叶和草。"},{"stage":"性成熟","time":"10–15 岁","desc":"雄象逐渐离开母系家族群，雌象多留在出生群中，形成多代同群的母系社会。"}]', 'elephant.jpg');
INSERT INTO t_species (code, zh, en, latin, pinyin, aliases, class_name, order_name, family, size, protection, iucn, diet_type, intro, body_len, body_weight, body_extra, body_life, appearance, habitat, diet, activity, threats, measures, facts, refs, timeline, image) VALUES ('tibetanantelope', '藏羚', 'Tibetan Antelope', 'Pantholops hodgsonii', 'zangling', '["藏羚羊","长角羊","独角兽"]', '哺乳纲', '偶蹄目', '牛科', '大型', '国家一级', 'NT', '植食性', '青藏高原特有的有蹄类动物，雄性长着一对笔直修长的长角，每年夏季雌兽北上可可西里产仔的迁徙场面十分壮观。', '体长 115–135 cm', '体重 25–45 kg', '角长 50–60 cm（雄性）', '约 8–10 年', '["背部毛色呈淡黄褐色，腹部与四肢内侧为白色，冬毛厚密可抵御严寒。","仅雄性具角，角细长、乌黑、基部粗而向上渐细，从侧面看如一只长角。","吻部宽厚，四肢修长，蹄小，面部略带特殊的“肿鼻”外观。"]', '栖息于海拔 3700–5500 米的高寒草原、草甸和荒漠草原，分布于青海（可可西里、三江源）、西藏（羌塘）和新疆（阿尔金山）三大区域。', '以高原禾草、莎草及苔藓、地衣为食，善于在贫瘠草场中寻找高营养的植物嫩芽。', '群居，常结成数十至上千只的群体；夏季雌兽会集体长途迁徙至可可西里卓乃湖一带产仔，再带着幼崽返回越冬地，雄性则多留在原地活动。', '["20 世纪 80–90 年代曾因“沙图什”披肩引发的盗猎而数量锐减。","家畜放牧竞争、道路与矿产开发对栖息地的干扰。","气候变化改变草场生产力与迁徙节律。"]', '["建立可可西里、羌塘、三江源等国家级自然保护区，组建专业巡山队。","长期开展反盗猎专项行动，种群数量已显著恢复。","推进跨区域协同保护与迁徙路线监测。"]', '["藏羚曾因非法绒制品贸易濒临灭绝，经过我国持续反盗猎，野外种群已恢复到 30 万只以上（2021 年前后调查数据）。","藏羚是高原草原的“关键种”，它的迁徙也给狼、棕熊等捕食者带来食物来源。"]', '["《国家重点保护野生动物名录》（2021年）","IUCN Red List: Pantholops hodgsonii（NT）","三江源国家公园管理局：藏羚保护资料"]', '[{"stage":"交配","time":"11–12 月","desc":"雄性通过角斗争夺配偶权，形成“一雄多雌”的临时繁殖群。"},{"stage":"迁徙与产仔","time":"6–7 月","desc":"雌兽长途北上至可可西里卓乃湖等地产仔，每胎 1 仔，幼仔出生后不久即可站立行走。"},{"stage":"育幼","time":"0–1 岁","desc":"幼仔跟随母兽学习觅食，约 1 岁左右断奶，随母群活动。"},{"stage":"性成熟","time":"雌性约 1.5–2 岁，雄性约 2–3 岁","desc":"雄兽开始参与繁殖竞争，逐渐加入雄性群。"}]', 'tibetanantelope.jpg');
INSERT INTO t_species (code, zh, en, latin, pinyin, aliases, class_name, order_name, family, size, protection, iucn, diet_type, intro, body_len, body_weight, body_extra, body_life, appearance, habitat, diet, activity, threats, measures, facts, refs, timeline, image) VALUES ('alligator', '扬子鳄', 'Chinese Alligator', 'Alligator sinensis', 'yangzi''e', '["鼍","土龙","中华鼍"]', '爬行纲', '鳄目', '短吻鳄科（鼍科）', '大型', '国家一级', 'CR', '肉食性', '我国特有的珍稀鳄类，体型远小于热带鳄鱼，是长江中下游湿地中的古老孑遗物种，也是世界上濒危程度最高的鳄类之一。', '体长 1.5–2.0 m', '体重约 20–40 kg', '尾长近体长一半', '圈养可超 50 年', '["吻部短而钝，头部扁平，仅上颌有牙齿外露，有别于吻部狭长的鳄类。","全身披覆革质鳞片，背部有 17–18 行纵横排列的骨板（骨鳞），呈暗灰褐色至黑褐色。","四肢短小但有力，尾部侧扁，是游泳的主要动力来源；幼鳄体侧常有淡黄色横纹。"]', '栖息于长江中下游的湖泊、池塘、沼泽及水田附近，喜欢在土岸打洞穴居。野生种群主要分布在安徽宣城（宣州、郎溪、广德、泾县等）和浙江长兴的零星湿地。', '肉食性，捕食鱼、虾、蟹、螺、蚌、蛙及水鸟、小型哺乳动物，幼鳄多以水生昆虫为食。', '水陆两栖，白天多在洞穴或岸边晒太阳，夜间外出觅食；每年 10 月末进入冬眠，翌年 3 月苏醒。6–7 月筑巢产卵，野生巢穴靠植物腐热孵化，雌鳄有护巢行为。', '["湿地围垦、水塘改造使野生栖息地大幅萎缩。","农药与化肥污染影响食物链。","野生种群数量少、分布零散，遗传多样性受限。"]', '["建立安徽扬子鳄国家级自然保护区，开展人工繁育与野化放归。","恢复和改造适宜的小型湿地水塘。","持续开展野外种群与栖息地监测。"]', '["扬子鳄是地球上最古老的爬行动物之一，与恐龙同属“远古遗民”，对研究鳄类演化具有重要价值。","经过多年人工繁育，保护区内扬子鳄存量已过万条，野化放归使其野生种群逐步恢复。"]', '["《国家重点保护野生动物名录》（2021年）","IUCN Red List: Alligator sinensis（CR）","安徽扬子鳄国家级自然保护区资料"]', '[{"stage":"交配","time":"5–6 月","desc":"雌雄在水域附近交配，雌鳄开始收集植物和泥土筑巢。"},{"stage":"产卵孵化","time":"6–7 月","desc":"每窝产卵 10–40 枚，依靠巢内植物腐熟发酵产生的热量孵化，约 60 天出壳。"},{"stage":"幼鳄出壳","time":"8–9 月","desc":"出壳前幼鳄发出叫声，雌鳄掘开巢穴并将幼鳄送入水中，幼鳄以昆虫、小鱼为食。"},{"stage":"性成熟","time":"5–7 岁","desc":"体长达到约 1 米后性成熟，可存活数十年。"}]', 'alligator.jpg');
INSERT INTO t_species (code, zh, en, latin, pinyin, aliases, class_name, order_name, family, size, protection, iucn, diet_type, intro, body_len, body_weight, body_extra, body_life, appearance, habitat, diet, activity, threats, measures, facts, refs, timeline, image) VALUES ('salamander', '大鲵', 'Chinese Giant Salamander', 'Andrias davidianus', 'dani', '["娃娃鱼","大鲵鱼","人鱼"]', '两栖纲', '有尾目', '隐鳃鲵科', '大型', '国家二级', 'CR', '肉食性', '世界上体型最大的两栖动物，因叫声似婴儿啼哭而俗称“娃娃鱼”，生活在清澈清凉的山间溪流与溶洞暗河中。', '体长 0.5–1.2 m（历史记录近 1.8 m）', '体重 5–30 kg', '尾部侧扁，长约体长的一半', '可达 50 年以上', '["身体粗壮扁平，头部宽大，口裂宽，眼小且无眼睑，鼻孔位于吻端。","体表光滑湿润，覆有黏液，体色多为灰褐色或深褐色并带有不规则黑斑。","四肢短小，前肢四趾、后肢五趾，体侧有肥厚的皮褶，尾部侧扁如桨。"]', '生活于海拔数百米的山区，要求水质清澈、溶氧充足、水温较低的溪流、地下河或溶洞积水潭，白天藏在石缝与洞穴中。分布于陕西、湖北、湖南、四川、贵州、重庆、广西、江西等长江、黄河与珠江水系的山地。', '昼伏夜出捕食，以鱼、虾、蟹、蛙、水生昆虫及小型螺类为食，靠侧线感受水流与振动定位猎物。', '夜行性，傍晚至夜间外出觅食；皮肤有辅助呼吸功能，离开水后需保持湿润。夏季在水边石洞产卵，雄性有护卵行为；水温低于 10℃ 时活动减少甚至冬眠。', '["历史上过度捕猎和餐饮消费导致野生种群急剧下降。","水电工程、挖砂与旅游开发导致溪流生境改变与碎片化。","人工养殖个体逃逸可能造成遗传混杂与病害传播。"]', '["列入国家二级保护动物并严格禁止非法捕捞、贩卖与食用野外个体。","建立大鲵自然保护区，开展栖息地溪流修复。","针对野外纯种种群开展调查与遗传资源保存。"]', '["大鲵的“娃娃鱼”之名源于其受惊或繁殖期发出的类似婴儿哭声的鸣叫。","它在地球上已生活了数千万年，被视为有尾两栖类中的“活化石”。"]', '["《国家重点保护野生动物名录》（2021年）","IUCN Red List: Andrias davidianus（CR）","《中国动物志》· 两栖纲"]', '[{"stage":"产卵","time":"7–9 月","desc":"雄性先在洞穴中清理出一片“产卵巢”，雌性产下成串的卵带，雄性体外受精并护卵。"},{"stage":"孵化","time":"约 1–2 个月","desc":"幼体出膜后带外鳃，在亲本守护下于洞穴附近活动。"},{"stage":"幼体成长","time":"2–4 年","desc":"外鳃逐渐消失，转为用肺和皮肤呼吸，开始独立捕食小鱼、虾和昆虫。"},{"stage":"性成熟","time":"5–8 年","desc":"体长达到性成熟，夜间在溪流与溶洞间觅食、繁殖。"}]', 'salamander.jpg');
INSERT INTO t_species (code, zh, en, latin, pinyin, aliases, class_name, order_name, family, size, protection, iucn, diet_type, intro, body_len, body_weight, body_extra, body_life, appearance, habitat, diet, activity, threats, measures, facts, refs, timeline, image) VALUES ('pangolin', '中华穿山甲', 'Chinese Pangolin', 'Manis pentadactyla', 'zhonghuachuanshanjia', '["鲮鲤","钱鲤","山甲"]', '哺乳纲', '鳞甲目', '穿山甲科', '中型', '国家一级', 'CR', '食虫性', '全身覆盖坚硬鳞片的古老食蚁动物，善于掘洞并伸出长舌捕食白蚁，是森林生态系统中重要的“害虫控制员”。', '体长 40–58 cm', '体重 2–7 kg', '尾长 25–38 cm', '野外约 10 年', '["头部呈圆锥形，吻部尖长，无齿，舌细长且可伸出口外很远。","从头背至尾部覆盖覆瓦状排列的深褐色角质鳞片，鳞片如同铠甲，受惊时卷成球状护住腹部。","四肢短而粗壮，前足具强健的弯爪，尾宽厚，尾下侧有裸露的感觉垫。"]', '栖息于森林、竹林与灌丛交错的丘陵地带，偏好白蚁丰富的落叶阔叶林和次生林，常利用洞穴栖居。我国分布于云南、广东、广西、福建、浙江、江西、湖南、海南、台湾及香港等地。', '特化的食蚁动物，以白蚁和蚂蚁为主食，依靠灵敏嗅觉定位蚁巢，用长而黏的舌头粘取蚁类。', '夜行性，独居，白天在洞中休息，夜间外出觅食；善掘洞，行走时前爪折叠以保护爪尖，活动范围随季节和食物分布而变化。', '["非法捕猎与国际贸易（鳞片和食用），是其濒危的主要原因。","栖息地退化与碎片化，林区开发压缩其活动空间。","钻入农田、鱼塘等引发的伤害与误捕。"]', '["2020 年起我国将穿山甲属所有种由国家二级提升为国家一级保护野生动物。","全面禁止非法交易与食用，开展打击野生动物非法贸易专项行动。","建立保护区并开展野生种群调查与救助放归。"]', '["穿山甲的鳞片成分与人类指甲相似（角蛋白），并无科学证实的药用价值。","一只穿山甲每年可吃掉大量白蚁，对维持森林健康具有重要作用。"]', '["《国家重点保护野生动物名录》（2021年）","IUCN Red List: Manis pentadactyla（CR）","国家林业和草原局：穿山甲保护相关资料"]', '[{"stage":"交配","time":"多在春夏季","desc":"独居个体通过气味寻找配偶，妊娠期约 5–6 个月。"},{"stage":"产仔","time":"多在洞穴中","desc":"每胎通常 1 仔，初生幼崽鳞片尚软、呈浅色，趴在母兽尾基部随母活动。"},{"stage":"育幼","time":"0–1 岁","desc":"幼崽约 3 个月后开始尝试取食白蚁，随母兽学习掘蚁巢，约 1 岁独立。"},{"stage":"性成熟","time":"约 1–2 岁","desc":"建立自己的领域和洞穴。"}]', 'pangolin.jpg');
INSERT INTO t_species (code, zh, en, latin, pinyin, aliases, class_name, order_name, family, size, protection, iucn, diet_type, intro, body_len, body_weight, body_extra, body_life, appearance, habitat, diet, activity, threats, measures, facts, refs, timeline, image) VALUES ('greenpeafowl', '绿孔雀', 'Green Peafowl', 'Pavo muticus', 'lvkongque', '["越鸟","爪哇孔雀","真孔雀"]', '鸟纲', '鸡形目', '雉科', '大型', '国家一级', 'EN', '杂食性', '我国唯一的本土原生孔雀，雄性尾屏上的眼斑呈翠蓝绿色，野外种群极为稀少，仅分布于云南中南部的河谷林地。', '体长 180–230 cm（雄性含尾屏）', '体重约 3.5–5 kg', '尾屏长可达 1.5 m', '约 20 年', '["雄性头部与颈部覆盖鳞片状的翠绿色羽毛，头顶具直立的簇状冠羽，脸颊为鲜黄色与蓝色斑块。","雄鸟尾屏由尾上覆羽特化而成，呈翠绿色并带有蓝绿色眼斑，开屏时如巨大的扇面。","雌鸟体型较小，体色以褐绿色为主，尾屏短小，眼周裸露皮肤呈黄色。"]', '栖息于海拔 1500 米以下的热带季雨林、河谷灌丛与林缘草地，需要水源、夜宿的大树和开阔的觅食地。我国仅分布于云南（如楚雄双柏、玉溪新平、普洱等地）。', '杂食性，取食草籽、嫩芽、果实、昆虫、蜗牛、小型蜥蜴和蛙类，常在河边沙洲与林缘地面觅食。', '晨昏活动较活跃，白天多在地面觅食，夜间飞到高大乔木上夜宿；繁殖期雄鸟会展开尾屏进行炫耀求偶，以响亮的鸣叫宣示领地。', '["水电、采矿等工程导致河谷栖息地被淹没或分割。","农业开垦使热带季雨林面积减少。","非法捕猎与捡拾鸟蛋、历史杂交污染。"]', '["在云南划定绿孔雀重要栖息地，严格评估涉水工程影响。","建立恐龙河等自然保护小区并开展种群监测与栖息地恢复。","开展人工繁育与野化研究，加强社区宣传。"]', '["我们常见的蓝孔雀是外来引进种，绿孔雀才是中国原生的“百鸟之王”原型。","据 2022 年公开报道，全国绿孔雀野生种群数量约 555–600 只，比大熊猫还要稀少。"]', '["《国家重点保护野生动物名录》（2021年）","IUCN Red List: Pavo muticus（EN）","云南省林业和草原局：绿孔雀保护相关资料"]', '[{"stage":"求偶炫耀","time":"1–4 月","desc":"雄鸟展开翠绿尾屏并发出高亢鸣叫吸引雌鸟，在河滩沙地刨坑筑巢。"},{"stage":"产卵孵化","time":"4–5 月","desc":"每窝产卵 4–8 枚，由雌鸟独自孵化约 27–29 天。"},{"stage":"育雏","time":"0–3 月","desc":"雏鸟早成，出壳后即随母鸟在河谷灌丛觅食，夜间由母鸟带至树上栖息。"},{"stage":"性成熟","time":"2–3 岁","desc":"雄鸟长出完整尾屏，开始参与繁殖竞争。"}]', 'greenpeafowl.jpg');
INSERT INTO t_species (code, zh, en, latin, pinyin, aliases, class_name, order_name, family, size, protection, iucn, diet_type, intro, body_len, body_weight, body_extra, body_life, appearance, habitat, diet, activity, threats, measures, facts, refs, timeline, image) VALUES ('dolphin', '中华白海豚', 'Indo-Pacific Humpback Dolphin', 'Sousa chinensis', 'zhonghuabaihaitun', '["妈祖鱼","粉红海豚","白忌"]', '哺乳纲', '鲸目', '海豚科', '大型', '国家一级', 'VU', '肉食性', '以粉红色体色著称的近岸海豚，常在河口与海湾出没，被渔民视为吉祥的“妈祖鱼”，是近海生态健康的指示物种。', '体长 2.0–3.2 m', '体重 150–250 kg', '初生幼豚约 1 m', '约 30–40 年', '["全身乳白色至粉红色，皮下毛细血管丰富使成年个体呈现标志性的粉红色；幼豚出生时呈深灰色，随年龄增长逐渐变浅。","背鳍较小，呈三角形，背部有明显的驼峰状隆起，吻部略长而突出。","没有外耳，呼吸孔位于头顶，每隔一段时间需浮出水面换气。"]', '栖息于热带和亚热带近岸浅海、河口湾和红树林周边水域，水深多在 20 米以内。我国分布于福建（厦门湾）、广东（珠江口）、广西（北部湾三娘湾）、海南、台湾及香港周边海域。', '以鱼类为主食，也取食虾类、头足类，常结群合作围捕鱼群，能借助回声定位在浑浊河口水域中觅食。', '多成小群活动（2–10 头），常年定居于固定海域，不进行长距离迁徙；常在清晨和黄昏活跃于水面，进行跳跃、尾拍等行为。', '["围填海、港口建设和航道疏浚破坏近岸栖息地。","船舶撞击、渔具缠绕混捕与水下噪声干扰。","水体污染与过度捕捞导致食物资源减少。"]', '["建立厦门、珠江口、北部湾等中华白海豚自然保护区。","限制保护区内的高强度开发活动，规范船舶航行与渔业作业。","开展个体识别人脸式照片调查与种群长期监测。"]', '["中华白海豚并非一出生就是粉色，幼体深灰、亚成体浅灰、成年后粉红，体色是判断年龄的重要线索。","据 2025 年公开报道，广西三娘湾海域的中华白海豚种群数量约为 350–450 头。"]', '["《国家重点保护野生动物名录》（2021年）","IUCN Red List: Sousa chinensis（VU）","农业农村部：中华白海豚保护相关资料"]', '[{"stage":"妊娠","time":"约 10–12 个月","desc":"每胎 1 仔，雌豚约每 3–4 年繁殖一次。"},{"stage":"出生","time":"初生约 1 米","desc":"幼豚出生时尾鳍先产出母体，随后被推上水面完成第一次呼吸。"},{"stage":"育幼","time":"0–2 岁","desc":"幼豚紧贴母豚背部或腹部游泳，哺乳期约 1–2 年，家族成员共同照顾。"},{"stage":"性成熟","time":"约 8–12 岁","desc":"渐渐融入更大的群体，形成稳定的社群关系。"}]', 'dolphin.jpg');
INSERT INTO t_species (code, zh, en, latin, pinyin, aliases, class_name, order_name, family, size, protection, iucn, diet_type, intro, body_len, body_weight, body_extra, body_life, appearance, habitat, diet, activity, threats, measures, facts, refs, timeline, image) VALUES ('browneared', '褐马鸡', 'Brown Eared Pheasant', 'Crossoptilon mantchuricum', 'hemaji', '["鹖鸡","角鸡","耳鸡"]', '鸟纲', '鸡形目', '雉科', '大型', '国家一级', 'VU', '杂食性', '中国特有的珍稀雉类，尾羽蓬松如马尾，耳部有一簇白色耳羽，威武的雄鸟在古代被称为“鹖”，是勇武的象征。', '体长 83–110 cm', '体重 1.5–3 kg', '尾长约 45–60 cm', '约 10–15 年', '["体羽深褐色，头顶黑褐，耳羽向后方延伸成两簇白色角状羽冠，非常醒目。","眼周及脸颊裸露呈鲜红色，尾羽长而蓬松，羽枝披散如马尾，末端带金属光泽。","腿部呈绯红色，胫部有距，雌鸟体型较小且尾羽较短，羽色略淡。"]', '栖息于海拔 1100–2600 米的针阔混交林与山地灌丛，尤喜油松、华北落叶松林。分布于山西（吕梁山、太岳山、关帝山）、河北（小五台山）与陕西（黄龙山）等华北山地。', '杂食性，以植物种子、嫩芽、浆果、草根为主，也取食蚂蚁、昆虫和蜘蛛，冬季会结群向低海拔迁移觅食。', '多成群活动，晨昏在林间地面刨食，受惊时迅速奔入密林或滑翔短距离；繁殖季节雄鸟有激烈的争斗与鸣叫。', '["栖息地破碎化，林区道路与采矿活动干扰。","历史捕猎：过去因尾羽美丽而被大量猎杀。","种群孤立、遗传交流受限。"]', '["在山西庞泉沟、芦芽山等地建立自然保护区。","开展人工繁育与野化放归，补充野生种群。","加强林区巡护与社区保护宣传。"]', '["褐马鸡的尾羽称为“鹖羽”，在明清时期曾用于装饰武将头盔，象征勇猛。","经过保护，山西庞泉沟一带的褐马鸡种群已稳步增长，是中国特有雉类保护的代表案例之一。"]', '["《国家重点保护野生动物名录》（2021年）","IUCN Red List: Crossoptilon mantchuricum（VU）","山西庞泉沟国家级自然保护区资料"]', '[{"stage":"配对与筑巢","time":"4–5 月","desc":"一雄一雌配对，在地面浅坑中筑巢，内垫枯草与羽毛，每窝产卵 4–8 枚。"},{"stage":"孵化","time":"约 26–28 天","desc":"主要由雌鸟孵卵，雄鸟在附近警戒。"},{"stage":"育雏","time":"0–2 月","desc":"雏鸟早成，出壳后即能跟随亲鸟啄食昆虫和种子，约 2–3 周可飞行。"},{"stage":"冬季结群","time":"10 月—次年 3 月","desc":"家族群逐渐聚合成十余只的越冬群，在低海拔林缘觅食。"}]', 'browneared.jpg');
INSERT INTO t_species (code, zh, en, latin, pinyin, aliases, class_name, order_name, family, size, protection, iucn, diet_type, intro, body_len, body_weight, body_extra, body_life, appearance, habitat, diet, activity, threats, measures, facts, refs, timeline, image) VALUES ('blacknecked', '黑颈鹤', 'Black-necked Crane', 'Grus nigricollis', 'heijinghe', '["西藏鹤","青庄","黑颈鹤"]', '鸟纲', '鹤形目', '鹤科', '大型', '国家一级', 'NT', '杂食性', '世界上唯一一种高原鹤类，在青藏高原的湖泊湿地繁育、在云贵高原越冬，是藏族文化中吉祥长寿的象征。', '体长 115–150 cm', '体重 4–6 kg', '翼展约 200–230 cm', '约 15–20 年', '["头部和颈部上段呈黑色，清楚区分于其他鹤类，因此得名“黑颈鹤”。","体羽灰白，飞羽为黑色，头顶裸露呈暗红色，眼后有小白斑。","嘴粗壮呈灰绿色，腿黑色，幼鸟头部和颈部呈淡褐色。"]', '繁殖于海拔 3000–5000 米的高原湖泊、沼泽与河漫滩，越冬于云贵高原的草甸、沼泽和农田。分布于青海、西藏、甘肃、四川、云南、贵州等地。', '杂食性，取食莎草块茎、青稞、麦粒、草根，也吃昆虫、鱼、蛙和小型哺乳动物，越冬地常在农田觅食。', '成群活动，日间在湿地觅食，夜间集中于湖泊浅水区过夜；繁殖期成对活动，在沼泽中筑巢产卵，通常每窝 2 枚。每年 10 月前后南迁，3–4 月北返。', '["高原湿地退化与草场沙化。","灌溉、放牧和基建导致繁殖与越冬湿地缩减。","人与野生动物冲突中的捡蛋、投毒等个案风险。"]', '["建立三江源、若尔盖、草海、大山包等自然保护区。","开展繁殖地与越冬地同步调查和卫星环志追踪。","引导社区参与草场与湿地共管。"]', '["黑颈鹤是鹤类中唯一终生生活在高原的种类，也是我国“三江源”等高原湿地的旗舰物种。","云南昭通大山包是黑颈鹤最集中的越冬地之一，每年越冬数量以千计。"]', '["《国家重点保护野生动物名录》（2021年）","IUCN Red List: Grus nigricollis（NT）","《中国鸟类志》· 鹤形目"]', '[{"stage":"北返繁殖","time":"3–4 月","desc":"成对返回青藏高原湿地，在湖心或河心沙洲的沼泽草墩上筑巢。"},{"stage":"产卵孵化","time":"4–5 月","desc":"每窝产卵 2 枚，雌雄轮流孵卵，约 30–33 天出雏。"},{"stage":"育雏学飞","time":"6–9 月","desc":"雏鸟早成，跟随亲鸟在浅水湿地觅食，约 2 月龄开始练习飞行。"},{"stage":"南迁越冬","time":"10–11 月","desc":"集结成群南迁至云南大山包、贵州草海等地越冬，次年 3 月北返。"}]', 'blacknecked.jpg');
INSERT INTO t_species (code, zh, en, latin, pinyin, aliases, class_name, order_name, family, size, protection, iucn, diet_type, intro, body_len, body_weight, body_extra, body_life, appearance, habitat, diet, activity, threats, measures, facts, refs, timeline, image) VALUES ('gibbon', '海南长臂猿', 'Hainan Gibbon', 'Nomascus hainanus', 'hainanchangbiyuan', '["海南黑冠长臂猿","帽猿"]', '哺乳纲', '灵长目', '长臂猿科', '中型', '国家一级', 'CR', '植食性', '世界上最罕见的灵长类动物，也是我国唯一现存的长臂猿，仅生活在海南霸王岭热带雨林中，雄猿为黑色、雌猿为金黄色。', '体长（头身）约 45–55 cm', '体重 6–10 kg', '无尾，双臂展开超过 1.5 m', '约 30 年', '["成年雄性全身毛发乌黑，头顶有一撮直立的黑色冠毛；成年雌性通体金黄，头顶有一块黑色帽状斑。","面部裸露呈深色，眉骨突出，两臂极长，是典型的树栖“臂行者”。","无尾，手掌修长，手指如钩，适合在树冠层摆荡移动；幼崽毛色较淡，随成长逐渐变色。"]', '仅分布于海南霸王岭国家级自然保护区海拔 800 米左右的热带山地雨林，需要连片原生雨林和高大乔木的树冠层。', '以植物性食物为主，取食果实、嫩叶、花和芽，据观测可利用的食源植物超过百种，果实约占食物的 85%。', '昼行性，以“一雄两雌”或多只雌性的家庭群为单位活动，清晨雄猿会进行响亮且有节奏的鸣唱宣示领域；整天在树冠层移动觅食，极少下地。', '["栖息地狭小且曾因历史采伐而分割成破碎斑块。","种群数量极少、繁殖慢，遗传多样性低。","台风等自然灾害对有限生境的影响。"]', '["严格保护霸王岭热带雨林，实施退耕还林与栖息地修复。","开展长臂猿个体监测、鸣声调查与生态廊道建设。","以“一猿一策”方式推进科研与社区保护。"]', '["1980 年代海南长臂猿曾只剩 7–9 只，是全球最濒危的灵长类之一。","据 2025 年公开报道，海南长臂猿已恢复至 7 群约 42 只，数量虽少但持续增长。"]', '["《国家重点保护野生动物名录》（2021年）","IUCN Red List: Nomascus hainanus（CR）","海南热带雨林国家公园管理局资料"]', '[{"stage":"求偶鸣唱","time":"全年，繁殖多在秋冬","desc":"一雄多雌家庭群中的成年个体通过清晨对唱维系配偶关系。"},{"stage":"妊娠与出生","time":"妊娠约 7–8 个月","desc":"每胎 1 仔，新出生幼猿被母猿抱在怀中，约 2 岁左右才逐渐断奶。"},{"stage":"成长学唱","time":"0–6 岁","desc":"幼猿跟随父母学习摆荡移动和觅食果叶，逐渐学会本家族特有的鸣唱“口音”。"},{"stage":"性成熟与扩散","time":"约 6–8 岁","desc":"个体离开出生群寻找配偶，组建新的家庭群，这是种群扩散的关键阶段。"}]', 'gibbon.jpg');
INSERT INTO t_species (code, zh, en, latin, pinyin, aliases, class_name, order_name, family, size, protection, iucn, diet_type, intro, body_len, body_weight, body_extra, body_life, appearance, habitat, diet, activity, threats, measures, facts, refs, timeline, image) VALUES ('milu', '麋鹿', 'Père David''s Deer', 'Elaphurus davidianus', 'milu', '["四不像","大卫鹿"]', '哺乳纲', '偶蹄目', '鹿科', '大型', '国家一级', 'EW', '植食性', '角似鹿、脸似马、蹄似牛、尾似驴的“四不像”，是我国特有的鹿科动物，曾在野外灭绝，经人工种群重引入后重返故土。', '体长 160–200 cm', '体重 120–250 kg', '肩高 110–135 cm', '约 15–20 年', '["雄鹿的角向后上方分叉，主干不分叉而各枝均向后，形态独特；每年 12 月至次年 1 月脱角。","尾部长且末端有簇毛，是鹿科中尾巴最长的种类之一；蹄宽大如牛蹄，两趾间有发达的蹄间腺。","夏季毛色红棕，背脊有一条黑褐色纵纹；冬季毛色转为灰棕，颈部有较长的鬃毛。"]', '栖息于平原沼泽、河漫滩、芦苇湿地与草甸，善于涉水游泳。我国目前已重建江苏大丰、湖北石首、湖南洞庭湖、江西鄱阳湖及北京南海子等人工与半散养种群。', '以草本植物、水生植物和嫩树叶为食，喜食芦苇、水草，常在浅水区和滩涂觅食。', '群居，晨昏活动较多；雄鹿发情期（5–7 月）会鸣叫并展开激烈的角斗，雌鹿 4 月前后产仔，每胎多为 1 仔。', '["历史上因栖息地丧失与过度猎杀，于 19 世纪末在野外灭绝。","现存种群多源于少量圈养祖先，遗传多样性有限。","极端天气与湿地萎缩对重引入种群的潜在威胁。"]', '["开展重引入工程，在江苏大丰、湖北石首等地建立半野生种群。","建立自然保护区，实施湿地栖息地修复与水位调控。","开展种群谱系管理、疫病监测与科普教育。"]', '["麋鹿原产于中国长江中下游沼泽，1865 年被法国传教士大卫发现并定名，19 世纪末欧洲动物园保存了最后的圈养种群。","1985 年起我国从英国乌邦寺庄园的 20 余头麋鹿中引回部分个体，如今全国麋鹿种群已超过万头。"]', '["《国家重点保护野生动物名录》（2021年）","IUCN Red List: Elaphurus davidianus（EW）","江苏大丰麋鹿国家级自然保护区资料"]', '[{"stage":"发情争斗","time":"5–7 月","desc":"雄鹿发情鸣叫并在泥水中打滚，用角相互角力争夺交配权。"},{"stage":"产仔","time":"次年 4–5 月","desc":"妊娠期约 270–290 天，每胎 1 仔，幼鹿出生后不久即可站立行走。"},{"stage":"哺乳与集群","time":"0–1 岁","desc":"幼鹿跟随母鹿在芦苇荡与浅水中活动，靠母乳和嫩草成长。"},{"stage":"脱角换毛","time":"每年 12 月至次年 1 月","desc":"雄鹿脱角后重新生长，春季完成换毛，由灰棕冬毛转为红棕夏毛。"}]', 'milu.jpg');
INSERT INTO t_species (code, zh, en, latin, pinyin, aliases, class_name, order_name, family, size, protection, iucn, diet_type, intro, body_len, body_weight, body_extra, body_life, appearance, habitat, diet, activity, threats, measures, facts, refs, timeline, image) VALUES ('redpanda', '小熊猫', 'Red Panda', 'Ailurus fulgens', 'xiaoxiongmao', '["红熊猫","火狐","九节狼"]', '哺乳纲', '食肉目', '小熊猫科', '中型', '国家二级', 'EN', '植食性', '身披红褐色绒毛、拖着蓬松环纹长尾的小型哺乳动物，常在树枝间活动，喜食竹子，是大熊猫的“同域邻居”。', '体长 50–64 cm', '体重 3.5–6.5 kg', '尾长 37–47 cm', '约 10–12 年', '["背部毛色呈红褐至橙红色，腹面及四肢下部为黑褐色，毛厚而蓬松。","面部白色斑纹鲜明：口鼻周围、脸颊及耳内为白色，耳缘有白色簇毛。","尾部粗长，有红白或黄白相间的环纹；前掌有发达的腕垫和“伪拇指”，便于握持竹枝。"]', '栖息于海拔 2000–4000 米的亚高山针阔混交林和暗针叶林，林下竹类丰富。分布于四川、云南、西藏等西南山地（如四川盆地周边山地、高黎贡山等）。', '以竹子为主食（约占总食物的 80% 以上），也吃野果、浆果、嫩叶和菌类，偶尔取食昆虫、鸟卵和小型脊椎动物。', '晨昏活动较多，白天多在阴凉的树杈或洞穴中休息；喜独居，依靠肛门腺与尿液标记领域，动作较慢但善于攀爬。', '["森林采伐与道路建设导致栖息地破碎化。","高山竹林受放牧和采集活动影响。","偷猎、毛皮贸易与流浪犬传播的疫病。"]', '["在四川、云南等地建立自然保护区，保护亚高山森林与竹类生境。","开展野外种群调查与红外相机监测。","加强人工繁育与科普宣传，严厉打击盗猎。"]', '["小熊猫在 1825 年就被科学描述，比大熊猫早了近半个世纪。","它曾被归入浣熊科或熊科，现已独立为小熊猫科；与大熊猫一样，也演化出了握持竹枝的“伪拇指”。"]', '["《国家重点保护野生动物名录》（2021年）","IUCN Red List: Ailurus fulgens（EN）","《中国动物志》· 兽纲（食肉目）"]', '[{"stage":"交配","time":"1–3 月","desc":"雌雄短暂相伴，妊娠期约 4–5 个月（约 130 天）。"},{"stage":"产仔","time":"6–7 月","desc":"在树洞或岩缝中产 1–3 仔，幼崽约 100 克，闭眼出生，由母兽独自照料。"},{"stage":"育幼","time":"0–6 月","desc":"约 1 月龄睁眼，3 月龄开始吃竹叶，4–6 月龄逐渐跟随母兽活动。"},{"stage":"性成熟","time":"约 18 月龄","desc":"开始独立建立领域，寻找配偶。"}]', 'redpanda.jpg');
INSERT INTO t_species (code, zh, en, latin, pinyin, aliases, class_name, order_name, family, size, protection, iucn, diet_type, intro, body_len, body_weight, body_extra, body_life, appearance, habitat, diet, activity, threats, measures, facts, refs, timeline, image) VALUES ('sturgeon', '中华鲟', 'Chinese Sturgeon', 'Acipenser sinensis', 'zhonghuaxun', '["鲟鳇鱼","鳇鱼","水中大熊猫"]', '硬骨鱼纲', '鲟形目', '鲟科', '大型', '国家一级', 'CR', '肉食性', '已有 1.4 亿年演化历史的大型溯河洄游鱼类，被称为“水中活化石”和“水中大熊猫”，是长江生态系统健康的标志性物种。', '体长 2–4 m（最大记录约 5 m）', '体重 200–400 kg', '吻长而尖，尾歪型', '约 30–40 年', '["体呈纺锤形，背部青灰色、腹部灰白色，体侧有排列成纵列的骨板（骨鳞）5 行。","吻部尖长呈楔形，口位于腹面，口前有 4 条触须，眼小。","尾鳍为歪型尾（上叶长于下叶），胸鳍基部宽大，体表光滑无普通鱼鳞。"]', '是典型的溯河洄游鱼类：幼鱼在长江口和大海生长，性成熟后于夏秋季溯河而上，历史产卵场位于长江上游金沙江下游一带和葛洲坝下游。我国分布于长江流域（上海、江苏、浙江、安徽、江西、湖北、湖南、重庆、四川）及近海（福建、广东等）。', '肉食性底栖鱼类，成鱼捕食底栖鱼类、虾、蟹、软体动物和多毛类，幼鱼以小型甲壳类、水生昆虫为食。', '洄游是中华鲟一生的主线：在近海生活多年后于夏秋进入长江，在江中越冬并完成性腺发育，次年秋季产卵繁殖。幼鱼顺流而下，在长江口咸淡水交汇区摄食育肥后入海。', '["拦河大坝阻隔了洄游通道与原有产卵场。","过度捕捞、航运与采砂干扰了产卵与栖息环境。","长江鱼类资源下降、水体污染与水温变化。"]', '["1988 年列为国家一级保护动物，在长江流域全面禁捕。","实施长江十年禁渔，开展人工繁殖放流与中华鲟拯救行动计划。","加强产卵场调查、生态调度与迁地保护研究。"]', '["中华鲟是地球上最古老的脊椎动物类群之一，其祖先可追溯至白垩纪。","2021 年起长江流域重点水域实行“十年禁渔”，为中华鲟等珍稀鱼类恢复争取了宝贵时间。"]', '["《国家重点保护野生动物名录》（2021年）","IUCN Red List: Acipenser sinensis（CR）","农业农村部：长江中华鲟拯救行动计划相关资料"]', '[{"stage":"入江洄游","time":"6–8 月","desc":"性成熟个体从近海进入长江，溯河而上，在江中越冬并完成性腺发育。"},{"stage":"产卵繁殖","time":"10–11 月","desc":"雌鱼在水流湍急的砾石江段产卵，卵黏附于石上孵化，怀卵量可达数十万粒。"},{"stage":"幼鱼降河","time":"次年春季","desc":"孵化后的仔鱼随水漂流，幼鱼顺流而下，在长江口咸淡水区摄食育肥。"},{"stage":"入海生长","time":"幼鱼至亚成体","desc":"幼鱼入海生活多年，约 8–12 岁性成熟后再溯河繁殖。"}]', 'sturgeon.jpg');
INSERT INTO t_species (code, zh, en, latin, pinyin, aliases, class_name, order_name, family, size, protection, iucn, diet_type, intro, body_len, body_weight, body_extra, body_life, appearance, habitat, diet, activity, threats, measures, facts, refs, timeline, image) VALUES ('teinopalpus', '金斑喙凤蝶', 'Golden Kaiser-i-Hind', 'Teinopalpus aureus', 'jinbanhuifengdie', '["蝶中皇后","国蝶","梦幻蝶"]', '昆虫纲', '鳞翅目', '凤蝶科', '小型', '国家一级', 'DD', '植食性', '被誉为“蝶中皇后”的珍稀凤蝶，翅面布满翠绿色鳞片与金色斑块，是我国唯一被列为国家一级保护动物的蝴蝶。', '体长约 30 mm', '体重约 0.3–0.5 g', '翅展约 110 mm', '成虫约 1–2 周', '["雄蝶前翅呈翠绿色并带金属光泽，后翅中央有一块醒目的大金黄色斑，故得名“金斑喙凤蝶”。","后翅有细长的尾突，尾突末端略膨大，外形十分华丽；雌蝶体色较暗，斑纹以金黄和灰褐为主。","触角细短，体表密布鳞毛，飞行迅速，常在高树冠层活动。"]', '栖息于海拔 600–1600 米保存完好的亚热带常绿阔叶林与山地雨林，对生境质量要求极高。分布于福建、广东、广西、海南、江西、浙江等华南山区。', '幼虫取食木兰科植物（如深山含笑等）的嫩叶；成虫吸食花蜜、树液与溪边湿地的矿物质，飞行敏捷。', '成虫多在晴好的清晨与傍晚活动，雄蝶有在溪边吸水、山脊快速滑翔的习性；每年发生 1–2 代，以蛹越冬，幼虫期隐蔽在叶背。', '["亚热带天然林减少与林分改造导致寄主植物缺乏。","野外观赏与标本收藏驱动的非法采集。","生境孤岛化，种群数量稀少且分布零散。"]', '["列为国家一级保护野生动物，严禁非法采集与交易。","在福建、广西等地建立自然保护区并开展种群资源调查。","保护木兰科寄主植物，开展人工繁育与野外回归研究。"]', '["金斑喙凤蝶是我国唯一列入国家一级保护动物名录的蝴蝶，素有“国蝶”之称。","它的 IUCN 红色名录等级为数据缺乏（DD），说明其野外种群数据仍十分有限，亟需系统调查。"]', '["《国家重点保护野生动物名录》（2021年）","IUCN Red List: Teinopalpus aureus（DD）","《中国蝶类志》· 凤蝶科"]', '[{"stage":"交配产卵","time":"春季","desc":"雄蝶在树冠层快速追逐雌蝶，交配后雌蝶将卵单产于木兰科寄主植物叶片背面。"},{"stage":"幼虫孵化","time":"约 5–10 天","desc":"幼虫取食寄主嫩叶，体色与叶色相近，具有较强的隐蔽性。"},{"stage":"化蛹","time":"幼虫老熟后","desc":"在枝叶间吐丝固定并化蛹，越冬代以蛹期度过不利季节。"},{"stage":"羽化成蝶","time":"羽化后 1–2 周","desc":"成虫羽化后很快开始飞行、觅食与繁殖，成虫寿命较短。"}]', 'teinopalpus.jpg');

-- ---------------------------- 物种分布省区 / 标签 / 相似物种 ----------------------------
INSERT INTO t_species_province (species_id, province_code) VALUES (1, '51');
INSERT INTO t_species_province (species_id, province_code) VALUES (1, '61');
INSERT INTO t_species_province (species_id, province_code) VALUES (1, '62');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (1, 'color', '黑白');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (1, 'env', '森林');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (1, 'env', '竹林');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (1, 'feature', '黑白配色');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (1, 'feature', '黑眼圈');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (1, 'feature', '圆耳');
INSERT INTO t_similar_species (species_id, similar_species_id) VALUES (1, 18);
INSERT INTO t_similar_species (species_id, similar_species_id) VALUES (1, 5);
INSERT INTO t_species_province (species_id, province_code) VALUES (2, '65');
INSERT INTO t_species_province (species_id, province_code) VALUES (2, '54');
INSERT INTO t_species_province (species_id, province_code) VALUES (2, '63');
INSERT INTO t_species_province (species_id, province_code) VALUES (2, '62');
INSERT INTO t_species_province (species_id, province_code) VALUES (2, '51');
INSERT INTO t_species_province (species_id, province_code) VALUES (2, '15');
INSERT INTO t_species_province (species_id, province_code) VALUES (2, '64');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (2, 'color', '灰白');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (2, 'env', '高山雪线');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (2, 'feature', '豹纹斑块');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (2, 'feature', '蓬松长尾');
INSERT INTO t_similar_species (species_id, similar_species_id) VALUES (2, 4);
INSERT INTO t_similar_species (species_id, similar_species_id) VALUES (2, 8);
INSERT INTO t_species_province (species_id, province_code) VALUES (3, '23');
INSERT INTO t_species_province (species_id, province_code) VALUES (3, '22');
INSERT INTO t_species_province (species_id, province_code) VALUES (3, '15');
INSERT INTO t_species_province (species_id, province_code) VALUES (3, '21');
INSERT INTO t_species_province (species_id, province_code) VALUES (3, '37');
INSERT INTO t_species_province (species_id, province_code) VALUES (3, '32');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (3, 'color', '黑白');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (3, 'env', '湿地沼泽');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (3, 'env', '农田稻田');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (3, 'feature', '头顶红冠');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (3, 'feature', '高挑长腿');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (3, 'feature', '黑白配色');
INSERT INTO t_similar_species (species_id, similar_species_id) VALUES (3, 15);
INSERT INTO t_similar_species (species_id, similar_species_id) VALUES (3, 6);
INSERT INTO t_species_province (species_id, province_code) VALUES (4, '22');
INSERT INTO t_species_province (species_id, province_code) VALUES (4, '23');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (4, 'color', '橙红');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (4, 'color', '黑白');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (4, 'env', '森林');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (4, 'feature', '虎纹');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (4, 'feature', '圆耳');
INSERT INTO t_similar_species (species_id, similar_species_id) VALUES (4, 2);
INSERT INTO t_similar_species (species_id, similar_species_id) VALUES (4, 17);
INSERT INTO t_species_province (species_id, province_code) VALUES (5, '51');
INSERT INTO t_species_province (species_id, province_code) VALUES (5, '61');
INSERT INTO t_species_province (species_id, province_code) VALUES (5, '62');
INSERT INTO t_species_province (species_id, province_code) VALUES (5, '42');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (5, 'color', '金黄');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (5, 'color', '橙红');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (5, 'env', '森林');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (5, 'feature', '金色毛发');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (5, 'feature', '红色脸颊');
INSERT INTO t_similar_species (species_id, similar_species_id) VALUES (5, 16);
INSERT INTO t_similar_species (species_id, similar_species_id) VALUES (5, 18);
INSERT INTO t_species_province (species_id, province_code) VALUES (6, '61');
INSERT INTO t_species_province (species_id, province_code) VALUES (6, '41');
INSERT INTO t_species_province (species_id, province_code) VALUES (6, '33');
INSERT INTO t_species_province (species_id, province_code) VALUES (6, '43');
INSERT INTO t_species_province (species_id, province_code) VALUES (6, '42');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (6, 'color', '粉红');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (6, 'env', '湿地沼泽');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (6, 'env', '农田稻田');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (6, 'env', '溪流河流');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (6, 'feature', '红色脸颊');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (6, 'feature', '高挑长腿');
INSERT INTO t_similar_species (species_id, similar_species_id) VALUES (6, 3);
INSERT INTO t_similar_species (species_id, similar_species_id) VALUES (6, 15);
INSERT INTO t_species_province (species_id, province_code) VALUES (7, '53');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (7, 'color', '灰白');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (7, 'env', '热带雨林');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (7, 'env', '森林');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (7, 'feature', '长鼻');
INSERT INTO t_similar_species (species_id, similar_species_id) VALUES (7, 12);
INSERT INTO t_similar_species (species_id, similar_species_id) VALUES (7, 4);
INSERT INTO t_species_province (species_id, province_code) VALUES (8, '63');
INSERT INTO t_species_province (species_id, province_code) VALUES (8, '54');
INSERT INTO t_species_province (species_id, province_code) VALUES (8, '65');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (8, 'color', '棕黄');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (8, 'env', '高原草原');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (8, 'feature', '长角');
INSERT INTO t_similar_species (species_id, similar_species_id) VALUES (8, 2);
INSERT INTO t_similar_species (species_id, similar_species_id) VALUES (8, 17);
INSERT INTO t_species_province (species_id, province_code) VALUES (9, '34');
INSERT INTO t_species_province (species_id, province_code) VALUES (9, '33');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (9, 'color', '深褐');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (9, 'env', '湿地沼泽');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (9, 'env', '溪流河流');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (9, 'feature', '鳞甲');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (9, 'feature', '背部骨板');
INSERT INTO t_similar_species (species_id, similar_species_id) VALUES (9, 10);
INSERT INTO t_similar_species (species_id, similar_species_id) VALUES (9, 19);
INSERT INTO t_species_province (species_id, province_code) VALUES (10, '61');
INSERT INTO t_species_province (species_id, province_code) VALUES (10, '42');
INSERT INTO t_species_province (species_id, province_code) VALUES (10, '43');
INSERT INTO t_species_province (species_id, province_code) VALUES (10, '51');
INSERT INTO t_species_province (species_id, province_code) VALUES (10, '52');
INSERT INTO t_species_province (species_id, province_code) VALUES (10, '50');
INSERT INTO t_species_province (species_id, province_code) VALUES (10, '45');
INSERT INTO t_species_province (species_id, province_code) VALUES (10, '36');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (10, 'color', '深褐');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (10, 'env', '溪流河流');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (10, 'feature', '扁头黏滑');
INSERT INTO t_similar_species (species_id, similar_species_id) VALUES (10, 9);
INSERT INTO t_similar_species (species_id, similar_species_id) VALUES (10, 19);
INSERT INTO t_species_province (species_id, province_code) VALUES (11, '44');
INSERT INTO t_species_province (species_id, province_code) VALUES (11, '45');
INSERT INTO t_species_province (species_id, province_code) VALUES (11, '53');
INSERT INTO t_species_province (species_id, province_code) VALUES (11, '35');
INSERT INTO t_species_province (species_id, province_code) VALUES (11, '33');
INSERT INTO t_species_province (species_id, province_code) VALUES (11, '36');
INSERT INTO t_species_province (species_id, province_code) VALUES (11, '43');
INSERT INTO t_species_province (species_id, province_code) VALUES (11, '46');
INSERT INTO t_species_province (species_id, province_code) VALUES (11, '71');
INSERT INTO t_species_province (species_id, province_code) VALUES (11, '81');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (11, 'color', '深褐');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (11, 'env', '森林');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (11, 'env', '灌丛草地');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (11, 'feature', '鳞甲');
INSERT INTO t_similar_species (species_id, similar_species_id) VALUES (11, 18);
INSERT INTO t_similar_species (species_id, similar_species_id) VALUES (11, 16);
INSERT INTO t_species_province (species_id, province_code) VALUES (12, '53');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (12, 'color', '翠绿');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (12, 'color', '蓝绿');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (12, 'env', '热带雨林');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (12, 'env', '灌丛草地');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (12, 'env', '溪流河流');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (12, 'feature', '蓝绿尾屏');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (12, 'feature', '高挑长腿');
INSERT INTO t_similar_species (species_id, similar_species_id) VALUES (12, 14);
INSERT INTO t_similar_species (species_id, similar_species_id) VALUES (12, 7);
INSERT INTO t_species_province (species_id, province_code) VALUES (13, '35');
INSERT INTO t_species_province (species_id, province_code) VALUES (13, '44');
INSERT INTO t_species_province (species_id, province_code) VALUES (13, '45');
INSERT INTO t_species_province (species_id, province_code) VALUES (13, '46');
INSERT INTO t_species_province (species_id, province_code) VALUES (13, '71');
INSERT INTO t_species_province (species_id, province_code) VALUES (13, '81');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (13, 'color', '粉红');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (13, 'env', '近岸海域');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (13, 'feature', '粉红体色');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (13, 'feature', '背鳍长尾');
INSERT INTO t_similar_species (species_id, similar_species_id) VALUES (13, 19);
INSERT INTO t_similar_species (species_id, similar_species_id) VALUES (13, 7);
INSERT INTO t_species_province (species_id, province_code) VALUES (14, '14');
INSERT INTO t_species_province (species_id, province_code) VALUES (14, '13');
INSERT INTO t_species_province (species_id, province_code) VALUES (14, '61');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (14, 'color', '深褐');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (14, 'env', '森林');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (14, 'feature', '蓬松长尾');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (14, 'feature', '高挑长腿');
INSERT INTO t_similar_species (species_id, similar_species_id) VALUES (14, 12);
INSERT INTO t_similar_species (species_id, similar_species_id) VALUES (14, 3);
INSERT INTO t_species_province (species_id, province_code) VALUES (15, '63');
INSERT INTO t_species_province (species_id, province_code) VALUES (15, '54');
INSERT INTO t_species_province (species_id, province_code) VALUES (15, '62');
INSERT INTO t_species_province (species_id, province_code) VALUES (15, '51');
INSERT INTO t_species_province (species_id, province_code) VALUES (15, '53');
INSERT INTO t_species_province (species_id, province_code) VALUES (15, '52');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (15, 'color', '灰白');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (15, 'color', '黑白');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (15, 'env', '湿地沼泽');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (15, 'env', '高原草原');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (15, 'feature', '黑白配色');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (15, 'feature', '高挑长腿');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (15, 'feature', '头顶红冠');
INSERT INTO t_similar_species (species_id, similar_species_id) VALUES (15, 3);
INSERT INTO t_similar_species (species_id, similar_species_id) VALUES (15, 8);
INSERT INTO t_species_province (species_id, province_code) VALUES (16, '46');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (16, 'color', '金黄');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (16, 'color', '黑白');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (16, 'env', '热带雨林');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (16, 'feature', '金色毛发');
INSERT INTO t_similar_species (species_id, similar_species_id) VALUES (16, 5);
INSERT INTO t_similar_species (species_id, similar_species_id) VALUES (16, 12);
INSERT INTO t_species_province (species_id, province_code) VALUES (17, '32');
INSERT INTO t_species_province (species_id, province_code) VALUES (17, '42');
INSERT INTO t_species_province (species_id, province_code) VALUES (17, '43');
INSERT INTO t_species_province (species_id, province_code) VALUES (17, '36');
INSERT INTO t_species_province (species_id, province_code) VALUES (17, '11');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (17, 'color', '棕黄');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (17, 'env', '湿地沼泽');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (17, 'feature', '长角');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (17, 'feature', '高挑长腿');
INSERT INTO t_similar_species (species_id, similar_species_id) VALUES (17, 8);
INSERT INTO t_similar_species (species_id, similar_species_id) VALUES (17, 4);
INSERT INTO t_species_province (species_id, province_code) VALUES (18, '51');
INSERT INTO t_species_province (species_id, province_code) VALUES (18, '53');
INSERT INTO t_species_province (species_id, province_code) VALUES (18, '54');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (18, 'color', '橙红');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (18, 'color', '深褐');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (18, 'env', '森林');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (18, 'env', '竹林');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (18, 'feature', '圆耳');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (18, 'feature', '蓬松长尾');
INSERT INTO t_similar_species (species_id, similar_species_id) VALUES (18, 1);
INSERT INTO t_similar_species (species_id, similar_species_id) VALUES (18, 5);
INSERT INTO t_species_province (species_id, province_code) VALUES (19, '31');
INSERT INTO t_species_province (species_id, province_code) VALUES (19, '32');
INSERT INTO t_species_province (species_id, province_code) VALUES (19, '33');
INSERT INTO t_species_province (species_id, province_code) VALUES (19, '34');
INSERT INTO t_species_province (species_id, province_code) VALUES (19, '36');
INSERT INTO t_species_province (species_id, province_code) VALUES (19, '42');
INSERT INTO t_species_province (species_id, province_code) VALUES (19, '43');
INSERT INTO t_species_province (species_id, province_code) VALUES (19, '50');
INSERT INTO t_species_province (species_id, province_code) VALUES (19, '51');
INSERT INTO t_species_province (species_id, province_code) VALUES (19, '35');
INSERT INTO t_species_province (species_id, province_code) VALUES (19, '44');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (19, 'color', '灰白');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (19, 'env', '溪流河流');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (19, 'env', '近岸海域');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (19, 'feature', '背部骨板');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (19, 'feature', '背鳍长尾');
INSERT INTO t_similar_species (species_id, similar_species_id) VALUES (19, 13);
INSERT INTO t_similar_species (species_id, similar_species_id) VALUES (19, 9);
INSERT INTO t_species_province (species_id, province_code) VALUES (20, '35');
INSERT INTO t_species_province (species_id, province_code) VALUES (20, '44');
INSERT INTO t_species_province (species_id, province_code) VALUES (20, '45');
INSERT INTO t_species_province (species_id, province_code) VALUES (20, '46');
INSERT INTO t_species_province (species_id, province_code) VALUES (20, '36');
INSERT INTO t_species_province (species_id, province_code) VALUES (20, '33');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (20, 'color', '翠绿');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (20, 'color', '金黄');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (20, 'env', '森林');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (20, 'feature', '翠绿金斑');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (20, 'feature', '细长尾突');
INSERT INTO t_similar_species (species_id, similar_species_id) VALUES (20, 11);
INSERT INTO t_similar_species (species_id, similar_species_id) VALUES (20, 12);

-- ---------------------------- 生态关系 ----------------------------
INSERT INTO t_relation (species_a_id, species_b_id, rel_type, note) VALUES (4, 17, 'predation', '东北虎以麋鹿等大中型有蹄类为猎物，麋鹿是其在湿地边缘潜在的食物来源之一。');
INSERT INTO t_relation (species_a_id, species_b_id, rel_type, note) VALUES (2, 8, 'predation', '雪豹偶尔捕食藏羚，但藏羚并非其主要猎物，岩羊与北山羊才是雪豹的主食。');
INSERT INTO t_relation (species_a_id, species_b_id, rel_type, note) VALUES (1, 18, 'food', '大熊猫与小熊猫同域分布且都以竹类为主食，存在一定程度食物资源重叠；两者都演化出了握持竹枝的“伪拇指”。');
INSERT INTO t_relation (species_a_id, species_b_id, rel_type, note) VALUES (1, 5, 'region', '同属四川、陕西、甘肃的秦岭—岷山山地森林生态系统，是典型的同域分布物种。');
INSERT INTO t_relation (species_a_id, species_b_id, rel_type, note) VALUES (1, 6, 'region', '陕西秦岭是二者的共同家园：大熊猫栖息于中高山竹林，朱鹮活动于低海拔河谷稻田。');
INSERT INTO t_relation (species_a_id, species_b_id, rel_type, note) VALUES (5, 18, 'habitat', '都依赖亚高山针阔混交林及其林下竹类，栖息环境高度重叠。');
INSERT INTO t_relation (species_a_id, species_b_id, rel_type, note) VALUES (3, 15, 'taxon', '同属鹤科，均为大型涉禽，但丹顶鹤在低海拔湿地繁殖，黑颈鹤则为高原特有。');
INSERT INTO t_relation (species_a_id, species_b_id, rel_type, note) VALUES (3, 17, 'habitat', '江苏盐城等沿海湿地既是丹顶鹤的越冬地，也是麋鹿重引入种群的栖息地。');
INSERT INTO t_relation (species_a_id, species_b_id, rel_type, note) VALUES (3, 4, 'region', '在黑龙江、吉林两省均有收录记录，但活动生境不同：虎在森林，鹤在湿地。');
INSERT INTO t_relation (species_a_id, species_b_id, rel_type, note) VALUES (12, 14, 'taxon', '同属雉科，都是中国珍稀的大型雉类，分别栖息于云南热带季雨林与华北山地森林。');
INSERT INTO t_relation (species_a_id, species_b_id, rel_type, note) VALUES (4, 2, 'taxon', '同属猫科豹属，是两种不同海拔与气候带里的顶级捕食者。');
INSERT INTO t_relation (species_a_id, species_b_id, rel_type, note) VALUES (2, 15, 'region', '在青海、西藏、甘肃、四川等青藏高原省区共同收录，分别代表高山捕食者与高原湿地旗舰鸟类。');
INSERT INTO t_relation (species_a_id, species_b_id, rel_type, note) VALUES (8, 15, 'habitat', '共享青藏高原高寒草原与湿地景观，藏羚是黑颈鹤高原家园中的邻居。');
INSERT INTO t_relation (species_a_id, species_b_id, rel_type, note) VALUES (7, 12, 'region', '同处云南热带森林生态系统，亚洲象活动于林缘沟谷，绿孔雀栖息于河谷季雨林。');
INSERT INTO t_relation (species_a_id, species_b_id, rel_type, note) VALUES (7, 11, 'region', '云南是二者的共同分布区，亚洲象的取食和活动可间接改变林下微生境。');
INSERT INTO t_relation (species_a_id, species_b_id, rel_type, note) VALUES (7, 16, 'habitat', '都依赖热带雨林，分处云南与海南的岛屿雨林与大陆雨林。');
INSERT INTO t_relation (species_a_id, species_b_id, rel_type, note) VALUES (16, 11, 'region', '海南是二者的共同收录地区，均为热带森林生态系统的珍稀居民。');
INSERT INTO t_relation (species_a_id, species_b_id, rel_type, note) VALUES (13, 19, 'habitat', '中华鲟幼鱼在长江口及近海育肥，与中华白海豚共享河口—近岸水域。');
INSERT INTO t_relation (species_a_id, species_b_id, rel_type, note) VALUES (11, 20, 'region', '在福建、广东、广西、海南、江西、浙江等六个省区均被收录，是华南常绿阔叶林中的“隐秘邻居”。');
INSERT INTO t_relation (species_a_id, species_b_id, rel_type, note) VALUES (9, 17, 'habitat', '在长江中下游湿地重建种群，扬子鳄栖于塘沼，麋鹿活动于滩涂芦苇荡。');
INSERT INTO t_relation (species_a_id, species_b_id, rel_type, note) VALUES (9, 10, 'habitat', '都是中国特有的淡水两栖爬行动物，分别代表湿地与山溪的古老孑遗类群。');
INSERT INTO t_relation (species_a_id, species_b_id, rel_type, note) VALUES (10, 19, 'habitat', '大鲵栖息于长江流域山溪，中华鲟洄游于长江干流，依水而生的古老物种共享长江水系。');
INSERT INTO t_relation (species_a_id, species_b_id, rel_type, note) VALUES (14, 1, 'region', '陕西黄龙山与秦岭同属陕西省收录记录，分别代表华北山地与秦岭南麓的珍稀特有物种。');
INSERT INTO t_relation (species_a_id, species_b_id, rel_type, note) VALUES (6, 3, 'habitat', '朱鹮与丹顶鹤都需要连片的湿地—农田复合生境，是湿地健康的指示物种。');

-- ---------------------------- 题库 ----------------------------
INSERT INTO t_question (id, qtype, question, options, answer, explain_text, source) VALUES (1, '保护常识', '我国唯一的本土原生孔雀是下列哪一种？', '[{"t":"绿孔雀","ok":true},{"t":"蓝孔雀","ok":false},{"t":"白孔雀","ok":false},{"t":"刚果孔雀","ok":false}]', 0, '蓝孔雀是外来引进种，绿孔雀才是我国原生的“百鸟之王”原型，仅分布于云南。', 'system');
INSERT INTO t_question (id, qtype, question, options, answer, explain_text, source) VALUES (2, '保护常识', '下列哪种动物被 IUCN 红色名录评估为“野外灭绝（EW）”，如今依赖重引入与人工种群延续？', '[{"t":"麋鹿","ok":true},{"t":"藏羚","ok":false},{"t":"大熊猫","ok":false},{"t":"扬子鳄","ok":false}]', 0, '麋鹿曾于 19 世纪末在野外灭绝，1985 年起从英国引回重引入，如今已重建多个半野生种群。', 'system');
INSERT INTO t_question (id, qtype, question, options, answer, explain_text, source) VALUES (3, '保护常识', '被誉为“水中活化石”“水中大熊猫”，具有 1.4 亿年演化史的洄游鱼类是？', '[{"t":"中华鲟","ok":true},{"t":"大鲵","ok":false},{"t":"中华白海豚","ok":false},{"t":"扬子鳄","ok":false}]', 0, '中华鲟是大型溯河洄游鱼类，1988 年被列为国家一级保护动物。', 'system');
INSERT INTO t_question (id, qtype, question, options, answer, explain_text, source) VALUES (4, '保护常识', '我国唯一被列为国家一级保护动物的蝴蝶是？', '[{"t":"金斑喙凤蝶","ok":true},{"t":"中华凤蝶","ok":false},{"t":"枯叶蝶","ok":false},{"t":"蓝闪蝶","ok":false}]', 0, '金斑喙凤蝶被誉为“蝶中皇后”，是我国唯一国家一级保护蝴蝶。', 'system');
INSERT INTO t_question (id, qtype, question, options, answer, explain_text, source) VALUES (5, '保护常识', '2021 年版《国家重点保护野生动物名录》中，下列哪种动物属于国家二级保护野生动物？', '[{"t":"大鲵","ok":true},{"t":"中华穿山甲","ok":false},{"t":"褐马鸡","ok":false},{"t":"绿孔雀","ok":false}]', 0, '大鲵与小熊猫在 2021 年名录中列为国家二级，其余均为国家一级。', 'system');
INSERT INTO t_question (id, qtype, question, options, answer, explain_text, source) VALUES (6, '保护常识', '“一夫一妻、双鹤对鸣”，被古人视为仙鹤的是？', '[{"t":"丹顶鹤","ok":true},{"t":"朱鹮","ok":false},{"t":"黑颈鹤","ok":false},{"t":"褐马鸡","ok":false}]', 0, '丹顶鹤头顶裸露皮肤呈鲜红色，俗名仙鹤，是东亚湿地旗舰物种。', 'system');
INSERT INTO t_question (id, qtype, question, options, answer, explain_text, source) VALUES (7, '学名辨识', '以下哪一项是「大熊猫」的拉丁学名？', '[{"t":"Ailuropoda melanoleuca","ok":true},{"t":"Panthera tigris altaica","ok":false},{"t":"Elephas maximus","ok":false},{"t":"Andrias davidianus","ok":false}]', 0, '「大熊猫」的拉丁学名为 Ailuropoda melanoleuca。', 'system');
INSERT INTO t_question (id, qtype, question, options, answer, explain_text, source) VALUES (8, '学名辨识', '以下哪一项是「雪豹」的拉丁学名？', '[{"t":"Rhinopithecus roxellana","ok":false},{"t":"Pantholops hodgsonii","ok":false},{"t":"Manis pentadactyla","ok":false},{"t":"Panthera uncia","ok":true}]', 3, '「雪豹」的拉丁学名为 Panthera uncia。', 'system');
INSERT INTO t_question (id, qtype, question, options, answer, explain_text, source) VALUES (9, '学名辨识', '以下哪一项是「丹顶鹤」的拉丁学名？', '[{"t":"Alligator sinensis","ok":false},{"t":"Pavo muticus","ok":false},{"t":"Grus japonensis","ok":true},{"t":"Nipponia nippon","ok":false}]', 2, '「丹顶鹤」的拉丁学名为 Grus japonensis。', 'system');
INSERT INTO t_question (id, qtype, question, options, answer, explain_text, source) VALUES (10, '学名辨识', '以下哪一项是「东北虎」的拉丁学名？', '[{"t":"Sousa chinensis","ok":false},{"t":"Panthera tigris altaica","ok":true},{"t":"Elephas maximus","ok":false},{"t":"Andrias davidianus","ok":false}]', 1, '「东北虎」的拉丁学名为 Panthera tigris altaica。', 'system');
INSERT INTO t_question (id, qtype, question, options, answer, explain_text, source) VALUES (11, '学名辨识', '以下哪一项是「川金丝猴」的拉丁学名？', '[{"t":"Rhinopithecus roxellana","ok":true},{"t":"Pantholops hodgsonii","ok":false},{"t":"Manis pentadactyla","ok":false},{"t":"Crossoptilon mantchuricum","ok":false}]', 0, '「川金丝猴」的拉丁学名为 Rhinopithecus roxellana。', 'system');
INSERT INTO t_question (id, qtype, question, options, answer, explain_text, source) VALUES (12, '学名辨识', '以下哪一项是「朱鹮」的拉丁学名？', '[{"t":"Alligator sinensis","ok":false},{"t":"Pavo muticus","ok":false},{"t":"Grus nigricollis","ok":false},{"t":"Nipponia nippon","ok":true}]', 3, '「朱鹮」的拉丁学名为 Nipponia nippon。', 'system');
INSERT INTO t_question (id, qtype, question, options, answer, explain_text, source) VALUES (13, '学名辨识', '以下哪一项是「亚洲象」的拉丁学名？', '[{"t":"Sousa chinensis","ok":false},{"t":"Nomascus hainanus","ok":false},{"t":"Elephas maximus","ok":true},{"t":"Andrias davidianus","ok":false}]', 2, '「亚洲象」的拉丁学名为 Elephas maximus。', 'system');
INSERT INTO t_question (id, qtype, question, options, answer, explain_text, source) VALUES (14, '学名辨识', '以下哪一项是「藏羚」的拉丁学名？', '[{"t":"Elaphurus davidianus","ok":false},{"t":"Pantholops hodgsonii","ok":true},{"t":"Manis pentadactyla","ok":false},{"t":"Crossoptilon mantchuricum","ok":false}]', 1, '「藏羚」的拉丁学名为 Pantholops hodgsonii。', 'system');
INSERT INTO t_question (id, qtype, question, options, answer, explain_text, source) VALUES (15, '学名辨识', '以下哪一项是「扬子鳄」的拉丁学名？', '[{"t":"Alligator sinensis","ok":true},{"t":"Pavo muticus","ok":false},{"t":"Grus nigricollis","ok":false},{"t":"Ailurus fulgens","ok":false}]', 0, '「扬子鳄」的拉丁学名为 Alligator sinensis。', 'system');
INSERT INTO t_question (id, qtype, question, options, answer, explain_text, source) VALUES (16, '学名辨识', '以下哪一项是「大鲵」的拉丁学名？', '[{"t":"Sousa chinensis","ok":false},{"t":"Nomascus hainanus","ok":false},{"t":"Acipenser sinensis","ok":false},{"t":"Andrias davidianus","ok":true}]', 3, '「大鲵」的拉丁学名为 Andrias davidianus。', 'system');
INSERT INTO t_question (id, qtype, question, options, answer, explain_text, source) VALUES (17, '学名辨识', '以下哪一项是「中华穿山甲」的拉丁学名？', '[{"t":"Elaphurus davidianus","ok":false},{"t":"Teinopalpus aureus","ok":false},{"t":"Manis pentadactyla","ok":true},{"t":"Crossoptilon mantchuricum","ok":false}]', 2, '「中华穿山甲」的拉丁学名为 Manis pentadactyla。', 'system');
INSERT INTO t_question (id, qtype, question, options, answer, explain_text, source) VALUES (18, '学名辨识', '以下哪一项是「绿孔雀」的拉丁学名？', '[{"t":"Ailuropoda melanoleuca","ok":false},{"t":"Pavo muticus","ok":true},{"t":"Grus nigricollis","ok":false},{"t":"Ailurus fulgens","ok":false}]', 1, '「绿孔雀」的拉丁学名为 Pavo muticus。', 'system');
INSERT INTO t_question (id, qtype, question, options, answer, explain_text, source) VALUES (19, '学名辨识', '以下哪一项是「中华白海豚」的拉丁学名？', '[{"t":"Sousa chinensis","ok":true},{"t":"Nomascus hainanus","ok":false},{"t":"Acipenser sinensis","ok":false},{"t":"Panthera uncia","ok":false}]', 0, '「中华白海豚」的拉丁学名为 Sousa chinensis。', 'system');
INSERT INTO t_question (id, qtype, question, options, answer, explain_text, source) VALUES (20, '学名辨识', '以下哪一项是「褐马鸡」的拉丁学名？', '[{"t":"Elaphurus davidianus","ok":false},{"t":"Teinopalpus aureus","ok":false},{"t":"Grus japonensis","ok":false},{"t":"Crossoptilon mantchuricum","ok":true}]', 3, '「褐马鸡」的拉丁学名为 Crossoptilon mantchuricum。', 'system');
INSERT INTO t_question (id, qtype, question, options, answer, explain_text, source) VALUES (21, '学名辨识', '以下哪一项是「黑颈鹤」的拉丁学名？', '[{"t":"Ailuropoda melanoleuca","ok":false},{"t":"Panthera tigris altaica","ok":false},{"t":"Grus nigricollis","ok":true},{"t":"Ailurus fulgens","ok":false}]', 2, '「黑颈鹤」的拉丁学名为 Grus nigricollis。', 'system');
INSERT INTO t_question (id, qtype, question, options, answer, explain_text, source) VALUES (22, '学名辨识', '以下哪一项是「海南长臂猿」的拉丁学名？', '[{"t":"Rhinopithecus roxellana","ok":false},{"t":"Nomascus hainanus","ok":true},{"t":"Acipenser sinensis","ok":false},{"t":"Panthera uncia","ok":false}]', 1, '「海南长臂猿」的拉丁学名为 Nomascus hainanus。', 'system');
INSERT INTO t_question (id, qtype, question, options, answer, explain_text, source) VALUES (23, '学名辨识', '以下哪一项是「麋鹿」的拉丁学名？', '[{"t":"Elaphurus davidianus","ok":true},{"t":"Teinopalpus aureus","ok":false},{"t":"Grus japonensis","ok":false},{"t":"Nipponia nippon","ok":false}]', 0, '「麋鹿」的拉丁学名为 Elaphurus davidianus。', 'system');
INSERT INTO t_question (id, qtype, question, options, answer, explain_text, source) VALUES (24, '学名辨识', '以下哪一项是「小熊猫」的拉丁学名？', '[{"t":"Ailuropoda melanoleuca","ok":false},{"t":"Panthera tigris altaica","ok":false},{"t":"Elephas maximus","ok":false},{"t":"Ailurus fulgens","ok":true}]', 3, '「小熊猫」的拉丁学名为 Ailurus fulgens。', 'system');
INSERT INTO t_question (id, qtype, question, options, answer, explain_text, source) VALUES (25, '学名辨识', '以下哪一项是「中华鲟」的拉丁学名？', '[{"t":"Rhinopithecus roxellana","ok":false},{"t":"Pantholops hodgsonii","ok":false},{"t":"Acipenser sinensis","ok":true},{"t":"Panthera uncia","ok":false}]', 2, '「中华鲟」的拉丁学名为 Acipenser sinensis。', 'system');
INSERT INTO t_question (id, qtype, question, options, answer, explain_text, source) VALUES (26, '学名辨识', '以下哪一项是「金斑喙凤蝶」的拉丁学名？', '[{"t":"Alligator sinensis","ok":false},{"t":"Teinopalpus aureus","ok":true},{"t":"Grus japonensis","ok":false},{"t":"Nipponia nippon","ok":false}]', 1, '「金斑喙凤蝶」的拉丁学名为 Teinopalpus aureus。', 'system');
INSERT INTO t_question (id, qtype, question, options, answer, explain_text, source) VALUES (27, '濒危等级', '「大熊猫」在 IUCN 红色名录中的等级是？', '[{"t":"VU · 易危","ok":true},{"t":"CR · 极危","ok":false},{"t":"EN · 濒危","ok":false},{"t":"NT · 近危","ok":false}]', 0, '大熊猫 的 IUCN 等级为 VU（易危）。', 'system');
INSERT INTO t_question (id, qtype, question, options, answer, explain_text, source) VALUES (28, '濒危等级', '「丹顶鹤」在 IUCN 红色名录中的等级是？', '[{"t":"EN · 濒危","ok":false},{"t":"NT · 近危","ok":false},{"t":"EW · 野外灭绝","ok":false},{"t":"VU · 易危","ok":true}]', 3, '丹顶鹤 的 IUCN 等级为 VU（易危）。', 'system');
INSERT INTO t_question (id, qtype, question, options, answer, explain_text, source) VALUES (29, '濒危等级', '「川金丝猴」在 IUCN 红色名录中的等级是？', '[{"t":"VU · 易危","ok":false},{"t":"NT · 近危","ok":false},{"t":"EN · 濒危","ok":true},{"t":"CR · 极危","ok":false}]', 2, '川金丝猴 的 IUCN 等级为 EN（濒危）。', 'system');
INSERT INTO t_question (id, qtype, question, options, answer, explain_text, source) VALUES (30, '濒危等级', '「亚洲象」在 IUCN 红色名录中的等级是？', '[{"t":"EW · 野外灭绝","ok":false},{"t":"EN · 濒危","ok":true},{"t":"VU · 易危","ok":false},{"t":"NT · 近危","ok":false}]', 1, '亚洲象 的 IUCN 等级为 EN（濒危）。', 'system');
INSERT INTO t_question (id, qtype, question, options, answer, explain_text, source) VALUES (31, '濒危等级', '「扬子鳄」在 IUCN 红色名录中的等级是？', '[{"t":"CR · 极危","ok":true},{"t":"EN · 濒危","ok":false},{"t":"VU · 易危","ok":false},{"t":"NT · 近危","ok":false}]', 0, '扬子鳄 的 IUCN 等级为 CR（极危）。', 'system');
INSERT INTO t_question (id, qtype, question, options, answer, explain_text, source) VALUES (32, '濒危等级', '「中华穿山甲」在 IUCN 红色名录中的等级是？', '[{"t":"VU · 易危","ok":false},{"t":"NT · 近危","ok":false},{"t":"EW · 野外灭绝","ok":false},{"t":"CR · 极危","ok":true}]', 3, '中华穿山甲 的 IUCN 等级为 CR（极危）。', 'system');
INSERT INTO t_question (id, qtype, question, options, answer, explain_text, source) VALUES (33, '濒危等级', '「中华白海豚」在 IUCN 红色名录中的等级是？', '[{"t":"EN · 濒危","ok":false},{"t":"NT · 近危","ok":false},{"t":"VU · 易危","ok":true},{"t":"CR · 极危","ok":false}]', 2, '中华白海豚 的 IUCN 等级为 VU（易危）。', 'system');
INSERT INTO t_question (id, qtype, question, options, answer, explain_text, source) VALUES (34, '濒危等级', '「黑颈鹤」在 IUCN 红色名录中的等级是？', '[{"t":"EW · 野外灭绝","ok":false},{"t":"NT · 近危","ok":true},{"t":"EN · 濒危","ok":false},{"t":"VU · 易危","ok":false}]', 1, '黑颈鹤 的 IUCN 等级为 NT（近危）。', 'system');
INSERT INTO t_question (id, qtype, question, options, answer, explain_text, source) VALUES (35, '濒危等级', '「麋鹿」在 IUCN 红色名录中的等级是？', '[{"t":"EW · 野外灭绝","ok":true},{"t":"CR · 极危","ok":false},{"t":"EN · 濒危","ok":false},{"t":"VU · 易危","ok":false}]', 0, '麋鹿 的 IUCN 等级为 EW（野外灭绝）。', 'system');
INSERT INTO t_question (id, qtype, question, options, answer, explain_text, source) VALUES (36, '濒危等级', '「中华鲟」在 IUCN 红色名录中的等级是？', '[{"t":"VU · 易危","ok":false},{"t":"NT · 近危","ok":false},{"t":"EW · 野外灭绝","ok":false},{"t":"CR · 极危","ok":true}]', 3, '中华鲟 的 IUCN 等级为 CR（极危）。', 'system');
INSERT INTO t_question (id, qtype, question, options, answer, explain_text, source) VALUES (37, '类群归属', '「雪豹」属于下列哪一动物类群？', '[{"t":"哺乳纲","ok":true},{"t":"鸟纲","ok":false},{"t":"爬行纲","ok":false},{"t":"两栖纲","ok":false}]', 0, '雪豹 属于哺乳纲（食肉目 · 猫科）。', 'system');
INSERT INTO t_question (id, qtype, question, options, answer, explain_text, source) VALUES (38, '类群归属', '「东北虎」属于下列哪一动物类群？', '[{"t":"爬行纲","ok":false},{"t":"两栖纲","ok":false},{"t":"硬骨鱼纲","ok":false},{"t":"哺乳纲","ok":true}]', 3, '东北虎 属于哺乳纲（食肉目 · 猫科）。', 'system');
INSERT INTO t_question (id, qtype, question, options, answer, explain_text, source) VALUES (39, '类群归属', '「朱鹮」属于下列哪一动物类群？', '[{"t":"硬骨鱼纲","ok":false},{"t":"昆虫纲","ok":false},{"t":"鸟纲","ok":true},{"t":"两栖纲","ok":false}]', 2, '朱鹮 属于鸟纲（鹈形目 · 鹮科）。', 'system');
INSERT INTO t_question (id, qtype, question, options, answer, explain_text, source) VALUES (40, '类群归属', '「藏羚」属于下列哪一动物类群？', '[{"t":"两栖纲","ok":false},{"t":"哺乳纲","ok":true},{"t":"鸟纲","ok":false},{"t":"爬行纲","ok":false}]', 1, '藏羚 属于哺乳纲（偶蹄目 · 牛科）。', 'system');
INSERT INTO t_question (id, qtype, question, options, answer, explain_text, source) VALUES (41, '类群归属', '「大鲵」属于下列哪一动物类群？', '[{"t":"两栖纲","ok":true},{"t":"鸟纲","ok":false},{"t":"爬行纲","ok":false},{"t":"硬骨鱼纲","ok":false}]', 0, '大鲵 属于两栖纲（有尾目 · 隐鳃鲵科）。', 'system');
INSERT INTO t_question (id, qtype, question, options, answer, explain_text, source) VALUES (42, '类群归属', '「绿孔雀」属于下列哪一动物类群？', '[{"t":"两栖纲","ok":false},{"t":"硬骨鱼纲","ok":false},{"t":"昆虫纲","ok":false},{"t":"鸟纲","ok":true}]', 3, '绿孔雀 属于鸟纲（鸡形目 · 雉科）。', 'system');
INSERT INTO t_question (id, qtype, question, options, answer, explain_text, source) VALUES (43, '类群归属', '「褐马鸡」属于下列哪一动物类群？', '[{"t":"爬行纲","ok":false},{"t":"两栖纲","ok":false},{"t":"鸟纲","ok":true},{"t":"哺乳纲","ok":false}]', 2, '褐马鸡 属于鸟纲（鸡形目 · 雉科）。', 'system');
INSERT INTO t_question (id, qtype, question, options, answer, explain_text, source) VALUES (44, '类群归属', '「海南长臂猿」属于下列哪一动物类群？', '[{"t":"硬骨鱼纲","ok":false},{"t":"哺乳纲","ok":true},{"t":"爬行纲","ok":false},{"t":"两栖纲","ok":false}]', 1, '海南长臂猿 属于哺乳纲（灵长目 · 长臂猿科）。', 'system');
INSERT INTO t_question (id, qtype, question, options, answer, explain_text, source) VALUES (45, '类群归属', '「小熊猫」属于下列哪一动物类群？', '[{"t":"哺乳纲","ok":true},{"t":"两栖纲","ok":false},{"t":"硬骨鱼纲","ok":false},{"t":"昆虫纲","ok":false}]', 0, '小熊猫 属于哺乳纲（食肉目 · 小熊猫科）。', 'system');
INSERT INTO t_question (id, qtype, question, options, answer, explain_text, source) VALUES (46, '类群归属', '「金斑喙凤蝶」属于下列哪一动物类群？', '[{"t":"哺乳纲","ok":false},{"t":"鸟纲","ok":false},{"t":"爬行纲","ok":false},{"t":"昆虫纲","ok":true}]', 3, '金斑喙凤蝶 属于昆虫纲（鳞翅目 · 凤蝶科）。', 'system');
INSERT INTO t_question (id, qtype, question, options, answer, explain_text, source) VALUES (47, '食性判断', '「大熊猫」的食性类型属于？', '[{"t":"肉食性","ok":false},{"t":"杂食性","ok":false},{"t":"食虫性","ok":false},{"t":"植食性","ok":true}]', 3, '大熊猫 属于植食性动物。', 'system');
INSERT INTO t_question (id, qtype, question, options, answer, explain_text, source) VALUES (48, '食性判断', '「丹顶鹤」的食性类型属于？', '[{"t":"肉食性","ok":false},{"t":"食虫性","ok":false},{"t":"杂食性","ok":true},{"t":"植食性","ok":false}]', 2, '丹顶鹤 属于杂食性动物。', 'system');
INSERT INTO t_question (id, qtype, question, options, answer, explain_text, source) VALUES (49, '食性判断', '「川金丝猴」的食性类型属于？', '[{"t":"食虫性","ok":false},{"t":"植食性","ok":true},{"t":"肉食性","ok":false},{"t":"杂食性","ok":false}]', 1, '川金丝猴 属于植食性动物。', 'system');
INSERT INTO t_question (id, qtype, question, options, answer, explain_text, source) VALUES (50, '食性判断', '「亚洲象」的食性类型属于？', '[{"t":"植食性","ok":true},{"t":"肉食性","ok":false},{"t":"杂食性","ok":false},{"t":"食虫性","ok":false}]', 0, '亚洲象 属于植食性动物。', 'system');
INSERT INTO t_question (id, qtype, question, options, answer, explain_text, source) VALUES (51, '食性判断', '「扬子鳄」的食性类型属于？', '[{"t":"植食性","ok":false},{"t":"杂食性","ok":false},{"t":"食虫性","ok":false},{"t":"肉食性","ok":true}]', 3, '扬子鳄 属于肉食性动物。', 'system');
INSERT INTO t_question (id, qtype, question, options, answer, explain_text, source) VALUES (52, '食性判断', '「中华穿山甲」的食性类型属于？', '[{"t":"肉食性","ok":false},{"t":"杂食性","ok":false},{"t":"食虫性","ok":true},{"t":"植食性","ok":false}]', 2, '中华穿山甲 属于食虫性动物。', 'system');
INSERT INTO t_question (id, qtype, question, options, answer, explain_text, source) VALUES (53, '食性判断', '「中华白海豚」的食性类型属于？', '[{"t":"食虫性","ok":false},{"t":"肉食性","ok":true},{"t":"植食性","ok":false},{"t":"杂食性","ok":false}]', 1, '中华白海豚 属于肉食性动物。', 'system');
INSERT INTO t_question (id, qtype, question, options, answer, explain_text, source) VALUES (54, '食性判断', '「黑颈鹤」的食性类型属于？', '[{"t":"杂食性","ok":true},{"t":"植食性","ok":false},{"t":"肉食性","ok":false},{"t":"食虫性","ok":false}]', 0, '黑颈鹤 属于杂食性动物。', 'system');
INSERT INTO t_question (id, qtype, question, options, answer, explain_text, source) VALUES (55, '食性判断', '「麋鹿」的食性类型属于？', '[{"t":"肉食性","ok":false},{"t":"杂食性","ok":false},{"t":"食虫性","ok":false},{"t":"植食性","ok":true}]', 3, '麋鹿 属于植食性动物。', 'system');
INSERT INTO t_question (id, qtype, question, options, answer, explain_text, source) VALUES (56, '食性判断', '「中华鲟」的食性类型属于？', '[{"t":"杂食性","ok":false},{"t":"食虫性","ok":false},{"t":"肉食性","ok":true},{"t":"植食性","ok":false}]', 2, '中华鲟 属于肉食性动物。', 'system');
INSERT INTO t_question (id, qtype, question, options, answer, explain_text, source) VALUES (57, '栖息环境', '「雪豹」主要栖息于下列哪种环境？', '[{"t":"高山雪线","ok":true},{"t":"森林","ok":false},{"t":"竹林","ok":false},{"t":"湿地沼泽","ok":false}]', 0, '雪豹 主要栖息于高山雪线等环境。', 'system');
INSERT INTO t_question (id, qtype, question, options, answer, explain_text, source) VALUES (58, '栖息环境', '「东北虎」主要栖息于下列哪种环境？', '[{"t":"高山雪线","ok":false},{"t":"湿地沼泽","ok":false},{"t":"高原草原","ok":false},{"t":"森林","ok":true}]', 3, '东北虎 主要栖息于森林等环境。', 'system');
INSERT INTO t_question (id, qtype, question, options, answer, explain_text, source) VALUES (59, '栖息环境', '「朱鹮」主要栖息于下列哪种环境？', '[{"t":"高原草原","ok":false},{"t":"热带雨林","ok":false},{"t":"湿地沼泽","ok":true},{"t":"高山雪线","ok":false}]', 2, '朱鹮 主要栖息于湿地沼泽、农田稻田、溪流河流等环境。', 'system');
INSERT INTO t_question (id, qtype, question, options, answer, explain_text, source) VALUES (60, '栖息环境', '「藏羚」主要栖息于下列哪种环境？', '[{"t":"溪流河流","ok":false},{"t":"高原草原","ok":true},{"t":"湿地沼泽","ok":false},{"t":"热带雨林","ok":false}]', 1, '藏羚 主要栖息于高原草原等环境。', 'system');
INSERT INTO t_question (id, qtype, question, options, answer, explain_text, source) VALUES (61, '栖息环境', '「大鲵」主要栖息于下列哪种环境？', '[{"t":"溪流河流","ok":true},{"t":"森林","ok":false},{"t":"竹林","ok":false},{"t":"高山雪线","ok":false}]', 0, '大鲵 主要栖息于溪流河流等环境。', 'system');
INSERT INTO t_question (id, qtype, question, options, answer, explain_text, source) VALUES (62, '栖息环境', '「绿孔雀」主要栖息于下列哪种环境？', '[{"t":"竹林","ok":false},{"t":"高山雪线","ok":false},{"t":"湿地沼泽","ok":false},{"t":"热带雨林","ok":true}]', 3, '绿孔雀 主要栖息于热带雨林、灌丛草地、溪流河流等环境。', 'system');
INSERT INTO t_question (id, qtype, question, options, answer, explain_text, source) VALUES (63, '栖息环境', '「褐马鸡」主要栖息于下列哪种环境？', '[{"t":"高原草原","ok":false},{"t":"热带雨林","ok":false},{"t":"森林","ok":true},{"t":"湿地沼泽","ok":false}]', 2, '褐马鸡 主要栖息于森林等环境。', 'system');
INSERT INTO t_question (id, qtype, question, options, answer, explain_text, source) VALUES (64, '栖息环境', '「海南长臂猿」主要栖息于下列哪种环境？', '[{"t":"溪流河流","ok":false},{"t":"热带雨林","ok":true},{"t":"湿地沼泽","ok":false},{"t":"高原草原","ok":false}]', 1, '海南长臂猿 主要栖息于热带雨林等环境。', 'system');
INSERT INTO t_question (id, qtype, question, options, answer, explain_text, source) VALUES (65, '栖息环境', '「小熊猫」主要栖息于下列哪种环境？', '[{"t":"森林","ok":true},{"t":"高山雪线","ok":false},{"t":"湿地沼泽","ok":false},{"t":"高原草原","ok":false}]', 0, '小熊猫 主要栖息于森林、竹林等环境。', 'system');
INSERT INTO t_question (id, qtype, question, options, answer, explain_text, source) VALUES (66, '栖息环境', '「金斑喙凤蝶」主要栖息于下列哪种环境？', '[{"t":"高山雪线","ok":false},{"t":"湿地沼泽","ok":false},{"t":"高原草原","ok":false},{"t":"森林","ok":true}]', 3, '金斑喙凤蝶 主要栖息于森林等环境。', 'system');
INSERT INTO t_question (id, qtype, question, options, answer, explain_text, source) VALUES (67, '保护级别', '2021 年《国家重点保护野生动物名录》中，下列哪种动物被列为国家二级保护野生动物？', '[{"t":"东北虎","ok":false},{"t":"藏羚","ok":false},{"t":"大鲵","ok":true},{"t":"大熊猫","ok":false}]', 2, '大鲵为国家二级保护野生动物，其余选项均为国家一级保护野生动物。', 'system');
INSERT INTO t_question (id, qtype, question, options, answer, explain_text, source) VALUES (68, '保护级别', '2021 年《国家重点保护野生动物名录》中，下列哪种动物被列为国家二级保护野生动物？', '[{"t":"扬子鳄","ok":false},{"t":"小熊猫","ok":true},{"t":"雪豹","ok":false},{"t":"川金丝猴","ok":false}]', 1, '小熊猫为国家二级保护野生动物，其余选项均为国家一级保护野生动物。', 'system');

-- ===== 新增 12 种珍稀野生动物（2026-12 扩充） =====
-- 新增 12 种中国珍稀野生动物（资料参考：中国生物志库 species.sciencereading.cn、《国家重点保护野生动物名录》2021 年版、IUCN 红色名录）
SET NAMES utf8mb4;

-- 1. 滇金丝猴
INSERT INTO t_species (code, zh, en, latin, pinyin, aliases, class_name, order_name, family, size, protection, iucn, diet_type, intro, body_len, body_weight, body_extra, body_life, appearance, habitat, diet, activity, threats, measures, facts, refs, timeline, image) VALUES
('dianmonkey', '滇金丝猴', 'Yunnan Snub-nosed Monkey', 'Rhinopithecus bieti', 'dianjinsihou', '["黑白仰鼻猴","云南仰鼻猴","雪域精灵"]', '哺乳纲', '灵长目', '猴科', '中型', '国家一级', 'EN', '植食性',
 '中国特有珍稀灵长类，栖息于滇藏交界的横断山高山针叶林，是分布海拔最高的灵长类之一，因粉红嘴唇与黑白相间的毛色被誉为“雪域精灵”。',
 '体长 52–83 cm', '体重约 9–17 kg', '尾长 51–72 cm，常超过体长', '野外约 20–25 年',
 '["全身披厚密长毛，背部、四肢外侧与头顶呈灰黑色，胸腹部及四肢内侧为灰白色，形成鲜明黑白对比。","面部裸露呈浅肉色，嘴唇鲜红，鼻梁短而上翘、鼻孔朝前，是仰鼻猴属的典型特征。","雄猴体型明显大于雌猴，头顶有黑色冠毛，尾长且毛量丰厚。"]',
 '分布于云南西北部与西藏东部交界的云岭、白马雪山、老君山等海拔 3000–4700 米的高山暗针叶林与针阔混交林；冬季大雪封山时会下移到海拔 2500 米左右的林带活动。',
 '以松萝（树挂地衣）为主要食物，兼食针叶树嫩叶、芽、花、果实、树皮和竹笋；冬季食物匮乏时松萝占比更高。',
 '白天结群在树冠与地面间觅食，群体由一雄多雌的繁殖群和若干全雄群组成，合群时可达上百只；每年 7–9 月产仔，孕期约 6–7 个月，每胎 1 仔，幼猴全身灰白。',
 '["高山森林采伐与栖息地破碎化。","放牧、采集与道路建设压缩其活动范围。","种群被分割成十余个孤立小群，遗传交流受限。"]',
 '["建立白马雪山、云岭等自然保护区，保护高山针叶林与猴群栖息地。","开展种群监测、栖息地修复与社区共管。","在滇金丝猴国家公园等地开展科普宣教与生态旅游规范管理。"]',
 '["滇金丝猴是除人类之外分布海拔最高的灵长类之一，可在海拔 4000 米以上的雪山森林中生活。","上世纪 80 年代其种群仅存约 1000 只，经数十年保护已恢复到 3800 只左右。","它们与川金丝猴同属仰鼻猴属，但毛色偏黑白，面部呈粉红色。"]',
 '["中国生物志库 ·《中国兽类分类与分布》（species.sciencereading.cn）","中国生物志库 ·《中国哺乳动物多样性及地理分布》","《国家重点保护野生动物名录》（2021 年）","IUCN Red List: Rhinopithecus bieti（EN）"]',
 '[{"stage":"交配与孕期","time":"3–6 月","desc":"猴群进入繁殖交配期，孕期约 6–7 个月，每胎 1 仔。"},{"stage":"产仔","time":"7–9 月","desc":"雌猴集中在夏季产仔，新生幼猴全身灰白，紧抱母猴腹部。"},{"stage":"幼猴成长","time":"出生后 1–2 年","desc":"幼猴以母乳为食，逐渐学习采食松萝与嫩叶，随母猴在树冠间移动。"},{"stage":"分群扩散","time":"亚成年阶段","desc":"亚成年个体离开出生群，加入全雄群或组建新的繁殖群。"}]',
 'dianmonkey.jpg');
SET @sid = LAST_INSERT_ID();
INSERT INTO t_species_province (species_id, province_code) VALUES (@sid,'53'),(@sid,'54');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (@sid,'color','黑白'),(@sid,'env','森林'),(@sid,'env','灌丛草地'),(@sid,'feature','黑白配色'),(@sid,'feature','蓬松长尾');
INSERT INTO t_similar_species (species_id, similar_species_id) SELECT @sid, id FROM t_species WHERE code='goldenmonkey';
INSERT INTO t_similar_species (species_id, similar_species_id) SELECT @sid, id FROM t_species WHERE code='gibbon';

-- 2. 羚牛
INSERT INTO t_species (code, zh, en, latin, pinyin, aliases, class_name, order_name, family, size, protection, iucn, diet_type, intro, body_len, body_weight, body_extra, body_life, appearance, habitat, diet, activity, threats, measures, facts, refs, timeline, image) VALUES
('takin', '羚牛', 'Takin', 'Budorcas taxicolor', 'lingniu', '["扭角羚","牛羚","白羊"]', '哺乳纲', '偶蹄目', '牛科', '大型', '国家一级', 'VU', '植食性',
 '栖息于中国西部高山峻岭的大型牛科动物，雌雄均长有一对向外后方扭转的粗角，秦岭种群毛色金黄，被称为“高山巨兽”。',
 '体长 170–220 cm', '体重 150–400 kg（雄兽更重）', '肩高约 100–130 cm，尾短小', '野外约 15–20 年',
 '["体型粗壮似牛，肩部高耸，四肢粗健，尾短小。","雌雄均具一对角，角基粗，向外再向后上方扭转，俗称“扭角羚”。","毛色因亚种和季节而异，秦岭种群冬季呈金黄色，川西种群偏棕黄或灰褐。"]',
 '分布于陕西秦岭、四川、云南、西藏、甘肃等地海拔 1500–4500 米的针叶林、针阔混交林和高山灌丛草甸，随季节做垂直迁移：夏季上高山草甸，冬季下至林带。',
 '以树叶、嫩枝、竹叶、青草、树皮和盐渍土为食，常组成小群沿固定兽道活动。',
 '多在清晨与傍晚活动，白天在林中休息；常 10–30 只结群，老年雄兽在繁殖季单独活动；7–8 月发情，翌年 3–5 月产仔，每胎 1 仔。',
 '["道路与林区开发割裂栖息地。","盗猎及非法贸易威胁局部种群。","旅游干扰与放牧竞争。"]',
 '["秦岭、卧龙、唐家河等自然保护区开展就地保护。","建立种群监测与反盗猎巡护体系。","开展社区共建与生态廊道建设。"]',
 '["秦岭羚牛是秦岭“四宝”之一，与大熊猫、朱鹮、川金丝猴齐名。","羚牛虽以植食为主，但性格刚烈，受伤或受惊时冲撞力极强，野外须保持距离。","它们喜欢舔食含盐的岩石和泥土，补充矿物质。"]',
 '["中国生物志库 ·《中国兽类分类与分布》（species.sciencereading.cn）","中国生物志库 ·《中国哺乳动物多样性及地理分布》","《国家重点保护野生动物名录》（2021 年）","IUCN Red List: Budorcas taxicolor（VU）"]',
 '[{"stage":"发情","time":"7–8 月","desc":"成年雄兽争相追随雌兽，常以低吼和展示角部进行竞争。"},{"stage":"产仔","time":"翌年 3–5 月","desc":"雌兽在隐蔽的灌丛或岩下产下 1 仔，幼仔出生后很快能站立行走。"},{"stage":"育幼","time":"出生后数月","desc":"幼仔跟随母兽在群体中生活，以母乳和嫩叶为食。"},{"stage":"垂直迁移","time":"随季节变化","desc":"夏季迁往高海拔草甸避暑，冬季下至林带躲避风雪。"}]',
 'takin.jpg');
SET @sid = LAST_INSERT_ID();
INSERT INTO t_species_province (species_id, province_code) VALUES (@sid,'61'),(@sid,'51'),(@sid,'62'),(@sid,'53'),(@sid,'54');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (@sid,'color','金黄'),(@sid,'env','森林'),(@sid,'env','灌丛草地'),(@sid,'feature','长角');
INSERT INTO t_similar_species (species_id, similar_species_id) SELECT @sid, id FROM t_species WHERE code='panda';
INSERT INTO t_similar_species (species_id, similar_species_id) SELECT @sid, id FROM t_species WHERE code='tibetanantelope';

-- 3. 亚洲黑熊
INSERT INTO t_species (code, zh, en, latin, pinyin, aliases, class_name, order_name, family, size, protection, iucn, diet_type, intro, body_len, body_weight, body_extra, body_life, appearance, habitat, diet, activity, threats, measures, facts, refs, timeline, image) VALUES
('blackbear', '亚洲黑熊', 'Asian Black Bear', 'Ursus thibetanus', 'yazhouheixiong', '["黑熊","黑瞎子","月熊"]', '哺乳纲', '食肉目', '熊科', '大型', '国家二级', 'VU', '杂食性',
 '胸前有一弯白色新月形斑纹是它最醒目的标志，因此又被称作“月熊”，是广泛分布于中国山地森林的大型杂食性熊类。',
 '体长 120–190 cm', '体重 60–200 kg', '肩高约 70–100 cm，尾长 6–12 cm', '野外约 20–30 年',
 '["全身被黑色长毛，毛基灰白，颈部两侧毛尤为浓密。","胸前有一道醒目的白色“V”字形或新月形斑纹，是识别亚洲黑熊的关键特征。","头部圆宽，吻部较短偏棕，耳朵大而圆，四肢粗壮，爪强健善于攀爬。"]',
 '从东北林区到西南山地、华南丘陵均有分布，栖息于海拔 1000–4000 米的阔叶林、针阔混交林和灌丛，善爬树与游泳。',
 '杂食性，以植物嫩芽、果实、坚果、浆果、竹笋和昆虫为主，也取食小型兽类、腐肉和蜂蜜；秋季大量进食储存脂肪，北方个体冬季进洞冬眠。',
 '多独居，晨昏和夜间活动，领地意识强；每年 5–7 月发情，妊娠期约 7–8 个月，每胎 1–2 仔，幼熊随母生活 1–2 年。',
 '["森林砍伐与栖息地破碎化。","非法猎捕及熊胆、熊掌等贸易。","人熊冲突与道路致死。"]',
 '["列入国家二级保护野生动物，严格管控猎捕与经营利用。","在东北虎豹国家公园、卧龙等保护区开展栖息地保护与监测。","推广社区防熊措施与替代生计，加强反盗猎执法。"]',
 '["亚洲黑熊是攀爬高手，能上树采食果实，也会在树干上留下抓痕和咬痕标记领地。","北方种群冬季会进洞冬眠数月，靠体内脂肪维持生命。","它们胸前白色斑纹的形状与大小个体差异明显，像每只熊独有的“指纹”。"]',
 '["中国生物志库 ·《中国兽类分类与分布》（species.sciencereading.cn）","《国家重点保护野生动物名录》（2021 年）","IUCN Red List: Ursus thibetanus（VU）"]',
 '[{"stage":"发情交配","time":"5–7 月","desc":"成熊在山林中寻找配偶，交配后受精卵延迟着床。"},{"stage":"产仔","time":"翌年 1–2 月","desc":"母熊多在冬眠洞中产仔，每胎 1–2 仔，幼熊出生时体小无毛。"},{"stage":"育幼","time":"出生后 1–2 年","desc":"幼熊在洞中吃母乳，春季出洞后跟随母熊学习觅食与攀爬。"},{"stage":"独立","time":"1–2 岁","desc":"幼熊逐渐离开母熊，建立自己的活动领域。"}]',
 'blackbear.jpg');
SET @sid = LAST_INSERT_ID();
INSERT INTO t_species_province (species_id, province_code) VALUES (@sid,'23'),(@sid,'22'),(@sid,'21'),(@sid,'61'),(@sid,'51'),(@sid,'62'),(@sid,'53'),(@sid,'54'),(@sid,'33'),(@sid,'35'),(@sid,'42'),(@sid,'43'),(@sid,'44'),(@sid,'45'),(@sid,'46');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (@sid,'color','深褐'),(@sid,'env','森林'),(@sid,'env','竹林'),(@sid,'feature','黑白配色'),(@sid,'feature','圆耳');
INSERT INTO t_similar_species (species_id, similar_species_id) SELECT @sid, id FROM t_species WHERE code='panda';
INSERT INTO t_similar_species (species_id, similar_species_id) SELECT @sid, id FROM t_species WHERE code='redpanda';
INSERT INTO t_similar_species (species_id, similar_species_id) SELECT @sid, id FROM t_species WHERE code='tiger';

-- 4. 长江江豚
INSERT INTO t_species (code, zh, en, latin, pinyin, aliases, class_name, order_name, family, size, protection, iucn, diet_type, intro, body_len, body_weight, body_extra, body_life, appearance, habitat, diet, activity, threats, measures, facts, refs, timeline, image) VALUES
('jiangtun', '长江江豚', 'Yangtze Finless Porpoise', 'Neophocaena asiaeorientalis', 'changjiangjiangtun', '["江猪","江猪子","微笑天使"]', '哺乳纲', '鲸目', '鼠海豚科', '中型', '国家一级', 'CR', '肉食性',
 '长江流域特有的小型齿鲸，嘴角天生上扬似在微笑，被称为“微笑天使”，是长江生态系统健康的重要指示物种。',
 '体长 1.2–1.9 m', '体重约 30–50 kg', '背鳍退化，背部中央有低矮皮肤隆起脊', '野外约 20–30 年',
 '["全身铅灰色或灰蓝色，体表光滑无毛，体型呈流线型。","头部圆钝，额部隆起，没有背鳍，仅在背部中央有一条低矮的皮肤隆起。","眼睛很小，嘴角线条上扬，看起来像在微笑；胸鳍宽圆，尾鳍呈水平状。"]',
 '分布于长江中下游干流及洞庭湖、鄱阳湖等通江湖泊，偏好流速平缓、水深较浅、有沙洲和汊道的江段与湖湾，也能适应咸淡水交界的河口环境。',
 '以小型鱼类为主，也吃虾、蟹和头足类，靠高频声呐在浑水中定位并捕食。',
 '多 2–5 头小群活动，晨昏较活跃，常浮出水面换气，呼吸间隔十多秒到一分钟；每年 4–6 月繁殖，孕期约 10–11 个月，每胎 1 仔。',
 '["航运繁忙、水下噪声与船只螺旋桨伤害。","非法捕捞与渔业资源下降导致食物不足。","水域污染、水利工程与栖息地破碎化。"]',
 '["长江十年禁渔，为江豚恢复食物资源。","建立铜陵、天鹅洲、鄱阳湖等江豚自然保护区与迁地保护群体。","开展“数字江豚”监测与航运限速、生态航道建设。"]',
 '["2022 年科考显示长江江豚自然种群约 1249 头，较 2017 年增加 23.4%，种群止跌回升。","长江江豚是长江中唯一的淡水鲸类，被称作“水中大熊猫”。","它们依靠回声定位在浑浊江水中导航和捕食，眼睛高度退化。"]',
 '["中国生物志库 ·《中国动物志》相关卷册（species.sciencereading.cn）","农业农村部 2022 年长江江豚科学考察结果","《国家重点保护野生动物名录》（2021 年）","IUCN Red List: Neophocaena asiaeorientalis（CR）"]',
 '[{"stage":"繁殖","time":"4–6 月","desc":"春季水温回升后进入繁殖期，孕期约 10–11 个月。"},{"stage":"产仔","time":"翌年春季","desc":"每胎产 1 仔，母豚有护幼行为，幼豚紧贴母豚身侧游动。"},{"stage":"育幼","time":"出生后 6–12 个月","desc":"幼豚以母乳为食，逐渐学习用回声定位捕食小鱼。"},{"stage":"群体活动","time":"全年","desc":"常以 2–5 头小群在江段与湖湾间游弋，晨昏浮出水面换气频繁。"}]',
 'jiangtun.jpg');
SET @sid = LAST_INSERT_ID();
INSERT INTO t_species_province (species_id, province_code) VALUES (@sid,'42'),(@sid,'43'),(@sid,'36'),(@sid,'34'),(@sid,'32'),(@sid,'31');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (@sid,'color','灰白'),(@sid,'env','溪流河流'),(@sid,'feature','圆头无背鳍');
INSERT INTO t_similar_species (species_id, similar_species_id) SELECT @sid, id FROM t_species WHERE code='dolphin';
INSERT INTO t_similar_species (species_id, similar_species_id) SELECT @sid, id FROM t_species WHERE code='sturgeon';

-- 5. 黑脸琵鹭
INSERT INTO t_species (code, zh, en, latin, pinyin, aliases, class_name, order_name, family, size, protection, iucn, diet_type, intro, body_len, body_weight, body_extra, body_life, appearance, habitat, diet, activity, threats, measures, facts, refs, timeline, image) VALUES
('spoonbill', '黑脸琵鹭', 'Black-faced Spoonbill', 'Platalea minor', 'heilianpilu', '["小琵鹭","黑面琵鹭","饭匙鸟"]', '鸟纲', '鹈形目', '鹮科', '中型', '国家一级', 'EN', '肉食性',
 '东亚迁徙路线上最受关注的濒危水鸟之一，因黑色裸露面部与形如琵琶的长而扁平的黑色嘴而得名。',
 '体长 60–78 cm', '体重约 1.1–2 kg', '翼展约 110–120 cm', '野外约 10–15 年',
 '["全身羽毛洁白，繁殖期后枕部有黄色丝状冠羽，胸前有淡黄色颈环。","脸部裸露皮肤为黑色，连着眼睛看似“黑脸”；嘴长而扁平，先端膨大似琵琶或汤匙。","腿修长呈黑色，趾间略具蹼，适合在浅水与泥滩涉行。"]',
 '繁殖于朝鲜半岛西海岸及中国辽东半岛、长山群岛等地的海岛岩礁，迁徙与越冬于沿海滩涂、河口湿地和鱼塘，中国江苏、上海、浙江、福建、广东、海南、台湾及香港均有越冬记录。',
 '主要在浅水与泥滩中左右扫动长嘴，捕食小鱼、虾、蟹、贝类及水生昆虫。',
 '结群营巢于海岛悬崖，每窝产卵 4–6 枚，雌雄共同孵卵和育雏；越冬期集群在滩涂与鱼塘觅食，夜晚集中栖息于安全的高处或浅滩。',
 '["沿海滩涂围垦与湿地开发导致栖息地减少。","环境污染与饵料资源下降。","繁殖地受台风和人为干扰影响。"]',
 '["建立江苏盐城、广东福田等湿地保护区，保护迁徙停歇地与越冬地。","开展环志与卫星追踪监测，深化跨国联合保护。","推动退养还滩与生态养殖，减少湿地干扰。"]',
 '["上世纪 90 年代全球黑脸琵鹭仅约 300 只，经持续保护已恢复到 6000 只以上。","它们常与白琵鹭混群，但黑脸琵鹭脸部黑色区域更大、嘴形也更纤长。","每年春季沿东亚—澳大利西亚迁飞通道往返繁殖地与越冬地。"]',
 '["中国生物志库 ·《中国动物志·鸟纲》相关卷册（species.sciencereading.cn）","《国家重点保护野生动物名录》（2021 年）","IUCN Red List: Platalea minor（EN）"]',
 '[{"stage":"北上迁徙","time":"3–4 月","desc":"越冬群体离开华南沿海，沿东部沿海迁往北方繁殖地。"},{"stage":"营巢产卵","time":"5–6 月","desc":"在海岛岩礁上结群营巢，每窝产卵 4–6 枚，雌雄轮流孵卵。"},{"stage":"育雏","time":"6–7 月","desc":"亲鸟外出捕食小鱼虾，返回巢中喂育雏鸟。"},{"stage":"南迁越冬","time":"9–11 月","desc":"幼鸟随成鸟南迁至江苏、福建、广东及港澳台沿海滩涂越冬。"}]',
 'spoonbill.jpg');
SET @sid = LAST_INSERT_ID();
INSERT INTO t_species_province (species_id, province_code) VALUES (@sid,'21'),(@sid,'32'),(@sid,'31'),(@sid,'33'),(@sid,'35'),(@sid,'44'),(@sid,'45'),(@sid,'46'),(@sid,'71'),(@sid,'81');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (@sid,'color','黑白'),(@sid,'env','湿地沼泽'),(@sid,'env','近岸海域'),(@sid,'feature','高挑长腿');
INSERT INTO t_similar_species (species_id, similar_species_id) SELECT @sid, id FROM t_species WHERE code='ibis';
INSERT INTO t_similar_species (species_id, similar_species_id) SELECT @sid, id FROM t_species WHERE code='redcrown';
INSERT INTO t_similar_species (species_id, similar_species_id) SELECT @sid, id FROM t_species WHERE code='blacknecked';

-- 6. 中华秋沙鸭
INSERT INTO t_species (code, zh, en, latin, pinyin, aliases, class_name, order_name, family, size, protection, iucn, diet_type, intro, body_len, body_weight, body_extra, body_life, appearance, habitat, diet, activity, threats, measures, facts, refs, timeline, image) VALUES
('merganser', '中华秋沙鸭', 'Scaly-sided Merganser', 'Mergus squamatus', 'zhonghuaqiushaya', '["鳞胁秋沙鸭","唐秋沙"]', '鸟纲', '雁形目', '鸭科', '中型', '国家一级', 'EN', '肉食性',
 '东亚迁徙路线上的珍稀水鸟，在我国东北山地溪流繁殖，胁部两列黑色鳞状斑纹是其标志性特征，对水质和河流环境要求极高，被称作“水质试纸”。',
 '体长 49–63 cm', '体重约 0.8–1.2 kg', '翼展约 70–85 cm', '野外约 8–12 年',
 '["雄鸟头颈呈墨绿色具金属光泽，后枕有两束延长成冠的黑色羽毛；雌鸟头颈棕褐色。","嘴细长而尖，呈鲜红色，嘴端微钩，适于潜水捕鱼。","体侧有黑白相间的鳞状斑纹，雄鸟胸腹洁白，雌鸟下体灰白。"]',
 '繁殖于中国东北长白山、小兴安岭等地的清澈山间溪流与河谷，冬季南迁至长江中下游及东南沿海的河流、水库与湖泊，偏好水质清澈、流速较缓且有沙洲的河段。',
 '以小型鱼类为主，兼食水生昆虫、环节动物和两栖类，靠潜泳追捕猎物。',
 '繁殖期成对活动，在溪流岸边的树洞或岩隙中营巢，每窝产卵 6–10 枚；越冬期常 3–5 只小群在河中潜水觅食，受惊时贴水面低飞。',
 '["河流污染与水电开发导致水质和栖息地退化。","沿岸森林采伐使营巢树洞减少。","非法捕猎与旅游干扰。"]',
 '["在长白山等地建立自然保护区，保护繁殖溪流与河岸林。","开展全国越冬同步调查和卫星追踪。","推动河流生态修复与沿岸社区共管。"]',
 '["中华秋沙鸭是第三纪冰川期残存下来的古老水鸟，全球种群数量稀少，被誉为“鸟中大熊猫”。","它们的嘴和腿为鲜红色，是野外识别的重要特征。","对水质要求很高，被视为河流生态系统健康的指示物种。"]',
 '["中国生物志库 ·《中国动物志·鸟纲》相关卷册（species.sciencereading.cn）","《国家重点保护野生动物名录》（2021 年）","IUCN Red List: Mergus squamatus（EN）"]',
 '[{"stage":"迁往繁殖地","time":"3–4 月","desc":"成对北迁至东北山间溪流，选择岸边的天然树洞作为巢址。"},{"stage":"产卵孵化","time":"4–5 月","desc":"每窝产卵 6–10 枚，雌鸟孵卵，雄鸟在附近警戒。"},{"stage":"雏鸟出巢","time":"5–6 月","desc":"雏鸟出壳后从树洞跳入溪流，由亲鸟带领学习潜泳捕食。"},{"stage":"南迁越冬","time":"10–11 月","desc":"沿河流南下，在长江中下游及东南沿海的开阔河段集群越冬。"}]',
 'merganser.jpg');
SET @sid = LAST_INSERT_ID();
INSERT INTO t_species_province (species_id, province_code) VALUES (@sid,'23'),(@sid,'22'),(@sid,'21'),(@sid,'13'),(@sid,'37'),(@sid,'36'),(@sid,'43'),(@sid,'42'),(@sid,'34'),(@sid,'33'),(@sid,'35'),(@sid,'44'),(@sid,'45'),(@sid,'51'),(@sid,'52'),(@sid,'53');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (@sid,'color','黑白'),(@sid,'env','溪流河流'),(@sid,'feature','鳞状斑纹');
INSERT INTO t_similar_species (species_id, similar_species_id) SELECT @sid, id FROM t_species WHERE code='blacknecked';
INSERT INTO t_similar_species (species_id, similar_species_id) SELECT @sid, id FROM t_species WHERE code='ibis';

-- 7. 黄腹角雉
INSERT INTO t_species (code, zh, en, latin, pinyin, aliases, class_name, order_name, family, size, protection, iucn, diet_type, intro, body_len, body_weight, body_extra, body_life, appearance, habitat, diet, activity, threats, measures, facts, refs, timeline, image) VALUES
('tragopan', '黄腹角雉', 'Cabot''s Tragopan', 'Tragopan caboti', 'huangfujiaozhi', '["角鸡","吐绶鸟"]', '鸟纲', '鸡形目', '雉科', '中型', '国家一级', 'VU', '杂食性',
 '中国特有的珍稀雉类，因腹部羽毛呈皮黄色而得名，雄鸟繁殖期会竖起头顶肉质角、展开胸前肉裙求偶，被誉为“鸟中仙子”。',
 '体长 50–65 cm（雄鸟大于雌鸟）', '体重约 1.0–1.5 kg', '尾长约 20–25 cm', '野外约 8–12 年',
 '["雄鸟上体栗褐色，密布黑缘淡黄色圆斑，形似鳞片；雌鸟棕灰褐色，斑纹不显，便于隐匿。","雄鸟头顶黑色，具黑色与栗红色羽冠，脸部裸露皮肤呈鲜红色，喉下有橙黄色肉裙。","腹部羽毛呈皮黄色，雄鸟繁殖期头顶可竖起一对浅蓝色肉质角。"]',
 '分布于浙江、福建、江西、湖南、广东、广西等地海拔 800–1400 米的亚热带常绿阔叶林、针阔混交林和竹林边缘，偏好林下有密集灌木与苔藓的湿润生境。',
 '以植物嫩叶、芽、果实、种子、蕨类和苔藓为食，也啄食昆虫和螺类。',
 '多成对或单独活动，清晨和傍晚在林地地面觅食，受惊时短距离滑翔上树；3–5 月繁殖，雄鸟登高鸣叫求偶，在树上营巢，每窝产卵 2–4 枚。',
 '["亚热带常绿阔叶林砍伐使栖息地破碎化。","非法猎捕与鸟卵采集。","种群密度低、繁殖率不高。"]',
 '["建立福建天宝岩、浙江乌岩岭等保护区，保护典型栖息地。","开展人工繁育与野外放归研究。","加强社区宣传与反盗猎巡护。"]',
 '["黄腹角雉是中国特有的珍稀濒危雉类，野外种群数量稀少。","雄鸟求偶时会展开胸前肉裙并竖起头顶肉角，还会发出低沉鸣声。","雄鸟羽色华丽，雌鸟以棕褐色斑驳羽色与落叶层融为一体。"]',
 '["中国生物志库 ·《中国动物志·鸟纲》相关卷册（species.sciencereading.cn）","《国家重点保护野生动物名录》（2021 年）","IUCN Red List: Tragopan caboti（VU）"]',
 '[{"stage":"求偶炫耀","time":"3–4 月","desc":"雄鸟登高鸣叫，竖起头顶肉质角、展开胸前肉裙向雌鸟求偶。"},{"stage":"营巢产卵","time":"4–5 月","desc":"在树干或树桩上营巢，每窝产卵 2–4 枚。"},{"stage":"孵卵","time":"约 28 天","desc":"以雌鸟孵卵为主，雄鸟在附近活动警戒。"},{"stage":"育雏","time":"出壳后数周","desc":"雏鸟早成，出壳不久即可随母鸟在林地地面觅食。"}]',
 'tragopan.jpg');
SET @sid = LAST_INSERT_ID();
INSERT INTO t_species_province (species_id, province_code) VALUES (@sid,'33'),(@sid,'35'),(@sid,'36'),(@sid,'43'),(@sid,'44'),(@sid,'45'),(@sid,'52');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (@sid,'color','棕黄'),(@sid,'env','森林'),(@sid,'env','竹林'),(@sid,'feature','红色脸颊');
INSERT INTO t_similar_species (species_id, similar_species_id) SELECT @sid, id FROM t_species WHERE code='browneared';
INSERT INTO t_similar_species (species_id, similar_species_id) SELECT @sid, id FROM t_species WHERE code='greenpeafowl';

-- 8. 莽山原矛头蝮
INSERT INTO t_species (code, zh, en, latin, pinyin, aliases, class_name, order_name, family, size, protection, iucn, diet_type, intro, body_len, body_weight, body_extra, body_life, appearance, habitat, diet, activity, threats, measures, facts, refs, timeline, image) VALUES
('mangshanviper', '莽山原矛头蝮', 'Mangshan Pit Viper', 'Protobothrops mangshanensis', 'mangshanyuanmaotoufu', '["莽山烙铁头蛇","白尾蛇","小青龙","罕蛇"]', '爬行纲', '有鳞目', '蝰科', '中型', '国家一级', 'EN', '肉食性',
 '1990 年才被科学命名的中国特有大型毒蛇，因头部三角形似烙铁、通身草绿与黑褐交织的迷彩花纹而得名，被称作“蛇中大熊猫”。',
 '体长可达约 2 m', '体重 2–5 kg', '头呈三角形，具颊窝与管牙', '人工饲养可达 10 年以上',
 '["体型粗壮，通身黑褐色与草绿色小斑交织，形成细密的网状迷彩花纹，尾端呈白色。","头部呈三角形，略似烙铁，头侧有颊窝和管牙，是典型的蝰科毒蛇。","体表鳞片粗糙具棱，与苔藓、落叶背景高度融合，静止时极难被发现。"]',
 '仅分布于湖南莽山、广东南岭一带海拔 700–1300 米的常绿阔叶林与针阔混交林，多在沟谷、溪边和潮湿岩缝附近活动。',
 '以小型哺乳动物、蛙类、蜥蜴和鸟类为食，靠颊窝感知热源，夜间伏击捕食。',
 '属夜行性蛇类，白天隐蔽在岩缝、树根或落叶层中，傍晚和夜间活动；每年 6–7 月产卵，每窝 20 枚左右。',
 '["分布区极其狭小，种群数量稀少。","非法捕捉与观赏贸易。","旅游开发和栖息地破坏。"]',
 '["湖南莽山国家级自然保护区开展就地保护与种群监测。","列入国家一级保护野生动物，严厉打击非法捕猎与贸易。","开展人工繁育与科研监测。"]',
 '["莽山原矛头蝮于 1990 年被正式描述为新物种，是蛇类中发现较晚的大型毒蛇。","因其草绿色迷彩花纹和白色尾尖，在当地被称作“小青龙”“白尾蛇”。","它咬伤可致严重中毒，野外遇到切勿靠近或挑逗。"]',
 '["中国生物志库 ·《中国动物志》相关卷册（species.sciencereading.cn）","《国家重点保护野生动物名录》（2021 年）","IUCN Red List: Protobothrops mangshanensis（EN）"]',
 '[{"stage":"出蛰活动","time":"4–5 月","desc":"气温回升后离开越冬岩缝，开始在林间沟谷活动觅食。"},{"stage":"繁殖交配","time":"5–6 月","desc":"成蛇在夜间活动频繁，寻找配偶交配。"},{"stage":"产卵","time":"6–7 月","desc":"雌蛇在潮湿落叶层或岩缝中产卵，每窝约 20 枚。"},{"stage":"幼蛇出壳","time":"8–9 月","desc":"幼蛇孵化后即能独立生活，捕食小型蛙类与鼠类。"}]',
 'mangshanviper.jpg');
SET @sid = LAST_INSERT_ID();
INSERT INTO t_species_province (species_id, province_code) VALUES (@sid,'43'),(@sid,'44');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (@sid,'color','翠绿'),(@sid,'color','深褐'),(@sid,'env','森林'),(@sid,'env','溪流河流'),(@sid,'feature','迷彩花纹');
INSERT INTO t_similar_species (species_id, similar_species_id) SELECT @sid, id FROM t_species WHERE code='alligator';
INSERT INTO t_similar_species (species_id, similar_species_id) SELECT @sid, id FROM t_species WHERE code='salamander';

-- 9. 玳瑁
INSERT INTO t_species (code, zh, en, latin, pinyin, aliases, class_name, order_name, family, size, protection, iucn, diet_type, intro, body_len, body_weight, body_extra, body_life, appearance, habitat, diet, activity, threats, measures, facts, refs, timeline, image) VALUES
('hawksbill', '玳瑁', 'Hawksbill Turtle', 'Eretmochelys imbricata', 'daimao', '["玳瑁海龟","十三鳞","文甲"]', '爬行纲', '龟鳖目', '海龟科', '中型', '国家一级', 'CR', '杂食性',
 '具有鹰嘴般钩状喙和覆瓦状排列的美丽背甲，是珊瑚礁生态系统的重要成员，因背甲曾被大量用于工艺品而濒临灭绝。',
 '背甲长 60–100 cm', '体重约 40–70 kg', '背甲盾片呈覆瓦状排列', '约 30–50 年',
 '["头部窄小，吻端尖锐呈钩状似鹰嘴，是区别于其他海龟的显著特征。","背甲盾片厚实、呈覆瓦状叠压，表面有黄褐、黑褐与琥珀色交织的放射状花纹，边缘呈锯齿状。","四肢呈桨状，前肢较长利于游泳，尾短。"]',
 '分布于热带和亚热带的珊瑚礁海域与海草床，中国南海、台湾、福建、广东、广西、海南及香港海域均有记录，洄游距离可达数千公里。',
 '主要取食海绵，也吃海藻、海葵、贝类、虾蟹和水母，是维持珊瑚礁健康和海绵—珊瑚平衡的关键物种。',
 '终生在海中生活，仅雌龟产卵时上沙滩；每 2–3 年产卵一次，每窝产卵 100–160 枚，在沙滩挖坑产卵后用后肢掩埋，靠自然温度孵化。',
 '["背甲制品贸易与非法捕捞。","产卵沙滩开发与人类活动干扰。","海洋塑料垃圾、幽灵渔网与兼捕。","气候变暖导致孵化温度升高、雌性比例失衡。"]',
 '["列为国家一级保护野生动物，禁止捕猎、交易和携带制品出入境。","建立广东惠东海龟湾等保护区，保护产卵沙滩。","开展海龟救助、卫星追踪与社区护龟行动。"]',
 '["玳瑁是海龟中唯一主要以海绵为食的种类，能帮助清理珊瑚礁上的海绵。","它们的背甲色彩斑斓，曾被加工成“玳瑁工艺品”，现相关贸易已被严格禁止。","性成熟晚、繁殖周期长，种群恢复十分缓慢。"]',
 '["中国生物志库 ·《中国动物志》相关卷册（species.sciencereading.cn）","《国家重点保护野生动物名录》（2021 年）","IUCN Red List: Eretmochelys imbricata（CR）"]',
 '[{"stage":"交配","time":"3–6 月","desc":"成龟在珊瑚礁附近的浅海交配，雌龟可储存精子多次产卵。"},{"stage":"上岸产卵","time":"5–9 月","desc":"夜间雌龟爬上沙滩，挖坑产卵 100–160 枚并用沙掩埋。"},{"stage":"孵化","time":"约 50–70 天","desc":"沙温决定幼龟性别，幼龟多在夜间破壳集体爬向大海。"},{"stage":"成长洄游","time":"数年至数十年","desc":"幼龟随洋流漂流摄食，性成熟后回到出生海域繁殖。"}]',
 'hawksbill.jpg');
SET @sid = LAST_INSERT_ID();
INSERT INTO t_species_province (species_id, province_code) VALUES (@sid,'35'),(@sid,'44'),(@sid,'45'),(@sid,'46'),(@sid,'71'),(@sid,'81');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (@sid,'color','斑斓'),(@sid,'env','近岸海域'),(@sid,'feature','鳞甲');
INSERT INTO t_similar_species (species_id, similar_species_id) SELECT @sid, id FROM t_species WHERE code='dolphin';

-- 10. 海南疣螈
INSERT INTO t_species (code, zh, en, latin, pinyin, aliases, class_name, order_name, family, size, protection, iucn, diet_type, intro, body_len, body_weight, body_extra, body_life, appearance, habitat, diet, activity, threats, measures, facts, refs, timeline, image) VALUES
('hainannewt', '海南疣螈', 'Hainan Knobby Newt', 'Tylototriton hainanensis', 'hainanyouyuan', '["海南蝾螈"]', '两栖纲', '有尾目', '蝾螈科', '小型', '国家二级', 'EN', '肉食性',
 '仅分布于海南岛中部山区的中国特有蝾螈，通体暗褐、皮肤粗糙布满疣粒，趾腹与尾下缘点缀橙红色，是海南热带雨林的珍稀物种。',
 '全长约 12–15 cm', '体重约 15–30 g', '体侧每侧有 14–16 枚圆形瘰粒', '约 8–12 年',
 '["头部扁平宽大，吻端圆钝，眼后有一对明显的腺体隆起。","通体棕褐色或黑褐色，皮肤粗糙，背部与体侧排列规则的圆形疣粒，形似盔甲铆钉。","趾腹、肛缘及尾部下缘呈橙黄色或橘红色，形成警戒色。"]',
 '海南特有种，仅分布于海南岛琼中、陵水、白沙等地海拔 700–1000 米的热带山地雨林，栖息在林下阴湿的石缝、腐叶层与树根附近，繁殖时进入林间静水塘。',
 '以蚯蚓、蛞蝓、蜗牛、昆虫幼虫等小型无脊椎动物为食，靠嗅觉与视觉在落叶层中觅食。',
 '陆栖为主，雨后和夜间活动频繁；每年 4–6 月进入水塘繁殖，雌螈在塘边潮湿落叶下产卵，幼体在水中生活后变态上陆。',
 '["热带雨林砍伐与生境破碎化。","林区旅游开发和水源污染。","非法捕捉作为观赏动物。"]',
 '["在海南热带雨林国家公园范围内开展栖息地保护与监测。","列入国家二级保护野生动物，禁止随意捕捉和交易。","开展人工繁育与科普宣传。"]',
 '["海南疣螈是海南岛特有的唯一有尾两栖动物。","受到惊扰时，它们会弓起身体、竖起尾部，展示橙红色的警戒色。","繁殖期雄螈会围着雌螈游动起舞，完成求偶。"]',
 '["中国生物志库 ·《中国动物志》相关卷册（species.sciencereading.cn）","中国两栖类信息平台 AmphibiaChina: Tylototriton hainanensis","《国家重点保护野生动物名录》（2021 年）","IUCN Red List: Tylototriton hainanensis（EN）"]',
 '[{"stage":"求偶","time":"4–5 月","desc":"繁殖期进入林间静水塘，雄螈围绕雌螈游动完成求偶。"},{"stage":"产卵","time":"5–6 月","desc":"雌螈在水塘边坡地的潮湿落叶层下产卵。"},{"stage":"幼体水生","time":"孵化后数月","desc":"幼体在水中生活，以小型水生无脊椎动物为食，逐渐长出四肢。"},{"stage":"变态上陆","time":"变态完成后","desc":"幼体鳃退化、变态为陆栖成体，回到林下阴湿处生活。"}]',
 'hainannewt.jpg');
SET @sid = LAST_INSERT_ID();
INSERT INTO t_species_province (species_id, province_code) VALUES (@sid,'46');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (@sid,'color','深褐'),(@sid,'env','森林'),(@sid,'env','溪流河流'),(@sid,'env','热带雨林'),(@sid,'feature','扁头黏滑');
INSERT INTO t_similar_species (species_id, similar_species_id) SELECT @sid, id FROM t_species WHERE code='salamander';
INSERT INTO t_similar_species (species_id, similar_species_id) SELECT @sid, id FROM t_species WHERE code='gibbon';

-- 11. 长江鲟
INSERT INTO t_species (code, zh, en, latin, pinyin, aliases, class_name, order_name, family, size, protection, iucn, diet_type, intro, body_len, body_weight, body_extra, body_life, appearance, habitat, diet, activity, threats, measures, facts, refs, timeline, image) VALUES
('dabrysturgeon', '长江鲟', 'Yangtze Sturgeon', 'Acipenser dabryanus', 'changjiangxun', '["达氏鲟","沙腊子","小腊子","水中国宝"]', '硬骨鱼纲', '鲟形目', '鲟科', '大型', '国家一级', 'EW', '肉食性',
 '长江上游特有的淡水定居型鲟鱼，距今已有上亿年历史，因过度捕捞与水利工程影响，2022 年被 IUCN 评估为“野外灭绝”，仅存人工保种群体。',
 '体长 0.8–1.5 m', '体重可达 40 kg', '体表 5 行骨板，吻部较长', '约 20–30 年',
 '["体呈长梭形，吻部较长且前端圆钝，口下位，具触须 4 条。","体表裸露无鳞，覆有 5 行骨板，背部青灰色或灰褐色，腹部灰白。","尾鳍歪型，上叶较长，具鞭状末端，是鲟形目鱼类的古老特征。"]',
 '历史上分布于长江上游干流及金沙江下游、岷江、沱江等支流，喜栖于底质为砂砾、水流较缓的江段和深潭，属淡水定居型鱼类，不进行长距离洄游。',
 '以底栖动物、水生昆虫幼虫、寡毛类和小鱼为食，靠触须在江底探测食物。',
 '多在夜间和晨昏沿江底觅食，性成熟较晚（雄鱼约 4–5 龄、雌鱼约 6–8 龄），每年春季在砂砾底质江段产卵。',
 '["过度捕捞与航运、采砂干扰。","水利工程阻隔产卵场与栖息地。","水域污染与饵料资源减少。"]',
 '["列入国家一级保护野生动物，全面禁止捕猎与商业性捕捞。","建立人工保种与繁育群体，开展长江上游栖息地保护与增殖放流。","实施长江十年禁渔，改善长江水生生态。"]',
 '["长江鲟是长江上游珍稀特有鱼类的典型代表，有“水中大熊猫”之称。","2022 年 IUCN 将其评估为野外灭绝（EW），意味着野外已无可自我维持的种群。","人工保种群体成为该物种延续的重要希望。"]',
 '["中国生物志库 ·《中国动物志·硬骨鱼纲》相关卷册（species.sciencereading.cn）","《国家重点保护野生动物名录》（2021 年）","IUCN Red List: Acipenser dabryanus（EW）"]',
 '[{"stage":"产卵","time":"春季（3–5 月）","desc":"性成熟个体在砂砾底质的江段产卵，卵粘附于砾石上孵化。"},{"stage":"仔幼鱼成长","time":"孵化后数月至数龄","desc":"幼鱼在浅水砾石滩附近摄食底栖动物，随体长增长逐渐移向深潭。"},{"stage":"性成熟","time":"雄鱼 4–5 龄、雌鱼 6–8 龄","desc":"性成熟晚是该物种种群补充缓慢的重要原因。"},{"stage":"野外功能性消失","time":"21 世纪以来","desc":"受过度捕捞与水利工程等影响，野外已无可自我维持的种群，2022 年被评估为野外灭绝（EW）。"}]',
 'dabrysturgeon.jpg');
SET @sid = LAST_INSERT_ID();
INSERT INTO t_species_province (species_id, province_code) VALUES (@sid,'51'),(@sid,'50'),(@sid,'52'),(@sid,'53');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (@sid,'color','灰白'),(@sid,'env','溪流河流'),(@sid,'feature','背部骨板'),(@sid,'feature','背鳍长尾');
INSERT INTO t_similar_species (species_id, similar_species_id) SELECT @sid, id FROM t_species WHERE code='sturgeon';
INSERT INTO t_similar_species (species_id, similar_species_id) SELECT @sid, id FROM t_species WHERE code='salamander';

-- 12. 阳彩臂金龟
INSERT INTO t_species (code, zh, en, latin, pinyin, aliases, class_name, order_name, family, size, protection, iucn, diet_type, intro, body_len, body_weight, body_extra, body_life, appearance, habitat, diet, activity, threats, measures, facts, refs, timeline, image) VALUES
('cheirotonus', '阳彩臂金龟', 'Jansoni Long-armed Scarab', 'Cheirotonus jansoni', 'yangcaibijingu', '["长臂金龟","詹彩臂金龟","阳彩长臂金龟"]', '昆虫纲', '鞘翅目', '臂金龟科', '中型', '国家二级', 'EN', '植食性',
 '中国特有的珍稀大型甲虫，雄虫前足极长，前胸背板闪着铜绿色金属光泽，被称作“昆虫界大熊猫”。',
 '体长可达 7 cm 以上（雄虫含前足显得更大）', '体重约 10–15 g', '雄虫前足腿节明显延长', '完整生活史约 2–3 年，成虫寿命约 1–2 个月',
 '["体呈椭圆形，前胸背板具强烈的铜绿色金属光泽，鞘翅大部分为暗铜绿至黑褐色。","雄虫前足明显延长，腿节与胫节细长弯曲，是识别和区别于雌虫的关键特征。","头部较小，前缘略凹，触角鳃片状，腹部与足部黑褐色。"]',
 '分布于中国南部福建、广东、广西、江西、海南、湖南、贵州、台湾等地及越南北部的亚热带常绿阔叶林，栖息于有朽木与老熟林的林区，陕西、贵州等地近年有新的发现记录。',
 '幼虫以朽木、腐殖质为食，在倒木与树洞中缓慢生长约 2 年；成虫多在夏初羽化，取食树液和腐烂果实，寿命较短。',
 '幼虫生活于朽木中，历经卵、幼虫、蛹、成虫完全变态；雌虫夏季在朽木中产卵，幼虫第二年夏天老熟化蛹，第三年春季羽化为成虫，雄虫通常较雌虫羽化早。',
 '["原始阔叶林减少与朽木清理导致栖息地退化。","体型醒目被非法捕捉作观赏收藏。","对环境变化高度敏感，局部种群稀少。"]',
 '["列入国家二级保护野生动物，禁止非法捕捉和交易。","在武夷山、南岭、贵州佛顶山等保护区开展昆虫多样性调查与监测。","保护老熟林与倒木、朽木等微生境。"]',
 '["阳彩臂金龟曾被长期认为灭绝，2004 年在江西重新发现其踪迹。","雄虫前足长可达数厘米，既用于求偶争斗，也便于在树干上攀爬。","对生境要求严格，被视为森林生态环境优良的指示物种。"]',
 '["中国生物志库 ·《中国动物志·昆虫纲》相关卷册（species.sciencereading.cn）","国家林业和草原局：佛顶山国家级自然保护区发现阳彩臂金龟（2025）","《国家重点保护野生动物名录》（2021 年）","IUCN Red List: Cheirotonus jansoni（EN）"]',
 '[{"stage":"产卵","time":"夏季","desc":"雌虫将卵产在倒木、朽木或树洞的腐殖质中。"},{"stage":"幼虫期","time":"约 2 年","desc":"幼虫以朽木为食，在朽木中缓慢生长，历经多次蜕皮。"},{"stage":"化蛹","time":"第二年夏季","desc":"老熟幼虫在朽木内筑蛹室化蛹，度过第二个冬天。"},{"stage":"羽化","time":"第三年春季至夏初","desc":"成虫羽化后在夏初交尾，雄虫通常较雌虫羽化早。"}]',
 'cheirotonus.jpg');
SET @sid = LAST_INSERT_ID();
INSERT INTO t_species_province (species_id, province_code) VALUES (@sid,'35'),(@sid,'44'),(@sid,'45'),(@sid,'36'),(@sid,'43'),(@sid,'46'),(@sid,'52'),(@sid,'71'),(@sid,'61');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (@sid,'color','翠绿'),(@sid,'env','森林'),(@sid,'feature','翠绿金斑'),(@sid,'feature','金属光泽');
INSERT INTO t_similar_species (species_id, similar_species_id) SELECT @sid, id FROM t_species WHERE code='teinopalpus';

-- 新增物种与既有物种之间的生态关系
INSERT INTO t_relation (species_a_id, species_b_id, rel_type, note) SELECT a.id, b.id, 'taxon', '滇金丝猴与川金丝猴同属仰鼻猴属，是我国特有的两种珍稀金丝猴，分别适应高山针叶林与山地阔叶林环境。' FROM t_species a, t_species b WHERE a.code='dianmonkey' AND b.code='goldenmonkey';
INSERT INTO t_relation (species_a_id, species_b_id, rel_type, note) SELECT a.id, b.id, 'region', '秦岭是羚牛与大熊猫的共同家园：羚牛活动于中高山针叶林与草甸，大熊猫栖息于中低山竹林，二者同域分布。' FROM t_species a, t_species b WHERE a.code='takin' AND b.code='panda';
INSERT INTO t_relation (species_a_id, species_b_id, rel_type, note) SELECT a.id, b.id, 'region', '亚洲黑熊与大熊猫在秦岭、岷山等山地森林同域分布，都以植物性食物为主，但黑熊食性更偏杂食。' FROM t_species a, t_species b WHERE a.code='blackbear' AND b.code='panda';
INSERT INTO t_relation (species_a_id, species_b_id, rel_type, note) SELECT a.id, b.id, 'predation', '东北虎偶尔捕食亚洲黑熊，但黑熊并非其主要猎物，野猪、马鹿等有蹄类才是主食。' FROM t_species a, t_species b WHERE a.code='tiger' AND b.code='blackbear';
INSERT INTO t_relation (species_a_id, species_b_id, rel_type, note) SELECT a.id, b.id, 'region', '长江江豚与中华鲟同为长江旗舰物种，分别代表长江中的哺乳类与鱼类，都是长江大保护的重点对象。' FROM t_species a, t_species b WHERE a.code='jiangtun' AND b.code='sturgeon';
INSERT INTO t_relation (species_a_id, species_b_id, rel_type, note) SELECT a.id, b.id, 'habitat', '黑脸琵鹭与朱鹮都是对湿地环境高度依赖的濒危鸟类，保护滩涂、水田与浅水湿地对二者都至关重要。' FROM t_species a, t_species b WHERE a.code='spoonbill' AND b.code='ibis';
INSERT INTO t_relation (species_a_id, species_b_id, rel_type, note) SELECT a.id, b.id, 'region', '中华秋沙鸭与黑颈鹤都在青藏高原与长江流域之间迁徙，分别依赖清澈河流与高原湿地两类生境。' FROM t_species a, t_species b WHERE a.code='merganser' AND b.code='blacknecked';
INSERT INTO t_relation (species_a_id, species_b_id, rel_type, note) SELECT a.id, b.id, 'taxon', '黄腹角雉与褐马鸡同属雉科，都是中国特有的珍稀雉类，雄鸟繁殖期都有独特的求偶炫耀行为。' FROM t_species a, t_species b WHERE a.code='tragopan' AND b.code='browneared';
INSERT INTO t_relation (species_a_id, species_b_id, rel_type, note) SELECT a.id, b.id, 'habitat', '莽山原矛头蝮与大鲵都依赖阴湿、清洁的山地溪沟与森林生境，是森林溪流生态系统健康的指示物种。' FROM t_species a, t_species b WHERE a.code='mangshanviper' AND b.code='salamander';
INSERT INTO t_relation (species_a_id, species_b_id, rel_type, note) SELECT a.id, b.id, 'region', '玳瑁与中华白海豚都是中国近海的珍稀海洋动物，受海洋污染、渔业兼捕与航运活动等共同威胁。' FROM t_species a, t_species b WHERE a.code='hawksbill' AND b.code='dolphin';
INSERT INTO t_relation (species_a_id, species_b_id, rel_type, note) SELECT a.id, b.id, 'region', '海南疣螈与海南长臂猿同为海南岛特有珍稀动物，都依赖海南热带雨林国家公园范围内的原始雨林生境。' FROM t_species a, t_species b WHERE a.code='hainannewt' AND b.code='gibbon';
INSERT INTO t_relation (species_a_id, species_b_id, rel_type, note) SELECT a.id, b.id, 'taxon', '长江鲟与中华鲟同属鲟科，都是长江水系珍稀鲟类：长江鲟为淡水定居型，中华鲟为江海洄游型。' FROM t_species a, t_species b WHERE a.code='dabrysturgeon' AND b.code='sturgeon';
INSERT INTO t_relation (species_a_id, species_b_id, rel_type, note) SELECT a.id, b.id, 'habitat', '阳彩臂金龟与金斑喙凤蝶都是国家保护的珍稀昆虫，栖息于我国南方的常绿阔叶林，是森林健康的指示物种。' FROM t_species a, t_species b WHERE a.code='cheirotonus' AND b.code='teinopalpus';

-- 新增第 2 批 12 种中国珍稀野生动物（资料参考：中国生物志库 species.sciencereading.cn、《国家重点保护野生动物名录》2021 年版、IUCN 红色名录）
SET NAMES utf8mb4;

-- 1. 白鹤
INSERT INTO t_species (code, zh, en, latin, pinyin, aliases, class_name, order_name, family, size, protection, iucn, diet_type, intro, body_len, body_weight, body_extra, body_life, appearance, habitat, diet, activity, threats, measures, facts, refs, timeline, image) VALUES
('whitecrane', '白鹤', 'Siberian Crane', 'Leucogeranus leucogeranus', 'baihe', '["西伯利亚鹤","黑袖鹤","雪白鹤"]', '鸟纲', '鹤形目', '鹤科', '大型', '国家一级', 'CR', '杂食性',
 '全球极危的大型涉禽，通体雪白、脸裸皮鲜红，翼端黑羽收拢时如黑袖，被称作“黑袖鹤”；每年在江西鄱阳湖集中越冬，是湿地保护的旗舰物种。',
 '体长 130–140 cm', '体重 4.9–8.6 kg', '翼展约 210–230 cm', '野外约 20–25 年',
 '["通体羽毛洁白，仅翼端飞羽为黑色，栖息时黑羽叠于尾后，形似黑色短袖。","头部与脸部裸露皮肤呈鲜红色，嘴赭红而长直，眼周与头顶红色尤为醒目。","腿细长呈浅粉肉色，热带趾间无蹼，适合在浅水沼泽中涉行。"]',
 '繁殖于俄罗斯西伯利亚东北部的苔原与低地沼泽；秋季沿西伯利亚—中国迁飞通道南迁，在我国东北、华北短暂停歇，主要在江西鄱阳湖及其周边湖泊越冬，湖南洞庭湖、江苏、安徽等地也有越冬记录。',
 '在浅水泥滩与草洲上啄食苦草、眼子菜等沉水植物的块茎和嫩根，也吃小鱼、虾、螺、昆虫及农田稻谷、玉米等谷物。',
 '非繁殖期结群生活，越冬群常成百上千只集中栖息于湖汊草洲；清晨飞往觅食地，傍晚返回夜宿地。3–4 月北迁，在繁殖地沼泽中筑巢，每窝产卵 1–2 枚。',
 '["繁殖地与迁飞通道上的湿地退化、干涸。","越冬湖泊水位异常与草洲沉水植被减少。","非法投毒、误捕以及农田农药使用。"]',
 '["建立鄱阳湖等越冬地自然保护区，实施候鸟保护与湖岸巡查。","开展白鹤迁徙卫星追踪与同步调查，深化中俄等国联合保护。","在越冬区推行生态补偿与低毒农药，保障农田觅食安全。"]',
 '["白鹤是全球最为稀少的鹤类之一，IUCN 红色名录列为极危（CR）。","全球绝大多数白鹤在江西鄱阳湖越冬，使鄱阳湖成为“白鹤王国”。","它们的鸣声清亮如笛，与其它鹤类低沉的鸣叫明显不同。"]',
 '["中国生物志库 ·《中国动物志·鸟纲》相关卷册（species.sciencereading.cn）","江西鄱阳湖国家级自然保护区监测资料","《国家重点保护野生动物名录》（2021 年）","IUCN Red List: Leucogeranus leucogeranus（CR）"]',
 '[{"stage":"北迁","time":"3–4 月","desc":"越冬群体离开鄱阳湖等越冬地，沿迁飞通道北上，途经东北、华北湿地停歇补充能量。"},{"stage":"繁殖","time":"5–6 月","desc":"抵达西伯利亚低地苔原沼泽后营巢，每窝产卵 1–2 枚，雌雄共同孵卵。"},{"stage":"育雏","time":"6–8 月","desc":"雏鸟孵出后随亲鸟在沼泽中觅食，亲鸟喂给水生昆虫、小鱼和植物根茎。"},{"stage":"南迁越冬","time":"9–11 月","desc":"幼鸟随亲鸟南迁，经东北、华北湿地停歇后抵达长江中下游湖泊越冬。"}]',
 'whitecrane.jpg');
SET @sid = LAST_INSERT_ID();
INSERT INTO t_species_province (species_id, province_code) VALUES (@sid,'23'),(@sid,'22'),(@sid,'21'),(@sid,'13'),(@sid,'37'),(@sid,'32'),(@sid,'31'),(@sid,'34'),(@sid,'36'),(@sid,'42'),(@sid,'43');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (@sid,'color','黑白'),(@sid,'env','湿地沼泽'),(@sid,'env','农田稻田'),(@sid,'feature','高挑长腿');
INSERT INTO t_similar_species (species_id, similar_species_id) SELECT @sid, id FROM t_species WHERE code='redcrown';
INSERT INTO t_similar_species (species_id, similar_species_id) SELECT @sid, id FROM t_species WHERE code='blacknecked';

-- 2. 东方白鹳
INSERT INTO t_species (code, zh, en, latin, pinyin, aliases, class_name, order_name, family, size, protection, iucn, diet_type, intro, body_len, body_weight, body_extra, body_life, appearance, habitat, diet, activity, threats, measures, facts, refs, timeline, image) VALUES
('orientstork', '东方白鹳', 'Oriental Stork', 'Ciconia boyciana', 'dongfangbaiguan', '["老鹳","白鹳","东方鹳"]', '鸟纲', '鹳形目', '鹳科', '大型', '国家一级', 'EN', '肉食性',
 '被称为“鸟中国宝”的濒危大型涉禽，体羽洁白、飞羽漆黑，配上一双红色长腿与长而粗壮的黑色长嘴，是东北繁殖、长江中下游越冬的湿地旗舰物种。',
 '体长 100–115 cm', '体重约 3–5 kg', '翼展约 190–220 cm', '野外约 20–25 年',
 '["体羽以纯白色为主，飞羽与部分覆羽呈黑色，飞行时黑白分明。","嘴长而粗壮、先端略向下弯呈黑色，眼周裸露皮肤呈鲜红色。","腿修长呈鲜红色，趾间具蹼，常在浅水中缓慢涉行。"]',
 '繁殖于中国黑龙江、吉林以及俄罗斯远东地区的河谷湿地与沼泽，在东北、华北湿地停歇补充能量，冬季主要在长江中下游的江西、湖南、湖北、安徽、江苏等地湖泊、浅滩与农田越冬。',
 '以鱼、蛙、小型爬行动物、水生昆虫和啮齿类为食，常在浅水中静立等待，用长嘴快速夹捕猎物。',
 '繁殖期成对活动，在湿地大树或人工巢台上营巢，每窝产卵 3–5 枚；秋冬季结成数只至数十只群体在南迁路线上停歇，越冬期常在农田与浅水滩涂觅食。',
 '["湿地围垦与浅水滩涂减少导致觅食地压缩。","越冬区投毒、误捕与农田农药污染。","高压线碰撞与大风等致死风险。"]',
 '["建立黑龙江、吉林等繁殖地保护区及长江中下游越冬地保护区。","在黄河三角洲、南大港等地开展湿地修复与人工巢台建设。","加强迁飞通道同步调查、卫星追踪和反盗猎巡查。"]',
 '["东方白鹳是国家一级重点保护野生动物，IUCN 红色名录列为濒危（EN）。","它们常在栈道、电线杆等人工高处筑巢，繁殖地有建人工巢台帮助其恢复种群。","南大港湿地等关键停歇地曾单日记录到数只至数十只东方白鹳集群。"]',
 '["中国生物志库 ·《中国动物志·鸟纲》相关卷册（species.sciencereading.cn）","人民图片：黄河三角洲、南大港湿地东方白鹳栖息记录","《国家重点保护野生动物名录》（2021 年）","IUCN Red List: Ciconia boyciana（EN）"]',
 '[{"stage":"北迁","time":"3–4 月","desc":"越冬群体沿迁飞通道北上，在黄河三角洲等湿地停歇，随后返回东北繁殖地。"},{"stage":"营巢产卵","time":"4–6 月","desc":"在湿地乔木或人工巢台上筑巢，每窝产卵 3–5 枚，雌雄轮流孵卵。"},{"stage":"育雏","time":"5–7 月","desc":"亲鸟往返浅水区捕鱼喂雏，幼鸟 2 个月左右离巢学飞。"},{"stage":"南迁越冬","time":"9–11 月","desc":"结群南迁至长江中下游的湖泊、浅滩与农田越冬。"}]',
 'orientstork.jpg');
SET @sid = LAST_INSERT_ID();
INSERT INTO t_species_province (species_id, province_code) VALUES (@sid,'23'),(@sid,'22'),(@sid,'21'),(@sid,'13'),(@sid,'12'),(@sid,'15'),(@sid,'37'),(@sid,'32'),(@sid,'31'),(@sid,'34'),(@sid,'42'),(@sid,'43'),(@sid,'36'),(@sid,'44');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (@sid,'color','黑白'),(@sid,'env','湿地沼泽'),(@sid,'env','农田稻田'),(@sid,'feature','高挑长腿');
INSERT INTO t_similar_species (species_id, similar_species_id) SELECT @sid, id FROM t_species WHERE code='whitecrane';
INSERT INTO t_similar_species (species_id, similar_species_id) SELECT @sid, id FROM t_species WHERE code='spoonbill';

-- 3. 遗鸥
INSERT INTO t_species (code, zh, en, latin, pinyin, aliases, class_name, order_name, family, size, protection, iucn, diet_type, intro, body_len, body_weight, body_extra, body_life, appearance, habitat, diet, activity, threats, measures, facts, refs, timeline, image) VALUES
('relictgull', '遗鸥', 'Relict Gull', 'Ichthyaetus relictus', 'yiyou', '["黑帽鸥","遗落鸥"]', '鸟纲', '鸻形目', '鸥科', '中型', '国家一级', 'VU', '肉食性',
 '人类最晚认识的鸥类之一，繁殖期头顶纯黑、眼后有一弯新月形白斑，被称为“黑帽绅士”；全球种群高度依赖少数内陆盐湖的湖心岛繁殖。',
 '体长 44–45 cm', '体重约 0.4–0.7 kg', '翼展约 110–120 cm', '野外约 10–15 年',
 '["繁殖羽成鸟头部至颈部黑色，前额偏灰褐，眼后有一弯醒目的白色新月形斑。","背、肩浅灰色，腹白色，翼尖黑色并具白色点斑，合拢时尾略超翼尖。","嘴与腿呈暗红或橙红色，脚具蹼，非繁殖期头部黑色减少、耳羽变暗。"]',
 '繁殖于蒙古北部、哈萨克斯坦及中国北方的盐湖与荒漠湖泊（如陕西红碱淖、河北康保、内蒙古额济纳旗一带），在我国东部沿海的渤海湾、黄海及山东、辽宁等地也有迁徙或越冬记录。',
 '在湖面与浅滩捕食水生昆虫、摇蚊幼虫、小鱼、虾及水生无脊椎动物，繁殖季在湖心岛附近觅食。',
 '繁殖期集群在湖心岛上营巢，每窝产卵 2–3 枚；秋季离开繁殖湖后沿东亚海岸线迁徙，冬季在沿海滩涂、河口及近岸海面活动。',
 '["内陆盐湖水位下降与湖心岛萎缩。","湖岸开发、意外捕鱼与人为捡卵干扰。","近海湿地污染与迁徙停歇地减少。"]',
 '["在陕西红碱淖等地实施湖心岛分割修复、生态补水与繁殖区保护。","建立河北康保等遗鸥繁殖地保护区并开展繁殖种群监测。","联合蒙古等国开展跨国同步调查与迁飞通道保护。"]',
 '["遗鸥直到 20 世纪 70 年代才被确认为独立物种，拉丁名 relictus 意为“遗落的”。","2010 年前后陕西红碱淖的遗鸥繁殖种群曾达 7700 巢，其后依靠湖心岛修复逐步恢复。","繁殖期成鸟常成百上千只密集营巢于湖心岛，是荒漠湖泊生态健康的指示物种。"]',
 '["中国生物志库 ·《中国动物志·鸟纲》相关卷册（species.sciencereading.cn）","凤凰网：陕西红碱淖遗鸥保护入选全国生物多样性优秀案例（2022）","《国家重点保护野生动物名录》（2021 年）","IUCN Red List: Ichthyaetus relictus（VU）"]',
 '[{"stage":"迁抵繁殖地","time":"4–5 月","desc":"成鸟陆续返回北方的盐湖繁殖地，选择水位适宜、少干扰的湖心岛集群。"},{"stage":"营巢产卵","time":"5–6 月","desc":"在湖心岛草丛或砾石滩上营巢，每窝产卵 2–3 枚，雌雄共同孵卵。"},{"stage":"育雏","time":"6–7 月","desc":"亲鸟在湖面与浅滩捕食水生昆虫和小鱼，喂育雏鸟。"},{"stage":"南迁越冬","time":"9–11 月","desc":"繁殖群离开盐湖，沿河湖与海岸线南迁至东部沿海越冬。"}]',
 'relictgull.jpg');
SET @sid = LAST_INSERT_ID();
INSERT INTO t_species_province (species_id, province_code) VALUES (@sid,'61'),(@sid,'13'),(@sid,'15'),(@sid,'14'),(@sid,'21'),(@sid,'37'),(@sid,'62');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (@sid,'color','黑白'),(@sid,'env','湿地沼泽'),(@sid,'env','近岸海域'),(@sid,'feature','黑白配色');
INSERT INTO t_similar_species (species_id, similar_species_id) SELECT @sid, id FROM t_species WHERE code='blacknecked';
INSERT INTO t_similar_species (species_id, similar_species_id) SELECT @sid, id FROM t_species WHERE code='merganser';

-- 4. 云豹
INSERT INTO t_species (code, zh, en, latin, pinyin, aliases, class_name, order_name, family, size, protection, iucn, diet_type, intro, body_len, body_weight, body_extra, body_life, appearance, habitat, diet, activity, threats, measures, facts, refs, timeline, image) VALUES
('cloudedleopard', '云豹', 'Clouded Leopard', 'Neofelis nebulosa', 'yunbao', '["云虎","龟纹豹","乌云豹"]', '哺乳纲', '食肉目', '猫科', '中型', '国家一级', 'VU', '肉食性',
 '树栖能力极强的中型猫科动物，体侧大块云状暗斑如墨云翻卷，尾长几乎与体长相当，是热带与亚热带森林中的隐秘猎手。',
 '体长 70–110 cm', '体重约 11–23 kg', '尾长 60–90 cm，几乎与体长相当', '野外约 11–15 年',
 '["体色棕黄至灰黄，体侧分布大块不规则的深色云状斑块，边缘暗、中央稍浅，形似云朵。","头部略圆，眼周有黑纹，脸颊两侧有数道纵纹；四肢短粗，爪大且伸缩自如。","尾极长且蓬松，攀爬时用于保持平衡，尾上具深色环纹。"]',
 '分布于中国云南、西藏东南部、广西、广东、海南、贵州、湖南、江西、四川等地的热带雨林、季雨林和山地常绿阔叶林，也见于南亚、东南亚的森林中；多在海拔 1500 米以下的中低山活动。',
 '以小型兽类为主，捕食猕猴、叶猴、野猪幼崽、鹿类幼崽、鼠类、鸟类和爬行动物，也善于从树上伏击地面的猎物。',
 '多单独或成对活动，晨昏和夜间较为活跃，白天多在树上隐匿休憩；善攀爬和跳跃，能头朝下沿树干下行。每年 3–8 月繁殖，孕期约 85–95 天，每胎 1–5 仔。',
 '["热带雨林与常绿阔叶林砍伐导致栖息地破碎化。","非法猎捕与皮张、活体贸易。","猎物减少与道路造成的人兽冲突。"]',
 '["列入国家一级保护野生动物，严禁猎捕与非法交易。","在云南西双版纳、铜壁关以及海南热带雨林国家公园等保护区开展监测。","开展红外相机调查与栖息地廊道建设，提升种群连通性。"]',
 '["云豹是树栖能力最强的猫科动物之一，能在树枝间倒挂移动。","它的犬齿相对于头骨比例极大，在现生猫科动物中十分突出。","野外云豹行踪隐秘，红外相机是发现和监测它们的主要手段。"]',
 '["中国生物志库 ·《中国兽类分类与分布》（species.sciencereading.cn）","《中国哺乳动物多样性及地理分布》","《国家重点保护野生动物名录》（2021 年）","IUCN Red List: Neofelis nebulosa（VU）"]',
 '[{"stage":"发情交配","time":"3–8 月","desc":"成年个体在山林中寻觅配偶，雌雄多短暂相伴交配。"},{"stage":"妊娠","time":"约 85–95 天","desc":"雌豹在树洞或岩穴中待产，孕期约 3 个月。"},{"stage":"产仔","time":"全年均可","desc":"每胎产 1–5 仔，幼崽出生后由母豹独自抚育。"},{"stage":"幼崽成长","time":"出生后 6–10 个月","desc":"幼崽约 2 个月开始吃肉，随母豹学习攀爬与伏击猎物，约 1 岁半独立。"}]',
 'cloudedleopard.jpg');
SET @sid = LAST_INSERT_ID();
INSERT INTO t_species_province (species_id, province_code) VALUES (@sid,'53'),(@sid,'54'),(@sid,'45'),(@sid,'44'),(@sid,'46'),(@sid,'52'),(@sid,'43'),(@sid,'36'),(@sid,'35'),(@sid,'51');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (@sid,'color','斑斓'),(@sid,'env','森林'),(@sid,'env','热带雨林'),(@sid,'feature','豹纹斑块'),(@sid,'feature','蓬松长尾');
INSERT INTO t_similar_species (species_id, similar_species_id) SELECT @sid, id FROM t_species WHERE code='leopard';
INSERT INTO t_similar_species (species_id, similar_species_id) SELECT @sid, id FROM t_species WHERE code='tiger';

-- 5. 豹
INSERT INTO t_species (code, zh, en, latin, pinyin, aliases, class_name, order_name, family, size, protection, iucn, diet_type, intro, body_len, body_weight, body_extra, body_life, appearance, habitat, diet, activity, threats, measures, facts, refs, timeline, image) VALUES
('leopard', '豹', 'Leopard', 'Panthera pardus', 'bao', '["金钱豹","花豹","华北豹","东北豹"]', '哺乳纲', '食肉目', '猫科', '大型', '国家一级', 'VU', '肉食性',
 '中国分布最广的大型猫科动物之一，因身上铜钱状黑斑又被称作“金钱豹”；我国有华北豹、东北豹等亚种，其中华北豹是我国特有亚种。',
 '体长 100–190 cm', '体重 30–90 kg（亚种差异大）', '尾长约 70–100 cm', '野外约 12–18 年',
 '["体色金黄至棕黄，通体布满黑色环状斑块，形似一摞摞铜钱，因此得名金钱豹。","头部较圆，耳短圆，胸腹部毛色偏白且斑纹较稀疏。","四肢粗壮有力，尾长而蓬松，善于爬树与长距离奔跑。"]',
 '栖息地类型多样，涵盖东北针阔混交林、华北山地林、南方常绿阔叶林以及西南山地森林与高寒草甸；我国吉林、黑龙江有东北豹分布，山西、河北、陕西、甘肃、河南等地为华北豹主要分布区，云南、西藏等地也有分布。',
 '捕食野猪、狍、鹿类等大中型有蹄类，也吃獾、野兔、雉类和啮齿动物；常将猎物拖到树上存放，以防被其他食肉动物抢夺。',
 '多独居，凌晨与黄昏活动频繁，领地范围大，靠气味和抓痕标记领域；2–4 月发情，孕期约 90–105 天，每胎 1–3 仔。',
 '["林区开发与栖息地破碎化造成种群隔离。","盗猎与非法皮张、骨骼贸易。","部分分布区猎物不足以及人兽冲突。"]',
 '["列入国家一级保护野生动物，严厉打击盗猎与非法贸易。","建立东北虎豹国家公园、山西庞泉沟等保护区，开展华北豹专项调查。","修复栖息地、建设生态廊道，推广社区共存与补偿机制。"]',
 '["华北豹是中国特有的金钱豹亚种，山西是其核心分布区，种群数量位居全国前列。","豹的叫声类似锯木声，是一种连续低沉的呼哧声，并不是威武的吼声。","红外相机拍摄加上个体斑纹识别，是调查华北豹种群数量和家域的重要手段。"]',
 '["中国生物志库 ·《中国兽类分类与分布》（species.sciencereading.cn）","《中国哺乳动物多样性及地理分布》","光明日报／科普时报：华北豹有了专属“身份证”（2026）","《国家重点保护野生动物名录》（2021 年）","IUCN Red List: Panthera pardus（VU）"]',
 '[{"stage":"发情交配","time":"2–4 月","desc":"雌雄豹在领地边缘相互寻找，短暂相伴并交配。"},{"stage":"妊娠产仔","time":"约 90–105 天后","desc":"雌豹在隐蔽的岩洞或灌丛中产仔，每胎 1–3 只。"},{"stage":"幼崽成长","time":"出生后 3–18 个月","desc":"幼崽 3 个月左右开始随母豹外出取食，学习潜行、伏击和爬树储食。"},{"stage":"独立扩散","time":"1.5–2 岁","desc":"亚成年个体离开母豹领地，寻找属于自己的活动领域。"}]',
 'leopard.jpg');
SET @sid = LAST_INSERT_ID();
INSERT INTO t_species_province (species_id, province_code) VALUES (@sid,'22'),(@sid,'23'),(@sid,'14'),(@sid,'13'),(@sid,'61'),(@sid,'62'),(@sid,'41'),(@sid,'51'),(@sid,'53'),(@sid,'54'),(@sid,'42'),(@sid,'43'),(@sid,'52'),(@sid,'45');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (@sid,'color','棕黄'),(@sid,'env','森林'),(@sid,'env','灌丛草地'),(@sid,'feature','豹纹斑块'),(@sid,'feature','蓬松长尾');
INSERT INTO t_similar_species (species_id, similar_species_id) SELECT @sid, id FROM t_species WHERE code='tiger';
INSERT INTO t_similar_species (species_id, similar_species_id) SELECT @sid, id FROM t_species WHERE code='cloudedleopard';

-- 6. 普氏原羚
INSERT INTO t_species (code, zh, en, latin, pinyin, aliases, class_name, order_name, family, size, protection, iucn, diet_type, intro, body_len, body_weight, body_extra, body_life, appearance, habitat, diet, activity, threats, measures, facts, refs, timeline, image) VALUES
('przewalski', '普氏原羚', 'Przewalski''s Gazelle', 'Procapra przewalskii', 'pushiyuanling', '["黄羊","滩黄羊","普氏羚羊"]', '哺乳纲', '偶蹄目', '牛科', '中型', '国家一级', 'EN', '植食性',
 '中国特有珍稀有蹄类，野外种群仅残存于青海湖周边狭小区域，是青海高原草甸与湖滨草原上的“高原精灵”。',
 '体长 100–120 cm', '体重约 20–32 kg', '肩高 60–70 cm；雄羚角长约 25–35 cm', '野外约 8–12 年',
 '["体背棕黄至沙褐色，腹部与臀部白色，臀部白斑较大，奔跑时十分醒目。","雄羚头顶具一对黑色长角，角基部较粗、向外上方弯曲，中段有环棱，是本属的典型特征。","四肢细长善奔跑，耳大而尖，体侧无黑纹。"]',
 '仅分布于青海湖周边海拔 3200–3400 米的高原草原、湖滨沙地、荒漠草原与农田边缘，尤以刚察、海晏、共和等环湖区域较为集中。',
 '以禾本科、莎草科牧草为食，也啃食部分灌木嫩枝和农田作物，清晨与傍晚在小群中边移动边取食。',
 '多成群活动，繁殖期雄羚会占据领域并追随雌羚；发情期在冬季，翌年 5–6 月产仔，每胎 1 仔，偶尔 2 仔。',
 '["栖息地被道路、围栏和农田切割，影响种群迁移。","与家畜争食及家犬、流浪狗捕杀。","过度放牧、旅游干扰和极端天气。"]',
 '["建立青海湖国家级自然保护区，在环湖重点区域开展种群监测与巡护。","拆除或改造阻碍迁移的网围栏，建设生态廊道。","开展社区共管、生态补偿和科普宣传。"]',
 '["普氏原羚是 19 世纪末由俄罗斯探险家普热瓦尔斯基发现并命名的，仅分布于青海湖环湖地区。","20 世纪 80 年代种群一度仅有 300 多只，经持续保护已恢复到 3000 只以上。","环湖公路的围栏和车流会阻碍其迁移，生态廊道与围栏改造对保护至关重要。"]',
 '["中国生物志库 ·《中国兽类分类与分布》（species.sciencereading.cn）","新华社：青海湖普氏原羚种群恢复报道","《国家重点保护野生动物名录》（2021 年）","IUCN Red List: Procapra przewalskii（EN）"]',
 '[{"stage":"发情交配","time":"12 月至翌年 1 月","desc":"雄羚占据小片领域，追逐并守护雌羚群，通过角部展示与顶斗争夺配偶。"},{"stage":"产仔","time":"5–6 月","desc":"雌羚在草丛中产下 1 仔，幼羚出生后不久即可站立行走。"},{"stage":"育幼","time":"出生后数月","desc":"幼羚跟随母羚取食嫩草，在群体中躲避天敌。"},{"stage":"集群越冬","time":"秋冬季节","desc":"种群在环湖草原形成相对较大的群，在背风处觅食并共同警戒。"}]',
 'przewalski.jpg');
SET @sid = LAST_INSERT_ID();
INSERT INTO t_species_province (species_id, province_code) VALUES (@sid,'63');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (@sid,'color','棕黄'),(@sid,'env','高原草原'),(@sid,'env','灌丛草地'),(@sid,'feature','长角'),(@sid,'feature','圆耳');
INSERT INTO t_similar_species (species_id, similar_species_id) SELECT @sid, id FROM t_species WHERE code='tibetanantelope';
INSERT INTO t_similar_species (species_id, similar_species_id) SELECT @sid, id FROM t_species WHERE code='takin';

-- 7. 黑麂
INSERT INTO t_species (code, zh, en, latin, pinyin, aliases, class_name, order_name, family, size, protection, iucn, diet_type, intro, body_len, body_weight, body_extra, body_life, appearance, habitat, diet, activity, threats, measures, facts, refs, timeline, image) VALUES
('blackmuntjac', '黑麂', 'Hairy-fronted Muntjac', 'Muntiacus crinifrons', 'heiji', '["蓬头麂","红头麂","青麂","乌金麂"]', '哺乳纲', '偶蹄目', '鹿科', '中型', '国家一级', 'VU', '植食性',
 '中国特有的珍稀鹿科动物，体毛暗褐近黑，头额部有一簇蓬松的黄褐色冠毛，尾背面黑色、尾腹纯白，是华东山地森林里的隐秘居民。',
 '体长 100–110 cm', '体重约 20–30 kg', '肩高约 60 cm，尾长 20 cm 以上', '野外约 10–12 年',
 '["冬毛上体暗褐至黑褐色，夏毛棕色成分增加，体毛粗硬。","头额部有一簇蓬松上翘的黄褐色冠毛，像“蓬头”一般，故称蓬头麂。","尾较长且背面黑色、腹面纯白，白尾在深色体毛映衬下十分醒目；雄鹿具短角。"]',
 '中国特有种，分布于浙江、安徽、江西、福建等华东山地，栖息于海拔 1000 米以下的中低山常绿阔叶林、针阔混交林和灌丛，偏好植被茂密、贴近水源的山谷。',
 '以嫩树叶、嫩枝、草本植物、竹笋和果实为食，晨昏沿固定小径穿行于密林下层采食。',
 '多单独活动，晨昏与夜间较活跃，性格机警，受惊时发出短促叫声并迅速窜入密林。繁殖期不固定，孕期约 6–7 个月，每胎 1 仔。',
 '["山地森林采伐与公路建设导致栖息地破碎化。","盗猎与下套误伤。","种群被分割为多个孤立小群，遗传多样性下降。"]',
 '["列入国家一级保护野生动物，加强林区巡护与反盗猎。","在浙江清凉峰、安徽牯牛降、福建武夷山等保护区开展红外相机监测。","保护常绿阔叶林与林下灌丛，建设栖息地廊道。"]',
 '["黑麂是中国特有物种，也是麂属中体型较大的种类。","它的头额部蓬松冠毛和黑白分明的长尾，是野外识别的重要特征。","黑麂生性隐秘，多在夜间活动，红外相机是调查其分布的主要手段。"]',
 '["中国生物志库 ·《中国兽类分类与分布》（species.sciencereading.cn）","《中国哺乳动物多样性及地理分布》","《国家重点保护野生动物名录》（2021 年）","IUCN Red List: Muntiacus crinifrons（VU）"]',
 '[{"stage":"发情交配","time":"全年，秋冬季较集中","desc":"雄麂通过短角展示和气味标记吸引雌麂，交配后各自活动。"},{"stage":"妊娠","time":"约 6–7 个月","desc":"雌麂在密林灌丛中隐藏待产，孕期约半年。"},{"stage":"产仔","time":"春夏季较多","desc":"每胎产 1 仔，幼麂出生后身有浅色斑点，靠在灌丛中静卧隐蔽。"},{"stage":"幼麂成长","time":"出生后 6–12 个月","desc":"幼麂随母麂学习采食嫩叶与躲避天敌，逐渐独立生活。"}]',
 'blackmuntjac.jpg');
SET @sid = LAST_INSERT_ID();
INSERT INTO t_species_province (species_id, province_code) VALUES (@sid,'33'),(@sid,'34'),(@sid,'35'),(@sid,'36');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (@sid,'color','深褐'),(@sid,'env','森林'),(@sid,'env','竹林'),(@sid,'env','灌丛草地'),(@sid,'feature','长角'),(@sid,'feature','圆耳');
INSERT INTO t_similar_species (species_id, similar_species_id) SELECT @sid, id FROM t_species WHERE code='milu';
INSERT INTO t_similar_species (species_id, similar_species_id) SELECT @sid, id FROM t_species WHERE code='takin';

-- 8. 白头叶猴
INSERT INTO t_species (code, zh, en, latin, pinyin, aliases, class_name, order_name, family, size, protection, iucn, diet_type, intro, body_len, body_weight, body_extra, body_life, appearance, habitat, diet, activity, threats, measures, facts, refs, timeline, image) VALUES
('whiteheadlangur', '白头叶猴', 'White-headed Langur', 'Trachypithecus poliocephalus', 'baitouyehou', '["石山精灵","白头猴","乌叶猴"]', '哺乳纲', '灵长目', '猴科', '中型', '国家一级', 'CR', '植食性',
 '中国特有珍稀灵长类，头顶至颈肩披着白色长毛，配上一身乌黑长毛，宛如戴着银冠；野外仅分布在广西崇左左江与明江之间的喀斯特石山地区。',
 '体长 50–70 cm', '体重约 8–10 kg', '尾长 80–90 cm，远长于体长', '野外约 20 年',
 '["头顶至颈部、肩部毛色金黄至灰白，形成醒目的白色头冠与披肩状白毛。","体背、四肢和尾部为乌黑色长毛，胸腹部黑色稍淡，手脚细长善攀岩。","幼崽全身呈金黄色，随年龄增长逐渐转为黑白配色，尾极长用于跳跃平衡。"]',
 '仅分布于广西崇左市江州区、扶绥县、龙州县、宁明县一带喀斯特峰丛石山与常绿阔叶林，活动于陡峭石灰岩崖壁、石缝与谷地林间。',
 '以嫩叶、嫩芽、嫩枝、花、果实和种子为食，植物性食物含水量高，可满足大部分水分需要，偶下到谷地水塘饮水。',
 '多结成 5–15 只家族群，由一雄多雌及后代组成，白天在岩壁与树冠间活动，夜间栖息于悬崖石洞或岩缝中。每年 12 月至翌年 6 月产仔，每胎 1 仔，孕期约 6–7 个月。',
 '["喀斯特石山开垦、采石与道路建设破坏栖息地。","人类活动干扰与农林种植割裂猴群活动范围。","种群分布狭窄、数量稀少，遗传多样性低。"]',
 '["建立广西崇左白头叶猴国家级自然保护区，实施严格巡护。","建设生态廊道、饮水点和食源植物园，恢复栖息地 700 多亩。","开展社区共管与科普宣教，减少人为干扰。"]',
 '["白头叶猴是中国特有种，仅分布在广西崇左不足 200 平方公里的喀斯特石山地区。","20 世纪 80 年代种群仅约 300 多只，目前已恢复至 1400 只以上。","它们几乎不从地表饮水，主要靠采食含水丰富的嫩叶和露珠获取水分。"]',
 '["中国生物志库 ·《中国兽类分类与分布》（species.sciencereading.cn）","国际在线：广西崇左白头叶猴种群数量突破 1400 只（2023）","《国家重点保护野生动物名录》（2021 年）","IUCN Red List: Trachypithecus poliocephalus（CR）"]',
 '[{"stage":"发情交配","time":"秋冬季","desc":"家族群内成年雄猴与雌猴交配，雌猴孕期约 6–7 个月。"},{"stage":"产仔","time":"12 月至翌年 6 月","desc":"每胎产 1 仔，新生幼崽全身金黄色，紧抱母猴腹部。"},{"stage":"育幼","time":"出生后 6–12 个月","desc":"幼崽以母乳为食，逐渐尝试嫩叶，毛色由金黄过渡到黑白。"},{"stage":"家族活动","time":"全年","desc":"猴群白天在崖壁与树冠间采食嫩叶，夜间返回岩洞或悬崖缝隙栖息。"}]',
 'whiteheadlangur.jpg');
SET @sid = LAST_INSERT_ID();
INSERT INTO t_species_province (species_id, province_code) VALUES (@sid,'45');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (@sid,'color','黑白'),(@sid,'env','森林'),(@sid,'env','灌丛草地'),(@sid,'feature','黑白配色'),(@sid,'feature','蓬松长尾');
INSERT INTO t_similar_species (species_id, similar_species_id) SELECT @sid, id FROM t_species WHERE code='goldenmonkey';
INSERT INTO t_similar_species (species_id, similar_species_id) SELECT @sid, id FROM t_species WHERE code='dianmonkey';

-- 9. 蟒蛇
INSERT INTO t_species (code, zh, en, latin, pinyin, aliases, class_name, order_name, family, size, protection, iucn, diet_type, intro, body_len, body_weight, body_extra, body_life, appearance, habitat, diet, activity, threats, measures, facts, refs, timeline, image) VALUES
('python', '蟒蛇', 'Burmese Python', 'Python bivittatus', 'mangshe', '["缅甸蟒","南蛇","琴蛇","蚺蛇"]', '爬行纲', '有鳞目', '蟒科', '大型', '国家一级', 'VU', '肉食性',
 '中国体型最大的蛇类之一，通体覆满棕褐与金黄色相间的云豹状大斑块，靠缠绕使猎物窒息后整吞，是华南森林与湿地生态系统的顶级捕食者。',
 '体长 3–5 m，大型个体可达 6 m 以上', '体重 20–70 kg，大型个体更重', '雌性通常大于雄性', '野外约 20–25 年',
 '["身体粗壮，头背呈棕黄色，体背有棕褐与金黄色相间的大块云状或网状斑纹，似豹纹。","头部较小、略呈三角形，眼后有深色纵纹，唇鳞具热感应窝。","无毒，靠强壮躯干缠绕挤压猎物，腹部鳞片宽大，利于地面爬行。"]',
 '分布于云南、广西、广东、海南、福建、贵州、湖南等华南与西南的森林、灌丛、溪流河谷与湿地附近，也见于东南亚地区；常在水源附近隐蔽，冬季进入洞穴或树洞越冬。',
 '以哺乳动物和鸟类为主，捕食鼠类、野兔、松鼠、小鹿、野猪幼崽和家禽，也吃蛙类与蜥蜴；进食后可数周不食。',
 '多独居，夜行性为主，靠唇鳞热感应窝感知温血猎物；夏季产卵，每次 10–40 枚，雌蛇盘卧卵上孵育并守护。',
 '["森林砍伐与湿地开发导致栖息地减少。","非法猎捕、食用与皮张贸易。","人蛇冲突及农业区误伤。"]',
 '["列入国家一级保护野生动物，严禁非法猎捕、交易和食用。","在云南、广西、海南等地保护区开展监测与栖息地保护。","开展猛禽救助、防蛇知识科普，减少人蛇冲突。"]',
 '["蟒蛇是中国本土体型最大的蛇类，无毒，主要靠缠绕使猎物窒息。","它是全球蛇类中产卵量较大的种类之一，单窝可达数十枚。","蟒蛇体表的金色网状斑纹有助于它隐藏在落叶层和岩缝中。"]',
 '["中国生物志库 ·《中国动物志·爬行纲》相关卷册（species.sciencereading.cn）","《中国爬行动物图鉴》","《国家重点保护野生动物名录》（2021 年）","IUCN Red List: Python bivittatus（VU）"]',
 '[{"stage":"出蛰活动","time":"春季","desc":"气温回升后结束冬眠，开始在水源附近活动并觅食补充体力。"},{"stage":"交配产卵","time":"4–7 月","desc":"雌蛇产卵 10–40 枚，盘卧卵上孵育并守护。"},{"stage":"孵化","time":"约 60–80 天","desc":"幼蛇破壳而出，出生即可独立生活并捕食蛙类和小型兽类。"},{"stage":"越冬","time":"秋末至冬季","desc":"气温下降后躲入洞穴、树洞或岩缝中越冬。"}]',
 'python.jpg');
SET @sid = LAST_INSERT_ID();
INSERT INTO t_species_province (species_id, province_code) VALUES (@sid,'53'),(@sid,'45'),(@sid,'44'),(@sid,'46'),(@sid,'35'),(@sid,'52'),(@sid,'43');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (@sid,'color','棕黄'),(@sid,'env','森林'),(@sid,'env','湿地沼泽'),(@sid,'feature','鳞甲');
INSERT INTO t_similar_species (species_id, similar_species_id) SELECT @sid, id FROM t_species WHERE code='mangshanviper';
INSERT INTO t_similar_species (species_id, similar_species_id) SELECT @sid, id FROM t_species WHERE code='alligator';

-- 10. 四爪陆龟
INSERT INTO t_species (code, zh, en, latin, pinyin, aliases, class_name, order_name, family, size, protection, iucn, diet_type, intro, body_len, body_weight, body_extra, body_life, appearance, habitat, diet, activity, threats, measures, facts, refs, timeline, image) VALUES
('horsfieldtortoise', '四爪陆龟', 'Horsfield''s Tortoise', 'Testudo horsfieldii', 'sizhaolugui', '["草原龟","蝼蛄龟","四爪龟"]', '爬行纲', '龟鳖目', '陆龟科', '小型', '国家一级', 'VU', '植食性',
 '中国唯一自然分布的内陆陆龟，四肢每肢仅有四爪，适应干旱草原与荒漠生境；在我国野外仅在新疆霍城一带有分布，是珍稀的“草原龟”。',
 '背甲长 13–25 cm', '体重约 0.3–2 kg', '背甲高隆近圆形，成年雌龟略大于雄龟', '野外约 30–40 年',
 '["背甲高隆呈圆形或椭圆形，呈黄褐至橄榄褐色，各盾片上有深色斑块和同心环纹。","四肢短粗呈柱状，覆有明显角质鳞片，每只脚上均只有四趾和四爪，是得名四爪陆龟的原因。","头部与四肢呈浅黄褐色，尾短小，腹甲平而宽大，雄龟尾较雌龟长。"]',
 '分布于中亚荒漠草原与山前丘陵，在我国仅新疆伊犁霍城县一带的干旱草原、荒漠草原和山前灌丛中有自然分布；喜在黄土坡、沟谷与草丛间掘洞隐蔽。',
 '以草本植物的嫩叶、茎、花、果实和种子为食，也吃少量多汁植物，春季取食最为活跃。',
 '多在白天活动，清晨与傍晚采食，中午炎热时钻入洞穴或草丛荫凉处；冬季和盛夏都会入洞休眠。每年 4–5 月交配，5–6 月产卵 2–4 枚，靠自然温度孵化。',
 '["栖息地被农田开垦、放牧和城镇化压缩。","非法捕捉与宠物贸易。","干旱气候与鼠害、火灾影响卵和幼龟成活。"]',
 '["列入国家一级保护野生动物，禁止捕捉、饲养和交易。","在新疆霍城建立四爪陆龟自然保护区，修复草原植被与洞穴生境。","开展人工繁育研究和社区宣传，减少放牧与人为干扰。"]',
 '["四爪陆龟是中国唯一自然分布的陆龟，仅见于新疆霍城一带。","它们每只脚只有四趾四爪，这是与其它陆龟区分的显著特征。","盛夏和严寒季节都会钻洞夏眠或冬眠，以度过恶劣气候。"]',
 '["中国生物志库 ·《中国动物志·爬行纲》相关卷册（species.sciencereading.cn）","《中国爬行动物图鉴》","《国家重点保护野生动物名录》（2021 年）","IUCN Red List: Testudo horsfieldii（VU）"]',
 '[{"stage":"出蛰","time":"3–4 月","desc":"气温回升后结束冬眠，从洞穴中爬出开始活动与采食。"},{"stage":"交配产卵","time":"4–6 月","desc":"春季交配后，雌龟在 5–6 月在向阳干燥的土穴中产卵 2–4 枚。"},{"stage":"孵化","time":"约 60–90 天","desc":"卵在自然温度下孵化，幼龟破壳后自行钻出地面。"},{"stage":"夏眠与冬眠","time":"盛夏及秋末至次年春","desc":"高温季节入洞夏眠，秋末转入更深的洞穴越冬。"}]',
 'horsfieldtortoise.jpg');
SET @sid = LAST_INSERT_ID();
INSERT INTO t_species_province (species_id, province_code) VALUES (@sid,'65');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (@sid,'color','棕黄'),(@sid,'env','灌丛草地'),(@sid,'env','高原草原'),(@sid,'feature','背部骨板'),(@sid,'feature','鳞甲');
INSERT INTO t_similar_species (species_id, similar_species_id) SELECT @sid, id FROM t_species WHERE code='hawksbill';
INSERT INTO t_similar_species (species_id, similar_species_id) SELECT @sid, id FROM t_species WHERE code='alligator';

-- 11. 达氏鳇
INSERT INTO t_species (code, zh, en, latin, pinyin, aliases, class_name, order_name, family, size, protection, iucn, diet_type, intro, body_len, body_weight, body_extra, body_life, appearance, habitat, diet, activity, threats, measures, facts, refs, timeline, image) VALUES
('dauriansturgeon', '达氏鳇', 'Kaluga', 'Huso dauricus', 'dashihuang', '["鳇鱼","黑龙江鳇","达乌尔鳇","鳇"]', '硬骨鱼纲', '鲟形目', '鲟科', '大型', '国家一级', 'CR', '肉食性',
 '起源于约 1.3 亿年前白垩纪的古老鱼类，素有“活化石”之称，是黑龙江流域体型最大的淡水鱼之一，性情凶猛，以捕食其他鱼类为生。',
 '体长可达 3–4 m，大型个体更长', '体重 100–400 kg，大型个体更重', '吻部尖长略上翘，口大', '野外可逾 50 年',
 '["体呈长梭形，背部和体侧灰黑至黄褐色，腹部淡黄白色，体表无鳞而覆有 5 行骨板。","吻部向前突出呈三角形，口大且能伸缩，口须 4 根，位于吻腹面。","眼小，尾鳍歪型，上叶长于下叶，胸鳍和尾鳍下叶色较深。"]',
 '分布于黑龙江（阿穆尔河）干流及其支流、乌苏里江、松花江下游和内蒙古呼伦湖等水域，也见于俄罗斯远东的黑龙江下游；栖息于河道较深、水流较急的江段与河口，幼鱼在浅水区索饵。',
 '为凶猛肉食性鱼类，幼鱼阶段吃水生昆虫和甲壳类，成鱼以鱼类为主食，可吞食数十厘米长的鱼；春季食欲旺盛。',
 '多在江底深潭与深槽活动，性成熟晚（雄鱼约 10 年、雌鱼约 10–13 年）；5–7 月逆流而上到河道沙砾底质孵化场繁殖，产卵量可达数十万粒。',
 '["过度捕捞（尤其偷捕鱼子酱原料）导致种群锐减。","水利工程阻隔洄游通道。","水污染与采砂破坏产卵场。"]',
 '["列入国家一级保护野生动物，严禁非法捕捞与贸易。","在黑龙江流域实施禁渔期制度，开展增殖放流与人工繁育。","加强边境水域联合执法，保护产卵场与幼鱼栖息地。"]',
 '["达氏鳇起源于距今约 1.3 亿年前的白垩纪，与现代硬骨鱼类同源，被称为“水中活化石”。","截至 2019 年的约 90 年间，全球种群数量减少 90% 以上。","它是黑龙江流域的顶级捕食者，对研究鱼类演化和古气候具有重要意义。"]',
 '["中国生物志库 ·《中国动物志·硬骨鱼纲》相关卷册（species.sciencereading.cn）","《中国濒危动物红皮书·鱼类》","《国家重点保护野生动物名录》（2021 年）","IUCN Red List: Huso dauricus（CR）"]',
 '[{"stage":"越冬","time":"秋末至次年春","desc":"成鱼集中在黑龙江深水江段越冬，活动减少。"},{"stage":"溯河产卵","time":"5–7 月","desc":"性成熟个体逆流上溯至河道沙砾底质处产卵，受精卵粘附在砾石上孵化。"},{"stage":"幼鱼索饵","time":"孵化后至当年","desc":"幼鱼在浅水缓流区捕食水生昆虫和小鱼，随水流逐渐向深水区扩散。"},{"stage":"成鱼成长","time":"数年至十余年","desc":"生长缓慢，约 10 年左右达到性成熟，成为江段中的大型掠食者。"}]',
 'dauriansturgeon.jpg');
SET @sid = LAST_INSERT_ID();
INSERT INTO t_species_province (species_id, province_code) VALUES (@sid,'23'),(@sid,'22'),(@sid,'15');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (@sid,'color','灰白'),(@sid,'env','溪流河流'),(@sid,'feature','背部骨板'),(@sid,'feature','背鳍长尾');
INSERT INTO t_similar_species (species_id, similar_species_id) SELECT @sid, id FROM t_species WHERE code='sturgeon';
INSERT INTO t_similar_species (species_id, similar_species_id) SELECT @sid, id FROM t_species WHERE code='dabrysturgeon';

-- 12. 川陕哲罗鲑
INSERT INTO t_species (code, zh, en, latin, pinyin, aliases, class_name, order_name, family, size, protection, iucn, diet_type, intro, body_len, body_weight, body_extra, body_life, appearance, habitat, diet, activity, threats, measures, facts, refs, timeline, image) VALUES
('hucho', '川陕哲罗鲑', 'Sichuan Taimen', 'Hucho bleekeri', 'chuanshanzheluogui', '["虎嘉鱼","猫鱼","大红鱼","长江哲罗鲑"]', '硬骨鱼纲', '鲑形目', '鲑科', '大型', '国家一级', 'CR', '肉食性',
 '第四纪冰川期遗留下来的珍稀冷水性鱼类，是长江上游的顶级捕食者，因体侧具虎豹状斑纹、雌鱼腹鳍和尾鳍带橙红色而被当地人称作“虎嘉鱼”“大红鱼”。',
 '体长 37–64 cm，记载最大可逾 1 m', '体重 1–2 kg，大型个体更重', '吻尖，口裂大，体呈长椭圆形', '野外约 10–15 年',
 '["体形狭长呈椭圆形、稍侧扁，背部苍青色或暗褐色，体侧银白并布满细小的深色斑点与虫纹。","口端位且口裂很大，下颌略突出，吻端稍尖，善于追捕鱼类。","雌鱼腹鳍和尾鳍后部呈橙红色，雄鱼偏紫黑色；尾柄较细，尾鳍分叉。"]',
 '分布于四川岷江、大渡河等长江上游支流以及陕西汉江上游等水温低、溶氧高、底质多卵石的清澈山涧溪流与河道中，也多见于海拔 1000–3000 米的冷水河段，是青藏高原地区唯一的鲑科鱼类。',
 '肉食性，幼鱼捕食水生昆虫，成鱼以小型鱼类、两栖类和水生昆虫为食，常在急流与深潭交界处伏击猎物。',
 '冷水性定居鱼类，不进行长距离洄游，多单独或小群活动；秋季（9–10 月）在砂砾底质的浅滩产卵，雌鱼用尾扇挖穴，产卵后亲鱼不护卵。',
 '["涉水工程（水电站、河道整治）切断栖息地。","过度捕捞与毒鱼、电鱼。","森林砍伐、采矿和面源污染导致水温升高与水质下降。"]',
 '["2021 年列为国家一级保护野生动物，并发布《川陕哲罗鲑拯救行动计划（2026—2035 年）》。","2024 年四川省农业科学院水产研究所等单位实现川陕哲罗鲑全人工繁殖，建立国内唯一人工种群。","在四川大渡河、陕西汉江上游等地开展自然种群监测、栖息地保护与增殖放流。"]',
 '["川陕哲罗鲑是第四纪冰川期自北方南迁的孑遗物种，是青藏高原地区唯一的鲑科鱼类。","其种群比大熊猫还稀少，曾被 IUCN 列为极危（CR），也是长江上游旗舰物种。","2024 年全人工繁殖成功，为自然种群恢复提供了种质基础。"]',
 '["中国生物志库 ·《中国动物志·硬骨鱼纲》相关卷册（species.sciencereading.cn）","《中国濒危动物红皮书·鱼类》","新华网：国家一级保护动物川陕哲罗鲑全人工繁殖成功（2024）","《国家重点保护野生动物名录》（2021 年）","IUCN Red List: Hucho bleekeri（CR）"]',
 '[{"stage":"越冬","time":"秋末至次年春","desc":"迁入干流或支流的深潭与岩隙中越冬，活动减少。"},{"stage":"繁殖产卵","time":"9–10 月","desc":"成鱼上溯至砂砾底质的浅滩，雌鱼扇挖产卵坑，产卵后亲鱼不护卵。"},{"stage":"孵化与幼鱼","time":"产卵后数周至次年","desc":"受精卵在低温流水中孵化，幼鱼在缓流浅滩捕食水生昆虫。"},{"stage":"成鱼成长","time":"数年后","desc":"幼鱼逐渐转为以小鱼为食，长成居于溪流深潭的顶级捕食者。"}]',
 'hucho.jpg');
SET @sid = LAST_INSERT_ID();
INSERT INTO t_species_province (species_id, province_code) VALUES (@sid,'51'),(@sid,'61');
INSERT INTO t_species_tag (species_id, tag_type, tag_name) VALUES (@sid,'color','棕黄'),(@sid,'env','溪流河流'),(@sid,'env','森林'),(@sid,'feature','背鳍长尾');
INSERT INTO t_similar_species (species_id, similar_species_id) SELECT @sid, id FROM t_species WHERE code='dauriansturgeon';
INSERT INTO t_similar_species (species_id, similar_species_id) SELECT @sid, id FROM t_species WHERE code='sturgeon';

-- 第 2 批新增物种与既有物种之间的生态关系
INSERT INTO t_relation (species_a_id, species_b_id, rel_type, note) SELECT a.id, b.id, 'region', '白鹤与东方白鹳都是东亚迁飞通道上的珍稀涉禽，都在东北至长江中下游的湿地间迁徙，常在鄱阳湖、黄河三角洲等湿地同域停歇越冬。' FROM t_species a, t_species b WHERE a.code='whitecrane' AND b.code='orientstork';
INSERT INTO t_relation (species_a_id, species_b_id, rel_type, note) SELECT a.id, b.id, 'habitat', '遗鸥与黑颈鹤都依赖高原与北方内陆的湖泊湿地，水位和湖心岛、湖滨草洲的变化直接影响它们的繁殖。' FROM t_species a, t_species b WHERE a.code='relictgull' AND b.code='blacknecked';
INSERT INTO t_relation (species_a_id, species_b_id, rel_type, note) SELECT a.id, b.id, 'taxon', '云豹与豹同属猫科豹属色型的猫科动物，都是森林中的顶级捕食者，云豹更偏树栖、豹更适应多样生境。' FROM t_species a, t_species b WHERE a.code='cloudedleopard' AND b.code='leopard';
INSERT INTO t_relation (species_a_id, species_b_id, rel_type, note) SELECT a.id, b.id, 'region', '豹与东北虎在东北温带森林同域分布，同为顶级捕食者，但虎偏爱马鹿、野猪等大型猎物，豹体型更小、食性更灵活。' FROM t_species a, t_species b WHERE a.code='leopard' AND b.code='tiger';
INSERT INTO t_relation (species_a_id, species_b_id, rel_type, note) SELECT a.id, b.id, 'region', '普氏原羚与藏羚羊都是青藏高原的特有有蹄类，前者仅存于青海湖周边，后者广布于羌塘高原，均为国家一级保护动物。' FROM t_species a, t_species b WHERE a.code='przewalski' AND b.code='tibetanantelope';
INSERT INTO t_relation (species_a_id, species_b_id, rel_type, note) SELECT a.id, b.id, 'taxon', '黑麂与麋鹿同属鹿科，黑麂是华东山地森林的中国特有种，麋鹿则是湿地大型鹿类，二者栖息环境差异明显。' FROM t_species a, t_species b WHERE a.code='blackmuntjac' AND b.code='milu';
INSERT INTO t_relation (species_a_id, species_b_id, rel_type, note) SELECT a.id, b.id, 'taxon', '白头叶猴与川金丝猴同属猴科，分别栖息于广西喀斯特石山森林与川陕鄂高山针叶林，都是我国特有的珍稀灵长类。' FROM t_species a, t_species b WHERE a.code='whiteheadlangur' AND b.code='goldenmonkey';
INSERT INTO t_relation (species_a_id, species_b_id, rel_type, note) SELECT a.id, b.id, 'taxon', '蟒蛇与莽山原矛头蝮都是华南森林中的大型蛇类，前者无毒靠缠绕捕食，后者有毒靠毒牙捕食，同属国家一级保护或重点保护爬行动物。' FROM t_species a, t_species b WHERE a.code='python' AND b.code='mangshanviper';
INSERT INTO t_relation (species_a_id, species_b_id, rel_type, note) SELECT a.id, b.id, 'taxon', '四爪陆龟与玳瑁同属龟鳖类，四爪陆龟是干旱草原上的陆生龟，玳瑁是热带海洋中的海龟，二者生活环境截然不同但都受非法贸易威胁。' FROM t_species a, t_species b WHERE a.code='horsfieldtortoise' AND b.code='hawksbill';
INSERT INTO t_relation (species_a_id, species_b_id, rel_type, note) SELECT a.id, b.id, 'taxon', '达氏鳇与中华鲟同属鲟科，都是体长数米、具骨板的古老鱼类，达氏鳇为黑龙江流域淡水定居型，中华鲟为江海洄游型。' FROM t_species a, t_species b WHERE a.code='dauriansturgeon' AND b.code='sturgeon';
INSERT INTO t_relation (species_a_id, species_b_id, rel_type, note) SELECT a.id, b.id, 'habitat', '川陕哲罗鲑与大鲵都生活在长江上游及其支流清凉、溶氧高的山涧溪流中，是冷水清洁溪流生态系统的旗舰物种。' FROM t_species a, t_species b WHERE a.code='hucho' AND b.code='salamander';

SET FOREIGN_KEY_CHECKS = 1;
