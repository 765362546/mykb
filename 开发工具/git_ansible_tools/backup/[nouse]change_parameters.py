#! -*- coding: utf8 -*-

import pymysql

#   输入：  host, port, user, password
#   用途：  从yl_config_item_instancd表中筛选出由id,name组成的k,v对
#          循环k,v对来不断对表进行参数替换           

def list_instance(host, port, user, password):
    connection =  pymysql.connect(host=host, port=port, user=user, password=password, db='dev-workflow-definition-server', charset='utf8')
    cursor = connection.cursor()
    list_sql = 'select id,SUBSTRING_INDEX(name ,":",-1) from yl_config_item_instance;'
    # list_sql = 'select id, name from yl_config_item_instance'
    cursor.execute(list_sql)
    # print result
    rows = cursor.fetchall()
    for row in rows :
        index = row[0]
        value = row[1]
        # replace_sql = "select replace(PARAM_VALUE,'{}','{}') from yl_task_parameter where id='3Kxw1YS0ReOoGEHcNx8-Uf'".format(index,value)
        print index,value
        replace_sql = 'select * from yl_task_parameter'
        print cursor.execute(replace_sql)


list_instance('172.16.35.7', 3306, 'root', 'Accp1234')
