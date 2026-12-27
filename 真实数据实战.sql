CREATE TABLE house_clean (
    id INT AUTO_INCREMENT PRIMARY KEY,
    province VARCHAR(50),
    city VARCHAR(50),
    address VARCHAR(100),
    name VARCHAR(100),
    area DECIMAL(6,2),       -- 去掉“平方米”
    floor VARCHAR(30),        -- 中层/高层/低层
    total_price DECIMAL(8,2),-- 去掉“万元”
    unit_price INT,           -- 去掉“元/㎡”
    rooms VARCHAR(20),        -- 3室2厅
    toward VARCHAR(20),
    build_year INT,
    origin_url VARCHAR(200)
);
#        #           删除用的                   drop table if exists house_clean;
show tables from quant_advanced;

select * from house_clean;

# 1 找出每个省里面 平均单价最高的 top 2 城市 
select * from 
(select province,
city,
round(avg(unit_price),2),
       rank() over(partition by province order by avg(unit_price) desc) as rnk
from house_clean
group by province,city) as t
where rnk <= 2
order by province,rnk;

# 2 对比高层 中层 低层  哪个楼层的平均单价最高 
select 
floor_type,
round(avg(unit_price),2) as avg_price
from house_clean
group by floor_type
order by avg_price desc;

# 算一下 次新房 建成年份 >=2015 和 老破小 <= 2010 在各省的平均总价差 
SELECT 
    province,
    ROUND(new_avg, 2) AS '次新房均价',
    ROUND(old_avg, 2) AS '老破小均价',
    ROUND(new_avg - old_avg, 2) AS '差价'
FROM (
    SELECT 
        province,
        AVG(CASE WHEN build_year >= 2015 THEN total_price END) AS new_avg,
        AVG(CASE WHEN build_year <= 2010 THEN total_price END) AS old_avg
    FROM house_clean
    GROUP BY province
) AS temp
ORDER BY 差价 DESC;
# 第二种方法 
WITH temp AS (
    SELECT 
        province,
        AVG(CASE WHEN build_year >= 2015 THEN total_price END) AS new_avg,
        AVG(CASE WHEN build_year <= 2010 THEN total_price END) AS old_avg
    FROM house_clean
    GROUP BY province
)
SELECT 
    province,
    ROUND(new_avg, 2) AS '次新房均价',
    ROUND(old_avg, 2) AS '老破小均价',
    ROUND(new_avg - old_avg, 2) AS '差价'
FROM temp
ORDER BY 差价 DESC;

# 找出每个城市 ，单价高于该城市平均价格20% 的豪宅盘 

select * from
(select city,unit_price,avg(unit_price) over(partition by city)
as avg_price
from house_clean) as x
where unit_price > avg_price * 1.2;

#统计每个字段缺失值 
SELECT 
    COUNT(*) AS '总行数',
    SUM(CASE WHEN province IS NULL THEN 1 ELSE 0 END) AS '缺省份',
    SUM(CASE WHEN city IS NULL THEN 1 ELSE 0 END) AS '缺城市',
    SUM(CASE WHEN area IS NULL THEN 1 ELSE 0 END) AS '缺面积',
    SUM(CASE WHEN total_price IS NULL THEN 1 ELSE 0 END) AS '缺总价',
    SUM(CASE WHEN unit_price IS NULL THEN 1 ELSE 0 END) AS '缺单价',
    SUM(CASE WHEN floor IS NULL THEN 1 ELSE 0 END) AS '缺楼层',
    SUM(CASE WHEN build_year IS NULL THEN 1 ELSE 0 END) AS '缺年份',
    SUM(CASE WHEN toward IS NULL THEN 1 ELSE 0 END) AS '缺朝向'
FROM house_clean;