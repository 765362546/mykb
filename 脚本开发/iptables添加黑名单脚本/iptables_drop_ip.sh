#!/bin/bash
if [ $# -lt 1 ];then
   echo "Usage: $0 需要drop的ip 可以多个"
   exit 0
fi

query(){
echo '从lastb中过滤登录失败的ip;注意，有可能包含你自己登录失败ip，别把自己也给禁了'
#lastb -n 50
/bin/lastb -n 50 |egrep -o '[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+'|sort |uniq  |grep -v 183.199.255.128
}

drop(){
for BADIP in ${@};do

   if /sbin/iptables -nL |grep $BADIP &> /dev/null ;then
       echo "$BADIP 已添加"
   else
       /sbin/iptables -I INPUT -s $BADIP -p tcp  -j DROP   
       /sbin/iptables -I OUTPUT -d $BADIP -p tcp  -j DROP
       /sbin/iptables -nL |grep $BADIP &>/dev/null && echo "$BADIP 添加成功" || echo "$BADIP 添加失败!!"
   fi
done
}
drop ${@}
#query
