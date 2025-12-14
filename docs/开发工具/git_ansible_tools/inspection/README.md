# 自动巡检脚本
简介：这个自动巡检脚本是用于检测集群中间件和微服务的部署情况。
方法：获取对应的端口的返回信息，对比返回信息来判断服务是否成功启动。
使用方法：

- 编辑 param.sh 脚本
- 启动 param.sh 脚本
- 在当前目录下生成输出文件夹，格式为 YY_MM_DD_hh_mm_ssv
- 输出文件夹下生成数据输出文件inspection.csv，其中存储了巡检结果

# `param.sh` 数据编写
## 主要数据编写
- 主要数据为：
  - host_array                执行主机ip  
  - component_addresses       组件ip地址  
  - micro_service_addresses   微服务ip地址  
  - disk_array                挂载目录    
  - 各类用户名密码  
  - 各类组件或服务的端口  
- 生成数据为：  
  - 用于访问各个组件与微服务的套接字  
- 编写规范
  - 执行主机ip，组件ip地址, 微服务ip地址  
    编写格式为
    ```
    host_array=('1.1.1.1' '1.1.1.2' '1.1.1.3')
    component_addresses=('1.1.1.4' '1.1.1.5' '1.1.1.6')
    micro_service_addresses=('1.1.1.1' '1.1.1.2' '1.1.1.3')
    ```
    以host_array为例，初始文档一般提供的是
    ```
    host_array=()
    ```
    须往其中填写ip地址，用单引号裹上，并中间隔个空格。
  - 挂载目录  
    编写格式为
    ```
    disk_array=('/test' '/' 'dev')
    ```
    须往其中填写需要检测的硬盘挂载位置，以某主机`df -h`输出为例
    ```
    文件系统                     容量   已用    可用    已用%           挂载点
    /dev/mapper/centos-root     20G   15G    4.7G     76%               /
    devtmpfs                    16G     0     16G      0%            /dev
    tmpfs                       16G  480K     16G      1%        /dev/shm
    tmpfs                       16G   34M     16G      1%            /run
    tmpfs                       16G     0     16G      0%   /sys/fs/cgroup
    ```
    须往其中填写文件系统的挂载点
  - 用户名和密码  
    略
  - 各个组件和服务的端口  
    这部分需要参考实际的部署文档，样例：  
    ```
    test_port: '0000'
    ```
    原始文件提供应为：
    ```
    test_port:
    ```
    须在其后填写端口
# 操作
#### 直接执行即可
  ```
  sh param.sh
  ```
  注：
- 需要到param.sh所在文件夹，在文件夹下执行`param.sh`脚本文件
- 不一定要用sh 
  ```
  source param.sh
  ./param.sh
  等shell脚本执行语句均可, 依实际环境决定
  ```
