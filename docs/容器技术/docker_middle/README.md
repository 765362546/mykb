## 使用docker-compose启动mysql es rabbitmq

## 使用方法

1. 根据需要修改 docker-compose.yml 中镜像地址、版本    
2. 修改.env文件中的密码   
3. docker-compose.yml中，将当前目录下的data映射到了容器中，需要提前创建并赋权   
   mkdir data   
   chmod +777 data   
4. sql目录中的.sql文件，在首次启动mysql容器时，会自动执行，可以放一些建库语句   
5. 启动   
   docker-compose up -d   
