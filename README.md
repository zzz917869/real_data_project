# 真实房屋数据清洗与多维分析项目（MySQL + Python）

## 一、项目背景
本项目基于 131 条真实二手房挂牌房源数据（涵盖全国多省/直辖市/自治区），模拟真实业务场景中的“脏数据”清洗、入库、SQL 多维聚合与可视化分析全流程。

数据包含字段：省份、城市、地址、小区名、面积、楼层、总价、单价、户型、朝向、建成年份、来源链接。

## 二、数据清洗流程（Python / Pandas）
原始 CSV 数据存在大量非结构化与缺失问题，清洗核心步骤如下：

1. **去除单位，转为数值**：
   - 面积：去除“平方米”后转为浮点数
   - 总价：去除“万元”后转为浮点数
   - 单价：去除“元/㎡”后转为浮点数
2. **提取楼层类型**：
   - 用正则从“中层(共33层)”提取出 `floor_type`（高/中/低）
3. **缺失值容错**：
   - 使用 `pd.to_numeric(..., errors='coerce')` 将脏字符转成 `NaN`，防止程序报错
4. **重命名规范字段**：
   - `price → total_price`，`unit → unit_price`，`year → build_year`
5. **入库 MySQL**：
   - 通过 `df.to_sql('house_clean', con=engine, if_exists='replace', index=False)` 批量写入数据库

## 三、SQL 业务分析实战
数据入库后，使用 MySQL 进行多维度聚合与窗口函数分析：

1. **省份房价排名**：`GROUP BY province` 计算各省平均单价 Top 10
2. **楼层溢价分析**：`GROUP BY floor_type` 对比高/中/低层平均单价
3. **新旧房总价差**：`CASE WHEN build_year >= 2015 / <= 2010` + `WITH` CTE 计算各省次新房与老破小均价差
4. **城市豪宅挖掘**：`AVG(unit_price) OVER(PARTITION BY city)` 筛选高于本城均价 20% 的楼盘
5. **数据质量审计**：`COUNT(*) - COUNT(列名)` 统计各字段缺失情况

## 四、可视化成果（Matplotlib / Seaborn）
- 各省平均单价 Top 10 横向柱状图
- 高/中/低楼层平均单价对比柱状图
- 各省次新房 vs 老破小平均总价双柱对比图
- 房屋特征相关性热力图（price / area / unit / building_age）
- 房价分布直方图

## 五、技术栈与工程规范
- **数据库**：MySQL 8.0（DDL/DML、GROUP BY、CASE WHEN、WITH CTE、窗口函数）
- **Python**：Pandas（数据清洗/类型转换/正则提取）、SQLAlchemy、Matplotlib、Seaborn
- **安全规范**：使用 `python-dotenv` 管理数据库密码，并通过 `.gitignore` 排除 `.env` 文件，防止敏感信息泄露
