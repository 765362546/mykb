import pymysql

    
def get_index_dict(cursor):
    index_dict=dict()
    index=0
    for desc in cursor.description:
        index_dict[desc[0]]=index
        index=index+1
    return index_dict
    
def get_dict_data_sql(cursor,sql):
    cursor.execute(sql)
    data=cursor.fetchall()
    index_dict=get_index_dict(cursor)
    res=[]
    for datai in data:
        resi=dict()
        for indexi in index_dict:
            resi[indexi]=datai[index_dict[indexi]]
        res.append(resi)
    return res

def main():
    con,cursor = get_sql_conn()
    sql = "SELECT * FROM user WHERE 1=1"
    print get_dict_data_sql(cursor, sql)

if __name__ == '__main__':
    main()