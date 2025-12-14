# -*- coding:utf-8 -*-
import pymysql

DB_CONN = {
    "host": "172.16.185.72",
    "user": "root",
    "port": 3306,
    "pass": "@QsrreyrtD$%TDT"
}


class DirtDataTranslate(object):
    def __init__(self, db_conn):
        self.db_conn = db_conn
        self.db = None

    def _conn(self):
        if self.db:
            return self.db
        self.db = pymysql.connect(host=self.db_conn['host'], user=self.db_conn['user'], password=self.db_conn['pass'],
                                  charset='utf-8')


if __name__ == '__main__':
    print '001'
    ddt = DirtDataTranslate(DB_CONN)
    print ddt.db
