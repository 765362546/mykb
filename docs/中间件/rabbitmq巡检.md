# rabbitmq巡检\n\n参考 https://www.cnblogs.com/CloudMan6/p/6493847.html

参考  https://www.jianshu.com/p/6097dafe33a1

参考 https://my.oschina.net/u/2994136/blog/1523334


```
rabbitmqctl help -l

列出部分用到的
Quiet output mode is selected with the "-q" flag.  静默 
    
    list_users
    list_vhosts [<vhostinfoitem> ...]
    list_permissions [-p <vhostpath>]
    list_user_permissions <username>
    list_parameters [-p <vhostpath>]
    list_policies [-p <vhostpath>]
    list_queues [-p <vhostpath>] [<queueinfoitem> ...]
    list_exchanges [-p <vhostpath>] [<exchangeinfoitem> ...]
    list_bindings [-p <vhostpath>] [<bindinginfoitem> ...]
    list_connections [<connectioninfoitem> ...]
    list_channels [<channelinfoitem> ...]
    list_consumers [-p <vhostpath>]

----------
list_queues [-p <vhostpath>] [<queueinfoitem> ...]
<queueinfoitem> must be a member of the list [name, durable, auto_delete,
arguments, policy, pid, owner_pid, exclusive_consumer_pid,
exclusive_consumer_tag, messages_ready, messages_unacknowledged, messages,
consumers, consumer_utilisation, memory, slave_pids, synchronised_slave_pids,
status]


rabbitmqctl list_queues -q messages_ready 
rabbitmqctl list_queues -q messages_unacknowledged
rabbitmqctl list_channels -q messages_unacknowledged

rabbitmqctl list_queues -q messages_ready | awk '{sum+=$1}END{print sum}'
rabbitmqctl list_queues -q messages_unacknowledged | awk '{sum+=$1}END{print sum}'
rabbitmqctl list_channels -q messages_unacknowledged | awk '{sum+=$1}END{print sum}'


-----------------
unacknowledged   rabbitmq的消息确认机制，这个的值，是未收到确认的数量，一旦这个多了，就代表出问题了

rabbitmqctl list_queues -q messages_ready messages_unacknowledged|awk '{ready+=$1;unack+=$2}END{print ready,unack}'
```
