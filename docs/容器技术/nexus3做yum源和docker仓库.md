# nexus3做yum源和docker仓库

## 1. 使用docker-compose启动nexus3

```bash
cat > docker-compose.yaml << EOF
version: '3.7'
services:
  nexus:
    image: sonatype/nexus3:3.38.1
    volumes:
      - "./data:/nexus-data"
    ports:
      # 管理端口&YUM源端口
      - "8081:8081"
      # docker registry group端口
      - "80:80"
      # docker registry host端口 允许上传
      - "10080:10080"

EOF
```

## 2. 登录8081端口，修改密码 等

  初始密码在 ./data/admin.password
  可以根据需要创建blob，将不同的仓库存储与不同的blob

## 3. 删除用不到的仓库(略)

## 4. 创建yum仓库

### 创建host仓库(略)
上传rpm可以通过命令行 
```bash
curl -v --user 'admin:admin123' --upload-file ./test.rpm http://localhost:8081/repository/yum-hosted/test.rpm
```
### 创建proxy仓库
方法都一样，这里记录使用的阿里云的几个仓库的url，可以根据需要写到下级目录，写repo的时候需要配套修改
1. centos镜像库: https://mirrors.aliyun.com/centos/
2. epel镜像库:  https://mirrors.aliyun.com/epel/
3. docker-ce镜像库: https://mirrors.aliyun.com/docker-ce/linux/centos/  #这个就写的下级目录
4. k8s镜像库: https://mirrors.aliyun.com/kubernetes/yum/repos/kubernetes-el7-x86_64/

### 创建group仓库
将上边创建的几个库聚合成一个;创建完成后，复制显示的yum源url

### 创建repo文件
拷贝阿里源的几个repo文件，合并、修改
```bash
NEXUS_YUM_REPO='http://hub.maleilearn.xyz:8081/repository/yum-repo/'

cat > /etc/yum.repos.d/custom.repo << EOF
[base]
name=CentOS-\$releasever - Base 
failovermethod=priority
baseurl=$NEXUS_YUM_REPO/\$releasever/os/\$basearch/
gpgcheck=1
gpgkey=$NEXUS_YUM_REPO/RPM-GPG-KEY-CentOS-7
 
#released updates 
[updates]
name=CentOS-\$releasever - Updates
failovermethod=priority
baseurl=$NEXUS_YUM_REPO/\$releasever/updates/\$basearch/
gpgcheck=1
gpgkey=$NEXUS_YUM_REPO/RPM-GPG-KEY-CentOS-7
 
#additional packages that may be useful
[extras]
name=CentOS-\$releasever - Extras 
failovermethod=priority
baseurl=$NEXUS_YUM_REPO/\$releasever/extras/\$basearch/
gpgcheck=1
gpgkey=$NEXUS_YUM_REPO/RPM-GPG-KEY-CentOS-7
 
#additional packages that extend functionality of existing packages
[centosplus]
name=CentOS-\$releasever - Plus 
failovermethod=priority
baseurl=$NEXUS_YUM_REPO/\$releasever/centosplus/\$basearch/
gpgcheck=1
enabled=0
gpgkey=$NEXUS_YUM_REPO/RPM-GPG-KEY-CentOS-7
 
#contrib - packages by Centos Users
[contrib]
name=CentOS-\$releasever - Contrib 
failovermethod=priority
baseurl=$NEXUS_YUM_REPO/\$releasever/contrib/\$basearch/
gpgcheck=1
enabled=0
gpgkey=$NEXUS_YUM_REPO/RPM-GPG-KEY-CentOS-7
[epel]
name=epel 7 - \$basearch
baseurl=$NEXUS_YUM_REPO/7/\$basearch/
failovermethod=priority
enabled=1
gpgcheck=0
 
[docker-ce]
name=Docker-CE Repository
baseurl=$NEXUS_YUM_REPO/7/\$basearch/stable
enabled=1
gpgcheck=0
keepcache=1
[k8s]
name=K8S Repository
baseurl=$NEXUS_YUM_REPO/
enabled=1
gpgcheck=0
EOF

yum clean all
yum makecache
```


## 5. 创建docker镜像仓库

### 创建host仓库
允许redeploy
允许匿名pull
http端口10080

### 创建proxy仓库  根据提示信息里写
https://registry-1.docker.io
Use Docker Hub


### 创建group仓库
端口80
允许匿名pull
将host和proxy仓库聚合

### 权限
security -> realms
启用docker realm

### 配置daemon.json
```bash
cat > /etc/docker/daemon.json << EOF
{
    "exec-opts": [
        "native.cgroupdriver=systemd"
    ],
    "insecure-registries": [
        "hub.maleilearn.xyz:80",
        "hub.maleilearn.xyz:10080"
    ],
    "log-driver": "json-file",
    "log-opts": {
        "max-size": "100m"
    },
    "registry-mirrors": [
        "https://6569wjp9.mirror.aliyuncs.com",
        "http://f1361db2.m.daocloud.io"
    ],
    "storage-driver": "overlay2"
}
EOF

systemctl daemon-reload
systemctl restart docker
```
### pull验证
docker pull hub.maleilearn.xyz:80/nginx:1.21.6-alpine

如果成功，说明proxy生效--有时可能因为网络造成失败


### docker登录 & push验证
免费版只能通过host端口push镜像，不能通过group端口

登录
docker login hub.maleilearn.xyz:10080

修改某镜像的tag
docker tag hub.maleilearn.xyz:80/nginx:1.21.6-alpine hub.maleilearn.xyz:10080/nginx:1.21.6-alpine

push上去
docker push hub.maleilearn.xyz:10080/nginx:1.21.6-alpine
