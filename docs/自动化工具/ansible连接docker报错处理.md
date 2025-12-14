# ansible连接docker报错处理\n\n安装依赖模块
pip install docker

配置 inventory

[docker]
server1

[docker:vars]
ansible_user=root
ansible_connection=docker

ansible -i inventory all -m ping 报错

ansible docker connection type requires docker 1.3 or higher

排查，根据报错信息

grep "docker connection type requires docker 1.3 or higher" -r /usr/lib/python2.7/site-packages/ansible/

定位到 /usr/lib/python2.7/site-packages/ansible/plugins/connection/docker.py

里面有个判断docker版本的

```
if docker_version == u'dev':
  display.warning(u'Docker version number is "dev". Will assume latest version.')
if docker_version != u'dev' and LooseVersion(docker_version) < LooseVersion(u'1.3'):
  raise AnsibleError('docker connection type requires docker 1.3 or higher')
```

在这段之前添加
print('------------',docker_version)

再次 ansible -i inventory all -m ping -v
打印出的版本为 0.0.0-20190727010531-15bdbd76a5
直接命令行 docker version 发现版本号确实是这个
docker版本的命名方式不同，导致这个模块判断有问题
直接将这一段注释掉，然后在执行  成功


----

连接本机docker，不需要其他修改

如果是连接远程服务器上的docker，需要如下操作

1. docker服务器上

   修改 /usr/lib/systemd/system/docker.service 

   在ExecStart的值后边增加  -H tcp://0.0.0.0:2375

   然后

   systemctl daemon-reload

   systemctl restart docker

   netstat -tnlp 检查是否监听了2375 

2. 运行ansible的这台服务器上

   export DOCKER_HOST=tcp://192.168.8.64:2375

   
