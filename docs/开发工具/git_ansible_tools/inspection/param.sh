#!/bin/bash

##########################################################################
############################ 需要输入的参数 ##############################
##########################################################################
host_array=('145.8.35.15' '145.8.35.16' '145.8.35.17' '145.8.35.18' '145.8.35.19' '145.8.35.20' '145.8.35.23' '145.8.35.24' '145.8.35.26' '145.8.35.27')
component_addresses=('145.8.35.18' '145.8.35.19' '145.8.35.20')
micro_service_addresses=('145.8.35.15' '145.8.35.16' '145.8.35.17')

host_name=root
host_password=Passw0rd!

disk_array=('/data')

mysql_name=root
mysql_pass=Accp1234

redis_name=admin
redis_pass=admin


rabbitmq_name=null
rabbitmq_pass=null

git_name=null
git_pass=null

xxl_job_admin_name=admin
xxl_job_admin_pass=123456

##########################################################################
########################### 能够自动生成的参数 ###########################
##########################################################################

mysql_addresses=()
mysql_port='3306'

redis_addresses=()
redis_port='6379'

rabbitmq_addresses=()
rabbitmq_port=

git_addresses=()
git_port=

xxl_job_admin_addresses=()
xxl_job_admin_port=

ansible_executor_addresses=()
ansible_executor_port=

eureka_addresses=()
eureka_port=

config_addresses=()
config_port=

zuul_addresses=()
zuul_port=

application_management_addresses=()
application_management_port=

dispatch_addresses=()
dispatch_port=

system_addresses=()
system_port=

sso_addresses=()
sso_port=

workflow_definition_address=()
workflow_definition_port=

workflow_engine_address=()
workflow_engine_port=

##########################################################################
############################ 参数自动生成函数 ############################
##########################################################################

function export_addresses(){
    export 
    for item in ${component_addresses[@]}
    do
		mysql_addresses[${#mysql_addresses[@]}]=${item}:3306
		redis_addresses[${#redis_addresses[@]}]=${item}:6379 
		redis_addresses[${#redis_addresses[@]}]=${item}:7000
		rabbitmq_addresses[${#rabbitmq_addresses[@]}]=${item}:5672
		elasticsearch_addresses[${#elasticsearch_addresses[@]}]=${item}:9200
		git_addresses[${#git_addresses[@]}]=${item}:8099
	done
	
	export mysql_addresses=${mysql_addresses[@]}
	export redis_addresses=${redis_addresses[@]}
	export rabbitmq_addresses=${rabbitmq_addresses[@]}
	export elasticsearch_addresses=${elasticsearch_addresses[@]}
	export git_addresses=${git_addresses[@]}

	for item in ${micro_service_addresses[@]}
	do
		xxl_job_admin_addresses[${#xxl_job_admin_addresses[@]}]=${item}:8001
		ansible_executor_addresses[${#ansible_executor_addresses[@]}]=${item}:8081
		eureka_addresses[${#eureka_addresses[@]}]=${item}:8761
		config_addresses[${#config_addresses[@]}]=${item}:20000
		zuul_addresses[${#zuul_addresses[@]}]=${item}:8080
		application_management_addresses[${#application_management_addresses[@]}]=${item}:8103
		dispatch_addresses[${#dispatch_addresses[@]}]=${item}:8082
		system_addresses[${#system_addresses[@]}]=${item}:8101
		sso_addresses[${#sso_addresses[@]}]=${item}:8102
		workflow_definition_addresses[${#workflow_definition_addresses[@]}]=${item}:8083
		workflow_engine_addresses[${#workflow_engine_addresses[@]}]=${item}:8084
	done
	export xxl_job_admin_addresses=${xxl_job_admin_addresses[@]}
	#export ansible_executor_addresses=${ansible_executor_addresses[@]}
	export eureka_addresses=${eureka_addresses[@]}
	export config_addresses=${config_addresses[@]}
	export zuul_addresses=${zuul_addresses[@]}
	export application_management_addresses=${application_management_addresses[@]}
	export dispatch_addresses=${dispatch_addresses[@]}
	export system_addresses=${system_addersses[@]}
	export sso_addresses=${sso_addresses[@]}
	export workflow_definition_addresses=${workflow_definition_addresses[@]}
	export workflow_engine_addresses=${workflow_engine_addresses[@]}
}

export_addresses
source ./inspection.sh
