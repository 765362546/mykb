# 目的

同步各个环境得gitlab仓库，在整个使用规范中必须确保外高桥是唯一变更数据源（原则上不允许在其他环境变更仓库，如果发送必须第一时间反向入库同步到外高桥）


# 前提

变更前请确认一下几点：

1. 各个环境工具版本一致
2. 截至到当前操作，是否有新增加仓库,如果有需要更新到
3. 截至到当前操作，是否存在没有反向入库的仓库

# 一、确认仓库列表是否完整

了解仓库列表是否完整的途径：

1. 从陈慧处了解规划表检测和连通性的仓库是否需要更新
2. 从开发处了解是否有新加仓库名
3. 从上次变更的操作负责人处了解是否在变更时发生仓库更新

如果存在1中的情况，需要反向入库：

1. 获取最新代码，commit到外高桥对应仓库，更新flyway并在release-note中更新

如果存在2中的情况，需要联系环境配置管理员，拉取最新iris-ansible/tools/migrate/globals.yml

# 二、介质下载

# 三、介质传输

# 四、gitlab同步

1. 获取Access Tokens
    1. 登录gitlab网页，右上角下拉框，点击Settings；
    2. 点击左侧菜单栏Access Tokens；
    3. Name中输入自定义名称，Socpes中勾选api，点击Create personal access token。
    4. 复制新的access token，修改以下内容。
2. 确认并修改globals.yml配置
    1. 进入/data/iris-ansible/tools/migrate目录
```plain
cd /data/iris-ansible/tools/migrate
```
    2. 编辑该目录下的globals.yml配置文件
```plain
vi globals.yml
```
    3. 确认配置文件中的push中的ip、端口、账号密码信息和buffer_path的信息
    4. 修改配置文件中的access_token为第1步复制的新access token，并保存
```plain
按a进入编辑模式
修改access_token内容
按ESC退出编辑模式
按：wq，回车保存
```
3. 执行push的ansible脚本，更新gitlab仓库
```plain
ansible-playbook -e @globals.yml -e action="push" all.yml
```
4. 登录gitlab网页，检查对应仓库是否同步。
