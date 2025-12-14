# prometheus学习笔记\n\nhttp://gitlab.magedu.com/MageEdu/prometheus-configs


https://prometheus.io/download/

https://prometheus.io/docs/instrumenting/exporters/


https://www.rabbitmq.com/prometheus.html

https://github.com/kbudde/rabbitmq_exporter

https://github.com/deadtrickster/prometheus_rabbitmq_exporter


https://github.com/justwatchcom/elasticsearch_exporter

https://github.com/vozlt/nginx-module-vts

https://github.com/hnlq715/nginx-vts-exporter


https://github.com/V3ckt0r/fluentd_exporter


https://docs.spring.io/spring-boot/docs/current/reference/html/production-ready-features.html#production-ready-metrics-export-prometheus


https://github.com/vegasbrianc/prometheus


https://grafana.com/grafana/dashboards

https://github.com/percona/grafana-dashboards/blob/master/dashboards/MySQL_Overview.json

https://grafana.com/grafana/dashboards/4371


https://github.com/ncabatoff/process-exporter/

https://blog.csdn.net/skh2015java/article/details/102572874

https://grafana.com/grafana/dashboards/249

https://grafana.com/grafana/dashboards/715

https://grafana.com/grafana/dashboards/8378

https://grafana.com/grafana/dashboards/4202


----------

使用企业微信机器人进行告警

参考 https://blog.csdn.net/qq_39680564/article/details/107835890

网上有其他方案，调用企业微信官方接口进行告警，这里通过通用的webhook方式，更通用一些

步骤:
1. 在企业微信中，创建机器人 
2. 创建/启动 webhook-adapter   

通用webhook接口，支持钉钉和企业微信

参考 https://github.com/guyongquan/webhook-adapter

docker run -d --name wechat-bot \
  -p 38000:80 \
  guyongquan/webhook-adapter:latest \
  --adapter=/app/prometheusalert/wx.js=/wx=https://qyapi.weixin.qq.com/cgi-bin/webhook/send?key=xxxxxxxxxxxxxxxxxxx

后边wx= 企业微信机器人的webhook地址

3. 配置alertmanager

alertmanager.yml
# 参考
global:
  resolve_timeout: 5m

route:
  group_by: ['alertname']
  group_wait: 10s
  group_interval: 10s
  repeat_interval: 1h
  receiver: 'web.hook'
receivers:
- name: 'web.hook'
  webhook_configs:
    - url: 'http://192.168.100.100:38000/adapter/wx'  #搭建的 webhook-adapter 地址 加上适配器参数
inhibit_rules:
  - source_match:
      severity: 'critical'
    target_match:
      severity: 'warning'
    equal: ['alertname', 'dev', 'instance']


4. prometheus 配置alertmanager

prometheus.yml中 

配置告警服务器地址
alerting:
   alertmanagers:
   - scheme: http
     static_configs:
        - targets:
        - "192.168.100.100:9093"

配置rule文件路径

rule_files:
  - 'alert.rules'


配置告警rule
根据业务实际需要修改，这里随便找了一个
alert.rules

groups:
- name: node
  rules:

  # Alert for any instance that is unreachable for >2 minutes.
  - alert: service_down
    expr: up == 0
    for: 2m
    labels:
      severity: warning
    annotations:
      summary: "Instance {{ $labels.instance }} down"
      description: "{{ $labels.instance }} of job {{ $labels.job }} has been down for more than 2 minutes."

  - alert: high_load
    expr: node_load1 > 0.5
    for: 2m
    labels:
      severity: warning
    annotations:
      summary: "Instance {{ $labels.instance }} under high load"
      description: "{{ $labels.instance }} of job {{ $labels.job }} is under high load."


   ------------
   allinone

   ```
   cat docker-compose.yml
version: '3.7'

volumes:
    prometheus_data: {}
    grafana_data: {}

networks:
  front-tier:
  back-tier:

services:

  prometheus:
    image: prom/prometheus:v2.1.0
    volumes:
      - ./prometheus:/etc/prometheus
      - prometheus_data:/prometheus
    command:
      - '--config.file=/etc/prometheus/prometheus.yml'
      - '--storage.tsdb.path=/prometheus'
      - '--web.console.libraries=/usr/share/prometheus/console_libraries'
      - '--web.console.templates=/usr/share/prometheus/consoles'
    ports:
      - 9090:9090
    networks:
      - back-tier

  alertmanager:
    image: prom/alertmanager
    ports:
      - 9093:9093
    volumes:
      - ./alertmanager:/etc/alertmanager
    networks:
      - back-tier
    restart: always
    command:
      - '--config.file=/etc/alertmanager/config.yml'
      - '--storage.path=/alertmanager'

  grafana:
    image: grafana/grafana
    user: "472"
    depends_on:
      - prometheus
    ports:
      - 3000:3000
    volumes:
      - grafana_data:/var/lib/grafana
      - ./grafana/provisioning:/etc/grafana/provisioning
    env_file:
      - ./grafana/config.monitoring
    networks:
      - back-tier
      - front-tier
    restart: always

  webhook-adapter:
    image: guyongquan/webhook-adapter:latest
    command: --adapter=/app/prometheusalert/wx.js=/wx=https://qyapi.weixin.qq.com/cgi-bin/webhook/send?key=xxxxxxxxxxxxxxxxx
    # ports:
    #  - 38000:80
    networks:
      - back-tier

```


```
cat alertmanager/config.yml
global:
  resolve_timeout: 5m

route:
  group_by: ['alertname']
  group_wait: 10s
  group_interval: 10s
  repeat_interval: 1h
  receiver: 'web.hook'
receivers:
- name: 'web.hook'
  webhook_configs:
    - url: 'http://webhook-adapter:80/adapter/wx'  #搭建的 webhook-adapter 地址 加上适配器参数
inhibit_rules:
  - source_match:
      severity: 'critical'
    target_match:
      severity: 'warning'
    equal: ['alertname', 'dev', 'instance']


cat prometheus/prometheus.yml
global:
  scrape_interval:     15s # By default, scrape targets every 15 seconds.
  evaluation_interval: 15s # By default, scrape targets every 15 seconds.
  scrape_timeout: 15s

  external_labels:
      monitor: 'my-project'

alerting:
  alertmanagers:
  - scheme: http
    static_configs:
    - targets:
      - "alertmanager:9093"

rule_files:
  - 'alert.rules'


scrape_configs:
  - job_name: 'prometheus'
    scrape_interval: 5s
    static_configs:
         - targets: ['localhost:9090']

  - job_name: 'node-exporter'
    scrape_interval: 5s
    file_sd_configs:
         - files:
             - 'node.yml'

  - job_name: 'mysql'
    scrape_interval: 5s
    file_sd_configs:
         - files:
             - 'mysql.yml'

  - job_name: 'process'
    scrape_interval: 5s
    file_sd_configs:
         - files:
             - 'process.yml'


```
