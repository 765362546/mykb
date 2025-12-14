# nginx重定向丢失端口问题\n\nhttps://my.oschina.net/abcfy2/blog/532041

https://stackoverflow.com/questions/15555428/nginx-causes-301-redirect-if-theres-no-trailing-slash


```
if (-d $request_filename) {
            rewrite [^/]$ $scheme://$http_host$uri/ permanent;
}
```
