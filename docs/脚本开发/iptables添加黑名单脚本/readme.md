# 禁止某些国家的ip访问

iptables-save > backup.txt

iptables -P INPUT ACCEPT

iptables -F

#创建集合
ipset -N xxx hash:net

#从ipdeny.com下载各个国家的ip集合
比如 jp.zone


ipset -N jp hash:net

#将ip添加到集合
for a in $(cat jp.zone);do ipset -A jp $a;done

#设置黑名单
iptables -A INPUT -m set --match-set jp -j DROP

参考脚本

提前下载所有国家ip集合，解压到zone文件夹
创建 ccodes.list 文件，写上想要屏蔽的国家的简称，一行一个

```bash
COUNTRYCODE="ccodes.list"

function ipset_setup()
{
    while read CODE
    do
        ipset create $CODE-set hash:net
        for IP in $(cat zone/$CODE.zone)
            do
                ipset add $CODE-set $IP
            done
        iptables -A INPUT -m set --match-set $CODE-set src -j DROP
    done < $COUNTRYCODE
    exit 0
}

ipset_setup

```
