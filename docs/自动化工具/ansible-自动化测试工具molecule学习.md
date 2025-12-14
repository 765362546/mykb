# ansible 自动化测试工具molecule学习\n\n
## 参考链接
- 官网 https://molecule.readthedocs.io/en/latest/
- 腾讯demo https://cloud.tencent.com/developer/article/1183439
- 汉化文档 https://www.osgeo.cn/molecule/
- 文档下载 https://readthedocs.org/projects/molecule/downloads/
- python安装包镜像站 https://registry.npmmirror.com/binary.html?path=python/

## 概述
    molecule 用于自动化测试ansible role  
    可以根据配置自动创建/销毁目标主机，进行执行；也包含语法检查、幂等性验证、断言等等--基于docker容器; 也可以使用已有的资源，但是没有用docker灵活  


## 安装

    安装方式，大体可以分为两种，一种是在本机上通过pip安装，另外一种是使用打包好的docker镜像

    先试验基于pip的，为了便于隔离，使用pyenv创建虚拟环境，或者使用docker

    注意，使用pyenv创建的虚拟环境，如果安装molecule时报错，  ModuleNotFoundError: No module named '_ctypes'  
    需要安装 libffi-devel 包，然后 重新安装 这个版本的Python 重建虚机环境 ，然后在安装molecule

### pyenv 虚拟环境

- 安装pyenv 方法略
- 安装Python版本
    ```bash
    pyenv install 3.9.2
    # 下载很慢，几乎都会失败
    # 手动从镜像站下载
    mkdir ~/.pyenv/cache
    cd ~/.pyenv/cache/
    wget https://registry.npmmirror.com/-/binary/python/3.9.2/Python-3.9.2.tgz
    pyenv install 3.9.2
    # 创建虚拟环境
    pyenv virtualenv 3.9.2 py39

    ```
- pip镜像站配置
    ```bash

    mkdir ~/.pip
    echo '''
    [global]
    index-url = https://mirrors.aliyun.com/pypi/simple/

    [install]
    trusted-host=mirrors.aliyun.com

    ''' > ~/.pip/pip.conf

    ```

- 安装

    ```bash
    mkdir molecule_test
    cd molecule_test
    pyenv local py39

    #注意检查版本是否切换成功
    python --version

    pip install molecule[ansible,docker]
    ```

- 基于docker容器的(待验证)
  
    镜像 quay.io/ansible/toolset 
    github地址 https://github.com/ansible-community/toolset

    ```bash
    docker run -it --name molecule -v `pwd`:/src  -v /var/run/docker.sock:/var/run/docker.sock -w /src quay.io/ansible/toolset /bin/bash

    # 容器中 检查版本
    docker -v
    python -V
    ansible --version
    molecule --version

    # 然后进行role的开发、测试
    ```


## 使用（常用的几个)

- 创建角色
  ```bash
  #新角色
  molecule init role my-new-role --driver-name docker
  #对于已有角色添加molecule
  molecule init scenario -r my-role-name
  ```
- 常用测试命令  
  https://molecule.readthedocs.io/en/latest/usage.html
  ```bash
  #查看实例（目标主机?)
  molecule list
  #创建实例（docker容器)
  molecule create [-s 指定场景 默认default 即melocule目录下的default]
  #执行测试
  molecule converge
  #进入实例(进容器)
  molecule login
  #销毁实例
  molecule destroy

  # 语法检查
  molecule lint

  #完整测试
  molecule test

  # 重要 失败时不删实例，便于人工检查
  molecule test --destroy=never
 
  ```
## 配置
https://molecule.readthedocs.io/en/latest/configuration.html  

- 配置文件 molecule/default/molecule.yml   
default可以修改成其他，比如centos ubuntu

    molecule.yml 中，主要分为以下几个部分:  
    - prerun 预运行 
    - Variable Substitution 变量替换
    - dependency 依赖 支持galaxy (其他role) 和shell (自定义命令)
    - driver 支持docker和delegated (需要自己配置 即目标主机)
    - lint 各种语法检查，需要自己配置使用的检查组件
        ```bash
        lint: |
            set -e
            yamllint .
            ansible-lint
            flake8            
        ```
    - platforms 定义要测试的实例 以及 group关系
    - provisioner 管理实例的生命周期，比如create converge destroy等等，可以自定义
    - scenario 场景 默认default 即molecole目录下的default文件夹
    - state
    - verifier 验证 即验证ansible执行的结果是否符合预期 可以自己写脚本
  

## tips

https://www.osgeo.cn/molecule/examples.html 


```bash
molecule test --destroy=never 失败时不销毁 便于排查
```

使用具有systemd的容器  
```bash
platforms:
- name: instance
image: quay.io/centos/centos:stream8
command: /sbin/init
tmpfs:
- /run
- /tmp
volumes:
- /sys/fs/cgroup:/sys/fs/cgroup:ro
```
使用privileged mode
```bash
platforms:
  - name: instance
    image: quay.io/centos/centos:stream8
    command: /sbin/init
    privileged: True
```
