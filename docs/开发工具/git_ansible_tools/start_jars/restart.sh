#!/usr/bin/env bash
pid=`ps axu|grep "{{ item.name }}-{{ item.version|default(version) }}.jar"|grep -v grep|awk '{print $2}'`
if [ -n "$pid" ];then
    kill -s 9 $pid
fi
nohup java -jar -server -Xms256m -Xmx256m -XX:CompressedClassSpaceSize=128m -XX:MetaspaceSize=200m -XX:MaxMetaspaceSize=200m {{ item.name }}-{{ item.version|default(version) }}.jar 1>{{ item.name }}.log 2>&1 &