# centos常用环境初始化\n\n


## 需要的东西整理

init 初始化

1. 配置主机名
2. 配置hosts
3. 关闭selinux
4. 关闭防火墙
5. 配置timezone
6. 配置ntp
7. 配置history以及PS1等

system 系统参数

1. 配置sysctl
2. 配置limit
3. 关闭swap
4. 关闭用不到的服务


yum 软件源配置

1. 配置yum源

   base

   epel

   ius-7  ？ git244


basepackage 安装常用软件

1. 安装常用包，命令补全


sshd 优化sshd配置

1. 配置sshd
2. rsa配置


ansible 

1. 配置pip.conf
2. 配置ansible
3. 安装常用python模块


docker

1. 配置docker
2. docker image


git

1. git高版本安装
2. git常用配置


user

1. 添加用户


yum_repo

1. 制作yum源

pip_repo

1. 制作pip源

docker_repo

1. 制作docker仓库


免密


prometheus

node_exporter

mysql_exporter

haproxy_exporter

nginx_exporter

rabbitmq_exporter

es_exporter


https://galaxy.ansible.com/robertdebock/development_environment

https://robertdebock.nl/

https://github.com/robertdebock/
