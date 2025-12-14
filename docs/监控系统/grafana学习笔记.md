# grafana学习笔记\n\n

教程 https://www.bilibili.com/read/cv7004400


https://hub.docker.com/r/chenwl2016/grafana-chs   汉化的

https://github.com/chenweil/grafana


插件

https://www.echartsis.com/examples/zh/index.html

https://github.com/ocpeng/grafana-chinamag-panel-master


- 作为metric的，不能是int类型，需要做转换，比如concat()函数等
- query option
  - Min interval 最小间隔，是显示的时间最小间隔，比如设置为1d  即以天为维度进行统计
  - Relative time 限制死显示的时间范围，配置了这个，界面上调整时间范围就无效了；一般用于某些大屏，比如显示一年的统计，不允许缩小范围
  - Time shift  偏移，比如不显示最近1天的---按天统计的那种，当天还没过去，统计不准，通过偏移量，不显示
  - Hide time info 是否在界面上显示时间范围信息，右上角
- graph图
  - display中
    - bars 显示柱形
    - lines 显示线
      - Staircase 显示平滑曲线，还是阶梯状的线
      - Area fill 线下阴影部分的不透明度
        - Fill gradient 阴影的颜色 是否渐变
    - Points 显示点
  - Hover tooltip  鼠标放到图中时，显示所有指标的数据，还是显示单个的
  - Series overrides 单独为某个指标，设置显示效果，比如其他的是柱形，单独给某个关闭柱形，开启线形，单独显示到右侧Y轴 等等
  - Axes 
    - Y轴 unit 由short改为none    short 效果，比如1000 会显示为1k
  - legend
    - 显示图例 即 图标边上，显示的那个什么颜色，代表什么指标  ，还可以显示表格，汇总一些数据


坑：

mysql 通过group by统计时，尤其是 时间+状态 进行统计，有可能，某个状态在某个时间点没有值，对于这种数据，需要补充上0    ---百度搜索mysql group by 补0

网上的思路，大部分都是通过left join，在加上ifnull函数，进行补0，对于多个字段group by，思路一样，但是比较麻烦，而且还得考虑性能

- 查询所有状态的值，去重
- 查询所有时间的值，去重
- 联合查询，让每个时间，都能对应所有状态
- 联合查询的结果，去left join （ select 时间，状态，统计数量  from xx  [where] group by xx,xx ） on 时间=时间，状态=状态   order by 时间，状态


---

```

整理 旧版调度计划
select 
tmp1.time_sec,
case tmp1.status
when 0 then '未执行' when 1 then '执行中' when 2 then '执行成功' when 3 then '执行失败' end as metric,
ifnull(tmp2.value,0) as value
from
(select tb1.status,tb2.time_sec from (
select DISTINCT status from yl_executive_record) tb1,(
select DISTINCT UNIX_TIMESTAMP(DATE_FORMAT(cst_create,'%Y-%m-01')) AS "time_sec" from yl_executive_record) tb2) tmp1 
left join
(SELECT
UNIX_TIMESTAMP(DATE_FORMAT(cst_create,'%Y-%m-01')) AS "time_sec",
status,
count(*) as value
from yl_executive_record
where delete_flag=0 and category=2
GROUP BY DATE_FORMAT(cst_create,'%Y-%m'),status
) tmp2 
on tmp1.status=tmp2.status and tmp1.time_sec=tmp2.time_sec
order by 1,2

# delete_flag=0 未删除  category=2 平台类
# 界面上查询的，有筛选cti权限，有可能不一致
```

```
# 新版
SELECT
	tmp1.time_sec,
CASE
		tmp1.workflow_status 
		WHEN 0 THEN
		'执行中' 
		WHEN 1 THEN
		'执行成功' 
		WHEN 2 THEN
		'执行失败' 
	END AS metric,
	ifnull( tmp2.VALUE, 0 ) AS 
VALUE
	
FROM
	(
	SELECT DISTINCT
		tb1.workflow_status,
		tb2.time_sec 
	FROM
		( SELECT DISTINCT workflow_status FROM schedule_plan_execute_record_model ) tb1,(
		SELECT
			UNIX_TIMESTAMP(
			FROM_UNIXTIME( start_time / 1000, '%Y-%m-01' )) AS time_sec 
		FROM
			schedule_plan_execute_record_model 
		) tb2 
	) tmp1
	LEFT JOIN (
	SELECT
		UNIX_TIMESTAMP(
		FROM_UNIXTIME( start_time / 1000, '%Y-%m-01' )) AS time_sec,
		workflow_status,
		count(*) AS "value" 
	FROM
		schedule_plan_execute_record_model 
	GROUP BY
		FROM_UNIXTIME( start_time / 1000, '%Y-%m' ),
		workflow_status 
	) tmp2 ON tmp1.time_sec = tmp2.time_sec 
	AND tmp1.workflow_status = tmp2.workflow_status
order by 1,2
```
