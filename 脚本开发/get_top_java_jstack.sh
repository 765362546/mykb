#!/bin/bash
DATE=`date +%Y%m%d_%H%M`

#获取占用cpu最高的java进程的pid
JPID=$(top -b -n1 | grep "java" | head -1|awk '{print $1}')
#获取工程名 需要提前手动修改egrep过滤的内容
JPNAME=$(ps -ef|grep ${JPID}|egrep -o "ansible.*jar")

#获取线程信息
#JTID=$(top -Hn 1 -p ${JPID}|grep java|head -1|awk '{print $2}')
JTID=$(ps -Tp ${JPID} -o tid,pcpu  --no-headers|sort -nrk2|head -n 1|awk '{print $1}')


JTID16=`builtin printf "%x" ${JTID}`

echo "工程名:${JPNAME} 进程号:${JPID} 线程号:${JTID}  线程号16进制:${JTID16}"
echo "生成jstack文件 ${JPNAME}_${JPID}_${JTID}_${JTID16}_${DATE}.thread"
#导出jstack数据
[[ -n ${JTID} ]] && jstack ${JPID} |grep ${JTID16} -A 30 > ./${JPNAME}_${JPID}_${JTID}_${JTID16}_${DATE}.thread
echo "完成"

