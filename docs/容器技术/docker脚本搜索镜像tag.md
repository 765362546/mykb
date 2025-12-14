# docker脚本搜索镜像tag\n\ndocker脚本搜索镜像tag

```bash
cat > docker-search.sh << EOF
#!/bin/bash
# 搜索docker镜像 及其 tag
# 可以根据tag中关键词过滤
# 从https://hub.docker.com/抓取的请求


if [[ $# -lt 1 ]];then
    echo "Usage: $0 image [tag]"
    exit
fi


if echo "$1" | grep '/' &>/dev/null ;then
API="https://hub.docker.com/v2/repositories/$1"
else
API="https://hub.docker.com/v2/repositories/library/$1"
fi
curl -s -S "$API/tags/?page_size=1000&page=1&name=$2" | \
  python -m json.tool | \
  grep '"name"'  
EOF
```

./docker-search.sh nginx alpine
