# openstack配置vip和浮动ip\n\nopenstack中使用keepalived，vip ping不通

登录ict-iaas界面

网络--网络--点开自己用的网络--端口  

创建端口 ---- 不跟任何设备绑定  这个ip就作为vip使用，在这里创建好之后，就不会被其他设备占用了

然后，在端口 找到需要配置vip的几个地址，点开  可用地址对  将vip添加进去即可

然后在分配浮动ip


实际上是调用的 neutron命令


手动命令行处理

```
source admin-openrc.sh

#先界面上创建端口，不绑定设备，作为vip使用，这里创建，防止被其他设备占用，也可以命令行创建
neutron port-create --fix-ip ip_address=xxx

#查询所有
neutron port-list

找到需要绑定vip的几个地址
通过 neutron port-show  <id> 查看详细新

通过
neutron port-update <查到的id> --allowed_address_pairs list=true type=dict mac_address=<查到的那台的mac地址>,ip_address=<vip地址> 

几台都执行一下
```
