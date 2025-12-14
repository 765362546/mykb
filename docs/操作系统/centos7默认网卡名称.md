# centos7默认网卡名称\n\n

https://blog.csdn.net/qq751470431/article/details/77774808

先来看第一种：（第一次安装系统）

在选择安装centos系统时  用方向键锁定 install  centos 7     然后按下Tab键

就会在同页面的下方显示一行代码，我们就是在这行代码最后添加参数，达到永久修改网卡名称的效果：

 先空格 在输入 net.ifnames=0 biosdevname=0  然后回车

修改完成

========================================================================================================================

第二种：（系统已经安装好了，怎么修改网卡名称）


vim /etc/default/grub
GRUB_CMDLINE_LINUX 增加 net.ifnames=0 biosdevname=0

然后 grub2-mkconfig -o /boot/grub2/grub.cfg

reboot 重启

完成
