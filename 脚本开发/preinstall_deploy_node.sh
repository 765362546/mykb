#!/bin/bash
LANG=en_US.UTF-8

#用户判断
if [ $UID != '0'  ];then
  echo '请使用root用户执行当前脚本'
  exit 1
fi

#介质路径
D_PATH=/tmp/2.1.5

#当前时间
C_TIME=$(date "+%Y%m%d_%H%M")

#当前路径
DIR=$(cd $(dirname "$0") || exit;pwd)



############
# 定义一些基础函数
red_echo(){
    printf "\033[31m%s\033[0m\n" "$1"
}

green_echo(){
    printf "\033[32m%s\033[0m\n" "$1"
}

yellow_echo(){
    printf "\033[33m%s\033[0m\n" "$1"
}

# 判断上一个命令的返回值
CHK_RTN(){
   if [ $? -ne 0 ]
   then
	red_echo "脚本自动中断, 请检查报错信息!"
	exit 1
   fi
}

chk_sum(){
# 检查md5
md5sum -c "$1"
CHK_RTN
}

#####


if [ -d "${D_PATH}" ];then
  red_echo "介质存放路径 ${D_PATH} 不存在，请手动处理!"
  exit 1
fi


unzip_files(){
mv upel-1.1.0-everything-1810.iso /data/ && \
tar xf iris-ansible.tar.gz -C /data/ && \
tar xf deployment.tar.gz -C /data/   && \
tar xf pkgs.tar.gz -C /data/ && \
\cp AUTOOPS-*.gz /tmp/ 
CHK_RTN
}

mk_yum_cdrom(){
if [ -d '/mnt/repo' ];then
  umount /mnt/repo &>/dev/null
else
  mkdir /mnt/repo 
fi

mount /data/upel-1.1.0-everything-1810.iso /mnt/repo 
CHK_RTN

if [ ! -d "/etc/yum.repos.d/bak_${C_TIME}" ];then
  mkdir /etc/yum.repos.d/bak_"${C_TIME}"
fi

mv /etc/yum.repos.d/*.repo /etc/yum.repos.d/bak_"${C_TIME}"/ &>/dev/null

cat > /etc/yum.repos.d/iris.repo <<EOF
[iris]
name=iris
baseurl=file:///mnt/repo/
enabled=1
gpgcheck=0
EOF

yum clean all && yum makecache
CHK_RTN

}

install_ansible(){
yum localinstall -y --nogpgcheck /data/iris-ansible/ansible_install/*.rpm
CHK_RTN
\cp -f /data/iris-ansible/ansible/roles/ansible_executor/files/ansible.cfg /etc/ansible/ansible.cfg
ansible --version |grep 'ansible 2.8.4'
red_echo 'ansible版本异常，请手动处理!'
CHK_RTN
}

main(){
  cd ${D_PATH} 
  chk_sum md5.txt
  unzip_files
  mk_yum_cdrom
  install_ansible
}

main
