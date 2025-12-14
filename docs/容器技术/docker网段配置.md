# docker网段配置\n\n参考： https://www.cnblogs.com/autohome7390/p/10955118.html

参考: https://docs.docker.com/config/daemon/

参考: 新: https://mp.weixin.qq.com/s/3kHrTfBWmB1PKxNR3u564g

docker用到的网段，涉及到两个地方，一个是docker0，一个是docker-compose等创建容器时，**自动**创建的网络的网段


可以手动指定，这里说的是配置默认值的方法


默认值 都是修改 /etc/docker/daemon.json


docker0的    

```
"bip": "10.1.0.1/16"
```


network create的 

```
   "default-address-pools": [
    {
      "base": "10.2.0.0/24",
      "size": 24
    }
  ],
```

----


另外一种方式：

将bip置空，"default-address-pools" 写多个(3个)地址段，其中第一个就是docker0要用到的，第二个是docker network create创建的，第三个

-----


仓库镜像地址

其中 insecure-registries 是指没使用https的

```
{
   "registry-mirrors": [
        "https://r0wz5ez0.mirror.aliyuncs.com"
    ],
    "insecure-registries": [
    "172.16.35.7:5000"
    ]
}

```


----

全量 参考1

```
{
   "bip": "10.1.0.1/16",
   "default-address-pools": [
    {
      "base": "10.2.0.0/24",
      "size": 24
    }
  ],
   "registry-mirrors": [
        "https://r0wz5ez0.mirror.aliyuncs.com",
        "http://f1361db2.m.daocloud.io"
    ],
    "insecure-registries": ["172.16.35.7:5000"]
}

```

全量 参考2

```
{
   "bip": "",
   "default-address-pools": [
    {"base": "10.2.0.0/24","size": 24},
    {"base": "10.3.0.0/24","size": 24},
    {"base": "10.4.0.0/24","size": 24}
  ],
   "registry-mirrors": [
        "https://r0wz5ez0.mirror.aliyuncs.com",
        "http://f1361db2.m.daocloud.io"
    ],
    "insecure-registries": ["172.16.35.7:5000"]
}

```

其他

```
{
  "graph": "/data/docker",        //docker的工作目录。会自动生成一些文件夹 注: 高版本改为了 "data-root"
  "storage-driver": "overlay2",       //存储驱动。使用overlay2
  "insecure-registries": ["registry.access.r示例edhat.com","quay示例.io"],        //不安全的registries。自己的私有仓库也填在里边
  "registry-mirrors": ["https://q2gr04ke.mirror.aliyuncs.com"],     //镜像加速源。这里是阿里的
  "bip": "172.7.22.1/24",       //docker的网络地址
  "exec-opts": ["native.cgroupdriver=systemd"],
  "live-restore": true
}
```


https://docs.docker.com/engine/reference/commandline/dockerd/#daemon-configuration-file

dockerd --help


完整全量:

```
{
"data-root": "/data/docker",
"live-restore": true,
"bip": "",
"insecure-registries": ["172.20.151.7:5000","172.16.35.7:5000"],
"registry-mirrors": ["https://r0wz5ez0.mirror.aliyuncs.com","http://f1361db2.m.daocloud.io"],
   "default-address-pools": [
    {"base": "10.2.0.0/16","size": 24},
    {"base": "10.3.0.0/16","size": 24},
    {"base": "10.4.0.0/16","size": 24}
  ]
}

```

使用docker info查看
使用 dockerd --help 查看daemon.json中支持的配置(命令行参数，可以在系统服务中配置，也可以在daemon.json中配置)

=======================
containerd 配置镜像站

https://containerd.io/
https://github.com/containerd/containerd/blob/main/docs/hosts.md
https://github.com/containerd/containerd/blob/main/docs/cri/registry.md


/etc/containerd/certs.d/docker.io/hosts.toml
server = "https://docker.io"

[host]

  [host."https://hub.maleilearn.xyz/"]
    capabilities = ["pull", "resolve"]
    skip_verify = true
  [host."https://dockerproxy.net/"]
    capabilities = ["pull", "resolve"]
    skip_verify = true


==========
搭建镜像站
https://github.com/dqzboy/Docker-Proxy
