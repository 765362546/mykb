#!/bin/bash

# 功能: 清理prometheus n天前的 数据
# 注意: prometheus 需要启用 --web.enable-admin-api 否则不可用

# prometheus监听地址
baseurl="http://127.0.0.1:9101"

# 清理多少天之前的数据
days=30

#转为时间戳
expire_end_time=$(date -d "${days} day ago" +%s)
#expire_end_time=$(date -d "5 minute ago" +%s)

#转为当天日期
ago_date=$(date -d "${days} day ago" +%F)

if ! which jq &>/dev/null;then
   echo "请安装jq命令"
   exit 0
fi

#判断下up指标 在指定的那天，是否存在数据 --- 一般都有这个指标
check(){
  nums=$(curl "${baseurl}/api/v1/query?query=up%20offset%20${days}d" 2>/dev/null|jq '.data.result|length')
  if [ $? -ne 0 ];then
     echo "check命令异常，请人工检查"
     exit 1
  fi

  if [ -n ${nums} ] && [ ${nums} -gt 0 ];then
     echo "up指标 在 ${ago_date} 的数量为: $nums" 
     return 0
  fi
  return 1
}

   


clean(){
  metrics=$(curl "${baseurl}/api/v1/label/__name__/values"  2>/dev/null|jq '.data[]')
  
  for name in ${metrics[@]};do
      name=$(echo $name | sed 's/"//g')
      echo "clean $name"
      curl -XPOST -g "${baseurl}/api/v1/admin/tsdb/delete_series?match[]=${name}&end=${expire_end_time}"
  done
  curl -X POST "${baseurl}/api/v1/admin/tsdb/clean_tombstones"
}

if check;then
   echo "执行清理"
   clean
   check
else
   echo "$days 天前up指标无数据"
fi
