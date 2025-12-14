#!/bin/bash


#仲裁文件，根据是否存在这个文件，来判断是否已经安装；可以在这个文件中写入部署信息

IS_INSTALL=/data/installed

keep(){
#用于保持容器运行，并检查资源状态
while true
do
 echo "============================"
 cat $IS_INSTALL
 #添加检测语句
 echo "java进程数：为 $(ps -ef|grep  java|grep -v grep|wc -l)"
 echo "node进程数：为 $(ps -ef|grep  node|grep -v grep|wc -l)"
 echo "端口监听情况"
 netstat -tnlp|egrep "node|java"|sort -k3
 sleep 10
done
}

start(){
 #添加启动函数--可以从其他脚本source进来
 echo "启动工程"
}

if [ -f $IS_INSTALL  ] ;then
   echo "$IS_INSTALL 存在，已安装，直接启动"
   #添加运行语句
   start
   keep
else
  echo "开始安装"
  #添加安装语句
  #...

  #部署完成后，将信息写入installed 可以根据需要，将多个信息写入
  echo "部署时间 $(date '+%Y/%m/%d %H:%M')" >  $IS_INSTALL  && echo "安装完成"|| echo "安装失败!!"
  #完成后，启动 
  start
  keep
fi

