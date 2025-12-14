#! -*- coding: utf8 -*-
import pymysql
import re
import json
import yaml
from backup_mysql import dump_with_remote_user, ssh_to_host
from get_dict_result import get_dict_data_sql

switch_table = ''
switch_database =''


def select_amd_dump(data):
    if data['table'] == switch_table :
        change_param_value(data['host'], data['port'], data['username'], data['password'], data['param'] )
    with pymysql.connect(host= data['host'], port= data['port'], user= data['username'], password= data['password'], db= data['database'], charset='utf8') as cursor :
        sql = "select * from {} where BINARY {} in ({})".format(data['table'],data['col'],data['param'])
        print sql
        rows = get_dict_data_sql(cursor,sql)
        param=[]
        for search_part in data['search'] :
            for row in rows :
                # param.append(row[data['search']])
                try:
                    search_item_list[search_part['table']].add(row[search_part['col']])
                except:
                    search_item_list[search_part['table']] = set()
                    # search_item_list[data['table']].append([row[key] for row in rows ])
                    search_item_list[search_part['table']].add(row[search_part['col']])
        return param


def change_param_value(host, port, user, password, param):
    with pymysql.connect(host=host, port=port, user=user, password=password, db= switch_database , charset='utf8') as cursor :
        sql = "select * from yl_task_parameter where FK_TASK_VERSION_ID in ({})".format(param)
        print sql
        cursor.execute(sql)
        rows = cursor.fetchall()
        for row in rows:
            _id = row[0]
            line = unicode(row[3])
            new_line = line.replace('system.id', 'system.system_name')  \
                            .replace('sub_system.id', 'sub_system.sub_system_name') \
                            .replace('set.id', 'set.set_name') \
                            .replace('layer.id', 'layer.layer_name') \
                            .replace('group.id', 'group.group_name') \
                            .replace('app.id', 'app.app_name') \
                            .replace('host.id', 'host.hostname')
            try:
                json_line = json.loads( new_line, encoding="utf8" )
                for item in json_line['resourceKey']['where'] :
                    str = json.dumps(item['value'])[2:-2]
                    cursor.execute('select name from yl_config_item_instance where id="'+ str +'"')
                    res = cursor.fetchall()
                    for item1 in res :
                        item['value'] = item1[0].split(":")[-1]
                new_line = json.dumps(json_line, ensure_ascii=False)
                print 'update-sql'
                update_sql = "update yl_task_parameter " + \
                            "set PARAM_VALUE='"+new_line + "' " + \
                            "where id='"+_id+"' "
                print update_sql
                cursor.execute(update_sql)
            except:
                pass


dump_list = []
delete_list = []
get_rule = dict()
search_item_list = dict()

def main():
    print 'read input file'
    file = open('./input-72.yaml', 'rb')
    input_data = file.read()
    file.close()
    input_data = yaml.load(input_data)
    user = input_data['user']
    search_list = input_data['search_rule']
    search_item_list['yl_workflow'] = input_data['workflow']
    database = input_data['database'] 
    switch_table = input_data['switch_table']
    switch_database = input_data['switch_database']

    ssh_to_host(user, 'mkdir '+user['path'])
    for search_item in search_list :
        print search_item['table']
        param_list = list(search_item_list[search_item['table']])
        ################## 导出数据 ####################
        #### 只要写入文件中，就不需要使用模块了 ####
        sentence = u''
        for i in range(0, len(param_list)):
            sentence = sentence + u",'" + param_list[i] + u"'" if i else sentence  + u"'" + param_list[i] + u"'"
        print sentence
        new_param_list = []

        data = {
            'host': database['host'],
            'port': database['port'],
            'username': database['username'],
            'password': database['password'],
            'database': search_item['database'],
            'path': user['path'],
            'table':search_item['table'],
            'col':search_item['col'],
            'search':search_item['search'],
            'param': sentence.encode('utf8'),
        }

        new_param_list = new_param_list + select_amd_dump( data )
        dump_with_remote_user(user,data)
        #--no-create-info
        shell = u'mysqldump -h{} -P{} -u{} -p{} {} {} --skip-add-drop-table --skip-add-drop-table --insert-ignore --no-create-info --skip-opt --where="BINARY {} in ({})" > {}/{}.sql' \
            .format(database['host'], 
                    database['port'], 
                    database['username'], 
                    database['password'], 
                    search_item['database'], 
                    search_item['table'], 
                    search_item['col'], 
                    sentence,
                    database['path'], 
                    search_item['table']
                )

        dump_list.append(shell)
        delete_shell = u'delete from {}.{} where {} in ({}) ;'.format(search_item['database'], search_item['table'], search_item['col'], sentence)
        delete_list.append(delete_shell)
        param_list = new_param_list
    print '**********************搜索结果输出********************************'
    for item in  search_item_list :
        print item

    file = open( input_data['output'] ,'w')
    print '**********************结果输出********************************'
    print '**********************git list*******************************'
    # file.write('--------------gitlab address---------------\n')
    # for item in git_list:
    #     file.write(item.encode('utf8')+'\n')
    print '**********************dump list******************************'
    print dump_list
    file.write('--------------dump sentence----------------\n')
    for item in dump_list:
        file.write(item.encode('utf8')+'\n')

    print delete_list
    file.write('--------------delete sentence----------------\n')
    for item in delete_list:
        file.write(item.encode('utf8')+'\n')
    file.close()
    print '**********************结果输出完成*****************************'



if __name__ == '__main__':
    main()