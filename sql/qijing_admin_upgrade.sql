-- 栖境 · 后台管理与用户动物线索升级脚本（适用于已部署的旧库，不删除现有数据）
USE qijing;

CREATE TABLE IF NOT EXISTS t_clue (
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
