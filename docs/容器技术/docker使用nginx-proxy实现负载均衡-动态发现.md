# docker使用nginx proxy实现负载均衡 动态发现\n\n
Load Balancing Containers: nginx-proxy
不需要人工填写后端容器地址，而是调用docker api去自动发现 

因为要调用docker api，所以需要挂载docker.sock ，并且设置DEFAULT_HOST变量 即upstream的名字
docker run -d -p 80:80 -e DEFAULT_HOST=proxy.example -v /var/run/docker.sock:/tmp/docker.sock:ro --name nginx jwilder/nginx-proxy
此时访问 curl 127.0.0.1，应该返回503，因为还没有后端容器

启动后端容器，指定VIRTUAL_HOST 与 DEFAULT_HOST匹配，可以启动多个
docker run -d -p 80 -e VIRTUAL_HOST=proxy.example katacoda/docker-http-server
curl 127.0.0.1 #可以看到是负载均衡的


```bash
#!/bin/bash
docker run -d -p 80:80 -e DEFAULT_HOST=proxy.example -v /var/run/docker.sock:/tmp/docker.sock:ro --name nginx jwilder/nginx-proxy
docker run -d -p 80 -e VIRTUAL_HOST=proxy.example katacoda/docker-http-server
docker run -d -p 80 -e VIRTUAL_HOST=proxy.example katacoda/docker-http-server

curl 127.0.0.1

```

```yaml
services:
  web:
    image: katacoda/docker-http-server
    ports:
      - 80
    environment:
      VIRTUAL_HOST: proxy.example
  web2:
    image: katacoda/docker-http-server
    ports:
      - 80
    environment:
      VIRTUAL_HOST: proxy.example
  proxy:
    image: jwilder/nginx-proxy
    ports:
      - 80:80
    environment:
      DEFAULT_HOST: proxy.example
    volumes:
      - /var/run/docker.sock:/tmp/docker.sock:ro
```
