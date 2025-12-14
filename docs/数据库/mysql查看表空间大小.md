# MySQL查看表空间大小

本文介绍了查看MySQL数据库表空间大小的常用SQL语句，包括查看表记录数、表空间大小和库大小等。

## 1. 查看表记录数和空间大小

```sql
select  table_schema as '数据库', 
        table_name as '表名', 
        table_rows as '记录数', 
        truncate(data_length/1024/1024, 2) as '数据容量(MB)', 
        truncate(index_length/1024/1024, 2) as '索引容量(MB)' 
from information_schema.tables 
where table_schema in ('autoops','application') 
order by data_length desc, index_length desc;
```

## 2. 仅查看表行数

```sql
select TABLE_SCHEMA, table_name, table_rows 
from information_schema.tables 
where TABLE_SCHEMA in ('autoops','application');
```

## 3. 查看指定数据库各表空间大小

```sql
select TABLE_NAME, 
       concat(truncate(data_length/1024/1024,2),' MB') as data_size,
       concat(truncate(index_length/1024/1024,2),' MB') as index_size 
from information_schema.tables 
where TABLE_SCHEMA = '数据库名字' 
group by TABLE_NAME 
order by data_length desc;
```

## 4. 查看各数据库大小

```sql
select TABLE_SCHEMA, 
       concat(truncate(sum(data_length)/1024/1024,2),' MB') as data_size,
       concat(truncate(sum(index_length)/1024/1024,2),' MB') as index_size 
from information_schema.tables 
group by TABLE_SCHEMA 
order by data_length desc;
```
