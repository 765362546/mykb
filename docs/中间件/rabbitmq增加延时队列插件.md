# rabbitmq增加延时队列插件\n\nrabbitmq增加延时队列插件

https://rabbitmq.com/plugins.html#overview

https://github.com/rabbitmq/rabbitmq-delayed-message-exchange/releases

根据rabbitmq版本下载相应插件版本

查看插件
rabbitmq-plugins list

查看插件目录
rabbitmq-plugins directories -s

将插件文件拷贝到插件目录
如： cp /DRPNFS/rabbitmq_delayed_message_exchange-3.8.0.ez /usr/lib/rabbitmq/lib/rabbitmq_server-3.7.17/plugins/

然后查看
rabbitmq-plugins list

启用
rabbitmq-plugins enable rabbitmq_delayed_message_exchange

再次查看，略

检查：
登录15672管理页面

exchanges  -> Add a new exchange
type 看看有没有x-delayed-message

-------------
注意： rabbitmq必须全是disk节点，不能用ram节点，否则会安装失败
切换方法
rabbitmqctl stop_app
rabbitmqctl change_cluster_node_type disk
rabbitmqtl start_app
