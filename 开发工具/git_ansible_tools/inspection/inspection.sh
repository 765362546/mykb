#!/bin/bash

##############################################################################################################
#######################################        Parameter       ###############################################
##############################################################################################################
# inspect hosts array
#host_array=('192.168.129.11' '192.168.129.12' '192.168.129.13')
host_name=root
host_password=5aiup_1314
# inspect disk array
disk_array=('/' '/mnt' '/dev')
# inspect dir array

# mysql
#mysql_addresses=('192.168.129.28:3306' '192.168.129.29:3306' '192.168.129.30:3306')

mysql_name=root
mysql_pass=Accp1234
# redis
#redis_addresses=('192.168.129.28:6379' '192.168.129.28:7000' '192.168.129.29:6379' '192.168.129.29:7000' '192.168.129.30:6379' '192.168.129.30:7000')
redis_name=admin
redis_pass=admin
# rabbitmq
#rabbitmq_addresses=()
rabbitmq_name=null
rabbitmq_pass=null
# elasticsearch
#elasticsearch_addresses=('192.168.129.28:9200' '192.168.129.29:9200' '192.168.129.30:9200')
# gitlab
git_addresses=()
git_name=null
git_pass=null

# xxl-job-admin parameter
#xxl_job_admin_addresses=('192.168.129.11:8001' '192.168.129.12:8001' '192.168.129.13:8001')
xxl_job_admin_name=admin
xxl_job_admin_pass=123456
# ansible executor parameter
ansible_executor_addresses=('145.8.35.26:8081' '145.8.35.27:8081')

# server addresses for yl paltform
#eureka_addresses=('192.168.129.11:8761' '192.168.129.12:8761' '192.168.129.13:8761')
#config_addresses=('192.168.129.11:8888' '192.168.129.12:8888' '192.168.129:13:8888')
#zuul_addresses=('192.168.129.11:8080' '192.168.129.12:8080' '192.168.129.13:8080')
#application_management_addresses=('192.168.129.11:8103' '192.168.129.12:8103' '192.168.129.13:8103')
#dispatch_addresses=('192.168.129.11:8082' '192.168.129.12:8082' '192.168.129.13:8082')
#system_addresses=('192.168.129.11:8101' '192.168.129.12:8101' '192.168.129.13:8101')
#sso_addresses=('192.168.129.11:8102' '192.168.129.12:8102' '192.168.129.13:8102')
#workflow_definition_addresses=('192.168.129.11:8083' '192.168.129.12:8083' '192.168.129.13:8083')
#workflow_engine_addresses=('192.168.129.11:8084' '192.168.129.12:8084' '192.168.129.13:8084')

##############################################################################################################
#######################################        Init       ####################################################
##############################################################################################################

# 初始化巡检文件
theDate=$(date +%y_%m_%d_%H_%M_%S)
mkdir ${theDate}
rm -rf ./${theDate}/inspection.csv
echo "," >> ./${theDate}/inspection.csv
echo "," >> ./${theDate}/inspection.csv
echo inspect people,lijie >> ./${theDate}/inspection.csv
echo inspect time,${theDate} >> ./${theDate}/inspection.csv
echo "," >> ./${theDate}/inspection.csv
echo "," >> ./${theDate}/inspection.csv

##############################################################################################################
#######################################      System Inspect    ###############################################
##############################################################################################################

