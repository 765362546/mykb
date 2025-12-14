#!/bin/bash
echo "只支持centos7;如果是centos6，参考官网，先升级内核到3.10+"
echo "安装docker 如果没有外网,手动下载rpm包,拷贝，安装---可以用yum  install --downloadonly --downloaddir=./RPMS/ xxxx"
yum install -y yum-utils device-mapper-persistent-data lvm2
yum-config-manager --add-repo https://mirrors.aliyun.com/docker-ce/linux/centos/docker-ce.repo
yum makecache fast
yum -y install docker-ce
service docker start

echo "配置镜像加速---如果没有外网，忽略"
curl -sSL https://get.daocloud.io/daotools/set_mirror.sh | sh -s http://f1361db2.m.daocloud.io

echo "安装docker-compose 如果上不了网，手动下载，拷贝"
curl -L https://get.daocloud.io/docker/compose/releases/download/1.25.0/docker-compose-`uname -s`-`uname -m` > /usr/local/bin/docker-compose
chmod +x /usr/local/bin/docker-compose

echo "导入镜像文件  docker image load < xxx.tar.gz "
echo "导出镜像文件  docker image save xxx:xx |gzip -9 > xxx.xx.tar.gz "
