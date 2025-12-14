# nginx 仿yl编译 增加 vts模块\n\nnginx 仿yl编译 增加 vts模块

https://github.com/vozlt/nginx-module-vts

https://www.cnblogs.com/aithot/p/12726102.html


客户提供的nginx 的编译参数
```
--prefix=/etc/nginx --sbin-path=/usr/sbin/nginx --modules-path=/usr/lib64/nginx/modules --conf-path=/etc/nginx/nginx.conf --error-log-path=/var/log/nginx/error.log --http-log-path=/var/log/nginx/access.log --pid-path=/var/run/nginx.pid --lock-path=/var/run/nginx.lock --http-client-body-temp-path=/var/cache/nginx/client_temp --http-proxy-temp-path=/var/cache/nginx/proxy_temp --http-fastcgi-temp-path=/var/cache/nginx/fastcgi_temp --http-uwsgi-temp-path=/var/cache/nginx/uwsgi_temp --http-scgi-temp-path=/var/cache/nginx/scgi_temp --user=nginx --group=nginx --with-compat --with-file-aio --with-threads --with-http_addition_module --with-http_auth_request_module --with-http_dav_module --with-http_flv_module --with-http_gunzip_module --with-http_gzip_static_module --with-http_mp4_module --with-http_random_index_module --with-http_realip_module --with-http_secure_link_module --with-http_slice_module --with-http_ssl_module --with-http_stub_status_module --with-http_sub_module --with-http_v2_module --with-mail --with-mail_ssl_module --with-stream --with-stream_realip_module --with-stream_ssl_module --with-stream_ssl_preread_module --with-pcre --with-pcre-jit --add-dynamic-module=modules/ngx_devel_kit-0.3.0 --add-dynamic-module=modules/lua-nginx-module-0.10.13 --add-dynamic-module=modules/lua-upstream-nginx-module-0.07 --add-module=modules/nginx_upstream_check_module-0.3.0 --with-cc-opt='-O2 -g -pipe -Wall -Wp,-D_FORTIFY_SOURCE=2 -fexceptions -fstack-protector-strong --param=ssp-buffer-size=4 -grecord-gcc-switches -m64 -mtune=generic -fPIC -fno-omit-frame-pointer -DNGX_LUA_ABORT_AT_PANIC' --with-ld-opt='-Wl,-z,relro -Wl,-z,now -pie -Wl,-rpath,/usr/lib64/nginx/ext_lib/lib'
```

切分 去掉lua等动态模块，用不到

```
--prefix=/etc/nginx --sbin-path=/usr/sbin/nginx --modules-path=/usr/lib64/nginx/modules --conf-path=/etc/nginx/nginx.conf --error-log-path=/var/log/nginx/error.log --http-log-path=/var/log/nginx/access.log --pid-path=/var/run/nginx.pid --lock-path=/var/run/nginx.lock --http-client-body-temp-path=/var/cache/nginx/client_temp --http-proxy-temp-path=/var/cache/nginx/proxy_temp --http-fastcgi-temp-path=/var/cache/nginx/fastcgi_temp --http-uwsgi-temp-path=/var/cache/nginx/uwsgi_temp --http-scgi-temp-path=/var/cache/nginx/scgi_temp --user=nginx --group=nginx --with-compat --with-file-aio --with-threads --with-http_addition_module --with-http_auth_request_module --with-http_dav_module --with-http_flv_module --with-http_gunzip_module --with-http_gzip_static_module --with-http_mp4_module --with-http_random_index_module --with-http_realip_module --with-http_secure_link_module --with-http_slice_module --with-http_ssl_module --with-http_stub_status_module --with-http_sub_module --with-http_v2_module --with-mail --with-mail_ssl_module --with-stream --with-stream_realip_module --with-stream_ssl_module --with-stream_ssl_preread_module --with-pcre --with-pcre-jit
```


添加  nginx-module-vts

```
./configure --prefix=/etc/nginx --sbin-path=/usr/sbin/nginx --modules-path=/usr/lib64/nginx/modules --conf-path=/etc/nginx/nginx.conf --error-log-path=/var/log/nginx/error.log --http-log-path=/var/log/nginx/access.log --pid-path=/var/run/nginx.pid --lock-path=/var/run/nginx.lock --http-client-body-temp-path=/var/cache/nginx/client_temp --http-proxy-temp-path=/var/cache/nginx/proxy_temp --http-fastcgi-temp-path=/var/cache/nginx/fastcgi_temp --http-uwsgi-temp-path=/var/cache/nginx/uwsgi_temp --http-scgi-temp-path=/var/cache/nginx/scgi_temp --user=nginx --group=nginx --with-compat --with-file-aio --with-threads --with-http_addition_module --with-http_auth_request_module --with-http_dav_module --with-http_flv_module --with-http_gunzip_module --with-http_gzip_static_module --with-http_mp4_module --with-http_random_index_module --with-http_realip_module --with-http_secure_link_module --with-http_slice_module --with-http_ssl_module --with-http_stub_status_module --with-http_sub_module --with-http_v2_module --with-mail --with-mail_ssl_module --with-stream --with-stream_realip_module --with-stream_ssl_module --with-stream_ssl_preread_module --with-pcre --with-pcre-jit --add-module=../nginx-module-vts-0.1.18/
```

根据vts模块官方测试过的vts版本与nginx版本对应关系，暂定使用 nginx-1.18.0

编译:
```
./configure ....略
make
```
编译完成后，不用make install，因为这个是为了替换其他服务器上的nginx

拷贝 objs 目录下的nginx二进制文件

想要替换的三台微服务上，先备份原有的 /usr/sbin/nginx文件，然后将新的拷贝过去


1. 修改nginx.conf http段 添加
   include vts.conf;


2. nginx.conf 同级目录 创建 vts.conf 

```
vim vts.conf 

# 启用vts功能
vhost_traffic_status_zone;
# 按uri统计
vhost_traffic_status_filter_by_set_key $uri uris::$server_name;
# 按status统计
vhost_traffic_status_filter_by_set_key $status $server_name;

#单独开一个端口 用于显示状态页 也可以配置到已有的server中
server {
    listen 9999;
    
    #allow 192.168.8.0/24;
    #allow 127.0.0.1;
    #deny all;

    location /status {
        vhost_traffic_status_display;
        vhost_traffic_status_display_format html;
    }
}
```

重启nginx

访问 http://xxx:9999/status 可以看到详细状态信息


---

使用  prometheus 监控nginx

1. vts模块 提供了  /status/format/prometheus 接口

验证prometheus能否直接使用这个接口

prometheus.yml 中添加

  - job_name: nginx_vts
    metrics_path: /status/format/prometheus
    static_configs:
    - targets:
      - 192.168.8.72:9999


没找到合适的dashboard来展示，后期自己写