# 服务器cpu使用情况（load average）
function cpuUse(){ 
    echo "### STEP 1 ####：检查服务器cpu负载"

    echo "System CPU Use" >> ./${theDate}/inspection.csv
    echo "hostName,load average 1min,load average 5min,load average 15min" >> ./${theDate}/inspection.csv
    count=0
    for host in ${host_array[@]}
    do
        hostname=$(sshpass -p ${host_password} ssh ${host_name}@${host} hostname)
        # 获取服务器uptime输出信息
        uptime=$(sshpass -p ${host_password} ssh ${host_name}@${host} uptime)
        # 截取字符串，保留<load average:>右边字符
        # 17:15:34 up 38 days, 3:12, 0 users, load average: 0.00, 0.02, 0.05
        load_average=${uptime##*:}
        load_1=$(echo ${load_average} | cut -d ' ' -f 1)
        load_2=$(echo ${load_average} | cut -d ' ' -f 2)
        load_3=$(echo ${load_average} | cut -d ' ' -f 3)

        echo ${host}'_'${hostname},${load_1}${load_2}${load_3} >> ./${theDate}/inspection.csv

        let count++
    done

    echo "," >> ./${theDate}/inspection.csv
}

# 服务器memory使用情况
function ramyUse(){
    echo "### STEP 2 ####：检查服务器内存使用"

    echo "System RAM Use" >> ./${theDate}/inspection.csv
    echo "hostName,total,used,free,shared,buff,cache,available,swap_total,swap_used,swap_free" >> ./${theDate}/inspection.csv

    count=0
    for host in ${host_array[@]}
    do
        hostname=$(sshpass -p ${host_password} ssh ${host_name}@${host} hostname)
        # 获取服务器 free -h -w 输出信息
        meninfo=$(sshpass -p ${host_password} ssh ${host_name}@${host} 'free -h -w | sed -n '2p'')
        swapinfo=$(sshpass -p ${host_password} ssh ${host_name}@${host} 'free -h -w | sed -n '3p'')

        # 截取字符串，去除<Mem:>字段
        men=${meninfo##*:}
        men_total=$(echo ${men} | cut -d ' ' -f 1)
        men_used=$(echo ${men} | cut -d ' ' -f 2)
        men_free=$(echo ${men} | cut -d ' ' -f 3)
        men_shared=$(echo ${men} | cut -d ' ' -f 4)
        men_buff=$(echo ${men} | cut -d ' ' -f 5)
        men_cache=$(echo ${men} | cut -d ' ' -f 6)
        men_available=$(echo ${men} | cut -d ' ' -f 7)
        # 截取字符串，去除<Swap:>字段
        swap=${swapinfo##*:}
        swap_total=$(echo ${swap} | cut -d ' ' -f 1)
        swap_used=$(echo ${swap} | cut -d ' ' -f 1)
        swap_free=$(echo ${swap} | cut -d ' ' -f 1)

        echo ${host}'_'${hostname},${men_total},${men_used},${men_free},${men_shared},${men_buff},${men_cache},${men_available},${swap_total},${swap_used},${swap_free} >> ./${theDate}/inspection.csv
        let count++
    done

    echo "," >> ./${theDate}/inspection.csv
}

# 服务器disk使用情况

# /
# /mnt

function diskUse(){
    echo "### STEP 3 ####：检查服务器磁盘使用"

    echo "System Disk Use" >> ./${theDate}/inspection.csv
    echo "hostName,filesystem,type,size,used,avail,use%,mounted_on" >> ./${theDate}/inspection.csv

    # 需要巡检的磁盘分区
    # disk_array=('/' '/mnt')

    count=0
    for host in ${host_array[@]}
    do
        # 遍历目录数组
        for disk in ${disk_array[@]}
        do
            hostname=$(sshpass -p ${host_password} ssh ${host_name}@${host} hostname)
            # 获取目录使用信息
            diskinfo=$(sshpass -p ${host_password} ssh ${host_name}@${host} 'df -Th ' ${disk} '| sed -n '2p'')
            filesystem=$(echo ${diskinfo} | cut -d ' ' -f 1)
            type=$(echo ${diskinfo} | cut -d ' ' -f 2)
            size=$(echo ${diskinfo} | cut -d ' ' -f 3)
            used=$(echo ${diskinfo} | cut -d ' ' -f 4)
            avail=$(echo ${diskinfo} | cut -d ' ' -f 5)
            use=$(echo ${diskinfo} | cut -d ' ' -f 6)
            mounted_on=$(echo ${diskinfo} | cut -d ' ' -f 7)

            echo ${host}'_'${hostname},${filesystem},${type},${size},${used},${avail},${use},${mounted_on} >> ./${theDate}/inspection.csv
        done
        echo "," >> ./${theDate}/inspection.csv
        let count++
    done

    echo "," >> ./${theDate}/inspection.csv
}

# 服务器指定目录使用情况
function dirUse(){
    echo "### STEP 4 ####：检查服务器指定目录使用大小"

    echo "System Dir Use" >> ./${theDate}/inspection.csv
    echo "hostName,/var/log,/tmp" >> ./${theDate}/inspection.csv

    count=0
    for host in ${host_array[@]}
    do
        hostname=$(sshpass -p ${host_password} ssh ${host_name}@${host} hostname)
        # 目录使用情况
        logdir=$(sshpass -p ${host_password} ssh ${host_name}@${host} du -sh /var/log | awk '{print $1}')
        tmpdir=$(sshpass -p ${host_password} ssh ${host_name}@${host} du -sh /tmp | awk '{print $1}')

        echo ${host}'_'${hostname},${logdir},${tmpdir} >> ./${theDate}/inspection.csv
        let count++
    done

    echo "," >> ./${theDate}/inspection.csv
}


# 服务器newwork连接情况

# LISTEN：      侦听来自远方的TCP端口的连接请求
# SYN-SENT：    再发送连接请求后等待匹配的连接请求
# SYN-RECEIVED：再收到和发送一个连接请求后等待对方对连接请求的确认
# ESTABLISHED： 代表一个打开的连接
# FIN-WAIT-1：  等待远程TCP连接中断请求，或先前的连接中断请求的确认
# FIN-WAIT-2：  从远程TCP等待连接中断请求
# CLOSE-WAIT：  等待从本地用户发来的连接中断请求
# CLOSING：     等待远程TCP对连接中断的确认
# LAST-ACK：    等待原来的发向远程TCP的连接中断请求的确认
# TIME-WAIT：   等待足够的时间以确保远程TCP接收到连接中断请求的确认
# CLOSED：      没有任何连接状态
function networkUse(){
    echo "### STEP 5 ####：检查服务器网络连接"

    echo "System Network Use" >> ./${theDate}/inspection.csv
    echo "hostName,UDP Connections,TCP LISTEN Connections,TCP ESTABLISHED Connections,TCP CLOSE_WAIT Connections" >> ./${theDate}/inspection.csv

    count=0
    for host in ${host_array[@]}
    do
        hostname=$(sshpass -p ${host_password} ssh ${host_name}@${host} hostname)
        udpinfo=$(sshpass -p ${host_password} ssh ${host_name}@${host} 'netstat -na | grep udp | wc -l')
        tcplisteninfo=$(sshpass -p ${host_password} ssh ${host_name}@${host} 'netstat -na | grep tcp | grep LISTEN | wc -l')
        tcpestablishedinfo=$(sshpass -p ${host_password} ssh ${host_name}@${host} 'netstat -na | grep tcp | grep ESTABLISHED | wc -l')
        tcpclosewaitinfo=$(sshpass -p ${host_password} ssh ${host_name}@${host} 'netstat -na | grep tcp | grep CLOSE_WAIT | wc -l')

        echo ${host}'_'${hostname},${udpinfo},${tcplisteninfo},${tcpestablishedinfo},${tcpclosewaitinfo} >> ./${theDate}/inspection.csv
        let count++
    done

    echo "," >> ./${theDate}/inspection.csv
}

##############################################################################################################
#######################################      Infrastructure Server Inspect    ################################
##############################################################################################################

# 检查mysql服务状态
function mysqlUse(){
    echo "### STEP 1 ####：inspect mysql server"

    echo "Mysql Use" >> ./${theDate}/inspection.csv

    echo "," >> ./${theDate}/inspection.csv
}

# 检查redis服务状态
function redisUse(){
    echo "### STEP 2 ####：inspect redis server"

    echo "Redis Use" >> ./${theDate}/inspection.csv
    # 集群状态
    chost=$(printf ${reids_addresses[1]} | cut -d ':' -f 1)
    cport=$(printf ${reids_addresses[1]} | cut -d ':' -f 2)
    state=$(echo 'cluster info' | nc ${chost} ${cport} | grep cluster_state | cut -d ':' -f 2)
    size=$(echo 'cluster info' | nc ${chost} ${cport} | grep cluster_size | cut -d ':' -f 2)

    echo "Cluster Host,${reids_addresses[1]}" >> ./${theDate}/inspection.csv
    echo "Cluster State,${state}" >> ./${theDate}/inspection.csv
    echo "Cluster Size,${size}" >> ./${theDate}/inspection.csv
    echo "," >> ./${theDate}/inspection.csv

    # 节点状态
    echo "Host,Status,Role,process_id,uptime_in_days,connected_clients,blocked_clients,connected_slaves,slave0,cluster_enabled" >> ./${theDate}/inspection.csv

    count=0
    for reids_address in ${reids_addresses[@]}
    do
        host=$(printf ${reids_address} | cut -d ':' -f 1)
        port=$(printf ${reids_address} | cut -d ':' -f 2)

        status=$(echo PING | nc ${host} ${port})
        # echo INFO | nc ${host} ${port} > ./${theDate}/redis.info

        # role=$(cat ./${theDate}/redis.info | grep role | cut -d ':' -f 2 )
        # process_id=$(cat ./${theDate}/redis.info | grep process_id | cut -d ':' -f 2)
        # uptime_in_days=$(cat ./${theDate}/redis.info| grep uptime_in_days | cut -d ':' -f 2)
        # connected_clients=$(cat ./${theDate}/redis.info | grep connected_clients | cut -d ':' -f 2)
        # blocked_clients=$(cat ./${theDate}/redis.info | grep blocked_clients | cut -d ':' -f 2)
        # connected_slaves=$(cat ./${theDate}/redis.info | grep connected_slaves | cut -d ':' -f 2)
        # slave0=$(cat ./${theDate}/redis.info | grep slave0 | cut -d ':' -f 2)
        # cluster_enabled=$(cat ./${theDate}/redis.info | grep cluster_enabled | cut -d ':' -f 2)
        
        echo ${host}'_'${port},${status} >> ./${theDate}/inspection.csv
        let count++
    done

    echo "," >> ./${theDate}/inspection.csv
}

# 检查rabbitmq服务状态
function rabbitmqUse(){
    echo "### STEP 3 ####：inspect rabbitmq server"

    echo "Rabbitmq Use" >> ./${theDate}/inspection.csv

    echo "," >> ./${theDate}/inspection.csv
}

# 检查elasticsearch服务状态
function elasticsearchUse(){
    echo "### STEP 4 ####：inspect elasticsearch server"

    echo "Elasticsearch Use" >> ./${theDate}/inspection.csv
    
    # 获取集群状态
    clusterresponseinfo=$(curl "http://${elasticsearch_addresses[1]}/_cluster/health")
    # 截取集群名称，集群状态，节点数
    cluster_name=$(echo ${clusterresponseinfo} | sed 's/[" {}]//g' | cut -d ',' -f 1 | cut -d ':' -f 2)
    status=$(echo ${clusterresponseinfo} | sed 's/[" {}]//g' | cut -d ',' -f 2 | cut -d ':' -f 2)
    number_of_nodes=$(echo ${clusterresponseinfo} | sed 's/[" {}]//g' | cut -d ',' -f 4 | cut -d ':' -f 2)
    number_of_data_nodes=$(echo ${clusterresponseinfo} | sed 's/[" {}]//g' | cut -d ',' -f 5 | cut -d ':' -f 2)
    
    echo "Cluster Host,${elasticsearch_addresses[1]}" >> ./${theDate}/inspection.csv
    echo "Cluster Name,${cluster_name}" >> ./${theDate}/inspection.csv
    echo "Cluster Status,${status}" >> ./${theDate}/inspection.csv
    echo "Number Of Nodes,${number_of_nodes}" >> ./${theDate}/inspection.csv
    echo "Number Of Data Nodes,${number_of_data_nodes}" >> ./${theDate}/inspection.csv
    echo "," >> ./${theDate}/inspection.csv

    # 遍历获取集群节点状态
    echo "Node Host,Node Status" >> ./${theDate}/inspection.csv
    count=0
    for elasticsearch_address in ${elasticsearch_addresses[@]}
    do
        responseinfo=$(curl "http://${elasticsearch_address}/_cluster/health") 
        nodestatus=$(echo ${responseinfo} | sed 's/[" {}]//g' | cut -d ',' -f 2 | cut -d ':' -f 2)
        echo ${elasticsearch_address},${nodestatus} >> ./${theDate}/inspection.csv
        let count++
    done
    echo "," >> ./${theDate}/inspection.csv
}

# 检查gitlab服务状态
function gitlabUse(){
    echo "### STEP 5 ####：inspect gitlab server"

    echo "Gitlab Use" >> ./${theDate}/inspection.csv

    echo "," >> ./${theDate}/inspection.csv
}

##############################################################################################################
#######################################      YL Platform Inspect    ##########################################
##############################################################################################################

# xxl-job-admin 服务状态
function xxlJobAdminUse(){
    echo "### STEP 1 ####：inspect xxl-job-admin server"

    echo "Xxl Job Admin Use" >> ./${theDate}/inspection.csv
    echo "Server Address,Request Address,Response Code,Whether To Start,Whether To Available" >> ./${theDate}/inspection.csv

    count=0
    for xxl_job_admin_address in ${xxl_job_admin_addresses[@]}
    do
        # 服务访问
        responseinfo=$(curl -I "http://${xxl_job_admin_address}/xxl-job-admin/toLogin" | sed -n '1p')
        responsecode=$(echo ${responseinfo} | cut -d ' ' -f 2)
        if [[ "${responsecode}" == "200" ]]; then
            start=Enable
        else
            start=Disable
        fi
        
        # 登录测试
        loginfo=$(curl -d "userName=${xxl_job_admin_name}&password=${xxl_job_admin_pass}" "http://${xxl_job_admin_address}/xxl-job-admin/login")
        logcode=$(echo ${loginfo} | cut -d ',' -f 1 | cut -d ':' -f 2)
        if [[ "${responsecode}" == "200" ]]; then
            available=Active
        else
            available=Inactive
        fi
       
        echo ${xxl_job_admin_address},'http://'${xxl_job_admin_address}/'xxl-job-admin/toLogin',${responseinfo},'http://'${xxl_job_admin_address}'/xxl-job-admin/login',${logcode},${start},${available} >> ./${theDate}/inspection.csv
        let count++
    done

    echo "," >> ./${theDate}/inspection.csv
}

# ansible-executor 服务状态
function ansibleExecutorUse(){
    echo "### STEP 2 ####：inspect ansible-executor server"

    echo "Ansible Executor Use" >> ./${theDate}/inspection.csv
    echo "Server Address,Request Address,Response Code,Whether To Start,Whether To Available" >> ./${theDate}/inspection.csv

    count=0
    for ansible_executor_address in ${ansible_executor_addresses[@]}
    do
        # 获取服务状态信息（json格式）
        responseinfo=$(curl "http://${ansible_executor_address}/actuator/health")
        responsecode=$(curl -I "http://${ansible_executor_address}/actuator/health" | sed -n '1p' | cut -d ' ' -f 2 )
        if [[ "${responsecode}" == "200" ]]; then
            start=Enable
        else
            start=Disable
        fi

        # 格式化响应数据，去除双引号，花括号
        format=$(echo ${responseinfo} | sed 's/[" {}]//g' | cut -d ',' -f 1 | cut -d ':' -f 2)

        if [[ -n "${format}" && "${format}" == "UP" ]]; then
            available=Active
        else
            available=Inactive
        fi

        echo ${ansible_executor_address},'http://'${ansible_executor_address}'/actuator/health',${responsecode},${start},${available} >> ./${theDate}/inspection.csv
        let count++
    done

    echo "," >> ./${theDate}/inspection.csv

}


# eureka 服务状态
function eurekaUse(){
    echo "### STEP 3 ####：inspect eureka server"

    echo "Eureka Use" >> ./${theDate}/inspection.csv
    echo "Server Address,Request Address,Response Code,Whether To Start,Whether To Available" >> ./${theDate}/inspection.csv

    count=0
    for eureka_address in ${eureka_addresses[@]}
    do
        # 获取服务状态信息（json格式）
        responseinfo=$(curl "http://${eureka_address}/actuator/health")
        responsecode=$(curl -I "http://${eureka_address}/actuator/health" | sed -n '1p' | cut -d ' ' -f 2 )
        if [[ "${responsecode}" == "200" ]]; then
            start=Enable
        else
            start=Disable
        fi

        # 格式化响应数据，去除双引号，花括号
        format=$(echo ${responseinfo} | sed 's/[" {}]//g' | cut -d ',' -f 1 | cut -d ':' -f 2)

        if [[ -n "${format}" && "${format}" == "UP" ]]; then
            available=Active
        else
            available=Inactive
        fi

        echo ${eureka_address},'http://'${eureka_address}'/actuator/health',${responsecode},${start},${available} >> ./${theDate}/inspection.csv
        let count++
    done

    echo "," >> ./${theDate}/inspection.csv
}

# config-server 服务状态
function configServerUse(){
    echo "### STEP 4 ####：inspect config server"

    echo "Config Server Use" >> ./${theDate}/inspection.csv
    echo "Server Address,Request Address,Response Code,Whether To Start,Whether To Available" >> ./${theDate}/inspection.csv

    count=0
    for config_address in ${config_addresses[@]}
    do
        # 获取服务状态信息（json格式）
        responseinfo=$(curl "http://${config_address}/actuator/health")
        responsecode=$(curl -I "http://${config_address}/actuator/health" | sed -n '1p' | cut -d ' ' -f 2 )
        if [[ "${responsecode}" == "200" ]]; then
            start=Enable
        else
            start=Disable
        fi

        # 格式化响应数据，去除双引号，花括号
        format=$(echo ${responseinfo} | sed 's/[" {}]//g' | cut -d ',' -f 1 | cut -d ':' -f 2)

        if [[ -n "${format}" && "${format}" == "UP" ]]; then
            available=Active
        else
            available=Inactive
        fi

        echo ${config_address},'http://'${config_address}'/actuator/health',${responsecode},${start},${available} >> ./${theDate}/inspection.csv
        let count++
    done

    echo "," >> ./${theDate}/inspection.csv
}

# zuul 服务状态
function zuulUse(){
    echo "### STEP 5 ####：inspect zuul server"

    echo "Zuul Server Use" >> ./${theDate}/inspection.csv
    echo "Server Address,Request Address,Response Code,Whether To Start,Whether To Available" >> ./${theDate}/inspection.csv

    count=0
    for zuul_address in ${zuul_addresses[@]}
    do
        # 获取服务状态信息（json格式）
        responseinfo=$(curl "http://${zuul_address}/actuator/health")
        responsecode=$(curl -I "http://${zuul_address}/actuator/health" | sed -n '1p' | cut -d ' ' -f 2 )
        if [[ "${responsecode}" == "200" ]]; then
            start=Enable
        else
            start=Disable
        fi

        # 格式化响应数据，去除双引号，花括号
        format=$(echo ${responseinfo} | sed 's/[" {}]//g' | cut -d ',' -f 1 | cut -d ':' -f 2)

        if [[ -n "${format}" && "${format}" == "UP" ]]; then
            available=Active
        else
            available=Inactive
        fi

        echo ${zuul_address},'http://'${zuul_address}'/actuator/health',${responsecode},${start},${available} >> ./${theDate}/inspection.csv
        let count++
    done

    echo "," >> ./${theDate}/inspection.csv
}

# application-management-server 服务状态
function applicationManagementUse(){
    echo "### STEP 6 ####：inspect application-managemnet server"

    echo "Application Management Server Use" >> ./${theDate}/inspection.csv
    echo "Server Address,Request Address,Response Code,Whether To Start,Whether To Available" >> ./${theDate}/inspection.csv

    count=0
    for application_management_address in ${application_management_addresses[@]}
    do
        # 获取服务状态信息（json格式）
        responseinfo=$(curl "http://${application_management_address}/actuator/health")
        responsecode=$(curl -I "http://${application_management_address}/actuator/health" | sed -n '1p' | cut -d ' ' -f 2 )
        if [[ "${responsecode}" == "200" ]]; then
            start=Enable
        else
            start=Disable
        fi

        # 格式化响应数据，去除双引号，花括号
        format=$(echo ${responseinfo} | sed 's/[" {}]//g' | cut -d ',' -f 1 | cut -d ':' -f 2)

        if [[ -n "${format}" && "${format}" == "UP" ]]; then
            available=Active
        else
            available=Inactive
        fi

        echo ${application_management_address},'http://'${application_management_address}'/actuator/health',${responsecode},${start},${available} >> ./${theDate}/inspection.csv
        let count++
    done

    echo "," >> ./${theDate}/inspection.csv
}

# dispatch-server 服务状态
function dispatchUse(){
    echo "### STEP 7 ####：inspect dispatch server"

    echo "Dispatch Server Use" >> ./${theDate}/inspection.csv
    echo "Server Address,Request Address,Response Code,Whether To Start,Whether To Available" >> ./${theDate}/inspection.csv

    count=0
    for dispatch_address in ${dispatch_addresses[@]}
    do
        # 获取服务状态信息（json格式）
        responseinfo=$(curl "http://${dispatch_address}/actuator/health")
        responsecode=$(curl -I "http://${dispatch_address}/actuator/health" | sed -n '1p' | cut -d ' ' -f 2 )
        if [[ "${responsecode}" == "200" ]]; then
            start=Enable
        else
            start=Disable
        fi

        # 格式化响应数据，去除双引号，花括号
        format=$(echo ${responseinfo} | sed 's/[" {}]//g' | cut -d ',' -f 1 | cut -d ':' -f 2)

        if [[ -n "${format}" && "${format}" == "UP" ]]; then
            available=Active
        else
            available=Inactive
        fi

        echo ${dispatch_address},'http://'${dispatch_address}'/actuator/health',${responsecode},${start},${available} >> ./${theDate}/inspection.csv
        let count++
    done

    echo "," >> ./${theDate}/inspection.csv
}

# system-server 服务状态
function systemUse(){
    echo "### STEP 8 ####：inspect system server"

    echo "System Server Use" >> ./${theDate}/inspection.csv
    echo "Server Address,Request Address,Response Code,Whether To Start,Whether To Available" >> ./${theDate}/inspection.csv

    count=0
    for system_address in ${system_addresses[@]}
    do
        # 获取服务状态信息（json格式）
        responseinfo=$(curl "http://${system_address}/actuator/health")
        responsecode=$(curl -I "http://${system_address}/actuator/health" | sed -n '1p' | cut -d ' ' -f 2 )
        if [[ "${responsecode}" == "200" ]]; then
            start=Enable
        else
            start=Disable
        fi

        # 格式化响应数据，去除双引号，花括号
        format=$(echo ${responseinfo} | sed 's/[" {}]//g' | cut -d ',' -f 1 | cut -d ':' -f 2)

        if [[ -n "${format}" && "${format}" == "UP" ]]; then
            available=Active
        else
            available=Inactive
        fi

        echo ${system_address},'http://'${system_address}'/actuator/health',${responsecode},${start},${available} >> ./${theDate}/inspection.csv
        let count++
    done

    echo "," >> ./${theDate}/inspection.csv
}

# sso-server 服务状态
function ssoUse(){
    echo "### STEP 9 ####：inspect sso server"

    echo "Sso Server Use" >> ./${theDate}/inspection.csv
    echo "Server Address,Request Address,Response Code,Whether To Start,Whether To Available" >> ./${theDate}/inspection.csv

    count=0
    for sso_address in ${sso_addresses[@]}
    do
        # 获取服务状态信息（json格式）
        responseinfo=$(curl "http://${sso_address}/actuator/health")
        responsecode=$(curl -I "http://${sso_address}/actuator/health" | sed -n '1p' | cut -d ' ' -f 2 )
        if [[ "${responsecode}" == "200" ]]; then
            start=Enable
        else
            start=Disable
        fi

        # 格式化响应数据，去除双引号，花括号
        format=$(echo ${responseinfo} | sed 's/[" {}]//g' | cut -d ',' -f 1 | cut -d ':' -f 2)

        if [[ -n "${format}" && "${format}" == "UP" ]]; then
            available=Active
        else
            available=Inactive
        fi

        echo ${sso_address},'http://'${sso_address}'/actuator/health',${responsecode},${start},${available} >> ./${theDate}/inspection.csv
        let count++
    done

    echo "," >> ./${theDate}/inspection.csv
}

# workflow-definition-server 服务状态
function workflowDefinitionUse(){
    echo "### STEP 10 ####：inspect workflow-definition server"

    echo "Workflow Definition Server Use" >> ./${theDate}/inspection.csv
    echo "Server Address,Request Address,Response Code,Whether To Start,Whether To Available" >> ./${theDate}/inspection.csv

    count=0
    for workflow_definition_address in ${workflow_definition_addresses[@]}
    do
        # 获取服务状态信息（json格式）
        responseinfo=$(curl "http://${workflow_definition_address}/actuator/health")
        responsecode=$(curl -I "http://${workflow_definition_address}/actuator/health" | sed -n '1p' | cut -d ' ' -f 2 )
        if [[ "${responsecode}" == "200" ]]; then
            start=Enable
        else
            start=Disable
        fi

        # 格式化响应数据，去除双引号，花括号
        format=$(echo ${responseinfo} | sed 's/[" {}]//g' | cut -d ',' -f 1 | cut -d ':' -f 2)

        if [[ -n "${format}" && "${format}" == "UP" ]]; then
            available=Active
        else
            available=Inactive
        fi

        echo ${workflow_definition_address},'http://'${workflow_definition_address}'/actuator/health',${responsecode},${start},${available} >> ./${theDate}/inspection.csv
        let count++
    done

    echo "," >> ./${theDate}/inspection.csv
}

# workflow-engine-server 服务状态
function workflowEngineUse(){
    echo "### STEP 11 ####：inspect workflow-engine server"

    echo "Workflow Engine Server Use" >> ./${theDate}/inspection.csv
    echo "Server Address,Request Address,Response Code,Whether To Start,Whether To Available" >> ./${theDate}/inspection.csv

    count=0
    for workflow_engine_address in ${workflow_engine_addresses[@]}
    do
        # 获取服务状态信息（json格式）
        responseinfo=$(curl "http://${workflow_engine_address}/actuator/health")
        responsecode=$(curl -I "http://${workflow_engine_address}/actuator/health" | sed -n '1p' | cut -d ' ' -f 2 )
        if [[ "${responsecode}" == "200" ]]; then
            start=Enable
        else
            start=Disable
        fi

        # 格式化响应数据，去除双引号，花括号
        format=$(echo ${responseinfo} | sed 's/[" {}]//g' | cut -d ',' -f 1 | cut -d ':' -f 2)

        if [[ -n "${format}" && "${format}" == "UP" ]]; then
            available=Active
        else
            available=Inactive
        fi

        echo ${workflow_engine_address},'http://'${workflow_engine_address}'/actuator/health',${responsecode},${start},${available} >> ./${theDate}/inspection.csv
        let count++
    done

    echo "," >> ./${theDate}/inspection.csv
}


##############################################################################################################
#######################################      Transfer    #####################################################
##############################################################################################################

# 系统巡检
function systemInspect(){

    echo "################################################################################"
    echo "### TASK 1 ####：inspect yl platform service"
    echo "################################################################################"

    cpuUse
    ramyUse
    diskUse
    dirUse
    networkUse
}

# 基础设施服务巡检
function infrastructureServiceInspect(){

    echo "################################################################################"
    echo "### TASK 2 ####：inspect infrastructure service"
    echo "################################################################################"

    mysqlUse
    redisUse
    rabbitmqUse
    elasticsearchUse
    gitlabUse
}

# yl平台服务巡检
function ylServiceInspect(){

    echo "################################################################################"
    echo "### TASK 3 ####：inspect yl platform service"
    echo "################################################################################"

    xxlJobAdminUse
    ansibleExecutorUse
    eurekaUse
    configServerUse
    zuulUse
    applicationManagementUse
    dispatchUse
    systemUse
    ssoUse
    workflowDefinitionUse
    workflowEngineUse
}


##############################################################################################################

# main
echo $elasticsearch_addresses
systemInspect
infrastructureServiceInspect
ylServiceInspect
