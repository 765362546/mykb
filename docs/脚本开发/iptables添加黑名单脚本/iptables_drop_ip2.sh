#!/bin/bash
if [ $# -lt 1 ];then
   echo "Usage: $0 需要drop的ip 可以多个"
   exit 0
fi

# 创建黑名单集合
# ipset create black-set hash:ip
# 黑名单集合iptables规则
# iptables -A INPUT -m set --match-set black-set src -j DROP

drop(){
for BADIP in ${@};do
 echo -n "$BADIP "
 /usr/sbin/ipset add black-set $BADIP
done
}
drop ${@}
#query
