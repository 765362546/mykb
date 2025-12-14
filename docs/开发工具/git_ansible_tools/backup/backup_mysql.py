# -*- coding:utf-8 -*-
import os
import paramiko

#   输入：  host, user, password
#          data.host, data.port, data.user, data.password, data.database, data.table, data.path
#   用途：  对指定的host进行某数据库某表的数据备份，使用mysqldump


def dump_with_remote_user(user,data):
    print 'start dump'
    cmd = backup_mysql_with_no_param(data)
    ssh_to_host(user,cmd)
     

def ssh_to_host(user, cmd) :
    print 'ssh to user'
    paramiko.util.log_to_file("paramiko.log") 
    s = paramiko.SSHClient()
    s.set_missing_host_key_policy(paramiko.AutoAddPolicy())
    # try:
    s.connect(hostname=user['host'], username=user['username'], password=user['password'] )
    stdin, stdout, stderr = s.exec_command(cmd)
    print stdout.read()
    s.close()
    # except:
    #     print 'link error'


def backup_mysql_with_no_param(data):
    print 'backup'
    shell = 'mysqldump -h{} -P{} -u{} -p{} {} {} --skip-add-drop-table --skip-opt --insert-ignore --no-create-info --where="BINARY {} in ({})" > {}/{}.sql'.format(
        data['host'], data['port'], data['username'], data['password'], data['database'], 
        data['table'], data['col'], data['param'], data['path'], data['table'])
    print 'shell' + '\n'
    print shell
    return shell