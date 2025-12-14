#!/bin/bash
lastb -n 1000 |egrep -o '[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+'|sort |uniq  |grep -v 183.199.255.128 |xargs /root/workspace/iptables_set/iptables_drop_ip.sh
