# linux登录与不登录变量加载顺序\n\n[root@middle ~/test] eth0 = 192.168.20.33
# su - dr_onlas
Last login: Thu Jan 14 11:19:08 CST 2021 on pts/0
Thu Jan 14 11:21:36 CST 2021 i am in /etc/profile.d/
Thu Jan 14 11:21:36 CST 2021 i am /etc/profile
Thu Jan 14 11:21:36 CST 2021 i am /etc/bashrc
Thu Jan 14 11:21:36 CST 2021 i am ~/.bashrc
Thu Jan 14 11:21:36 CST 2021 i am ~/.bash_profile
[dr_onlas@middle ~] eth0 = 192.168.20.33
$ exit
logout
[root@middle ~/test] eth0 = 192.168.20.33
# su  dr_onlas
Thu Jan 14 11:21:43 CST 2021 i am in /etc/profile.d/
Thu Jan 14 11:21:43 CST 2021 i am /etc/bashrc
Thu Jan 14 11:21:43 CST 2021 i am ~/.bashrc
[dr_onlas@middle /root/test] eth0 = 192.168.20.33
