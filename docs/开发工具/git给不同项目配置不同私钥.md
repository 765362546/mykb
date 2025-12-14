# git给不同项目配置不同私钥\n\n参考

https://blog.csdn.net/weixin_41830716/article/details/106356020


生成私钥时，指定路径，或者生成后，手动重命名


给不同项目指定私钥路径，使用下面的命令即可

```
git config --local core.sshCommand 'ssh -i /root/.ssh/id_rsa_99'
```
