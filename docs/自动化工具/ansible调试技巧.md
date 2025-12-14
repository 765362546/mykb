# ansible调试技巧\n\nansible调试技巧


https://www.bbsmax.com/A/KE5QgDKkzL/


ANSIBLE_KEEP_REMOTE_FILES=1环境变量 ，可以保留ansible在远程主机的执行文件，从而在远程主机上调试模块


模块文件是由base64编码的字符串文件，可使用`explode`将字符串转换成可执行的python文件

python /root/.ansible/tmp/ansible-tmp-1489477306.61-275734926719932/ping.py explode

修改  /root/.ansible/tmp/ansible-tmp-1489477306.61-275734926719932/debug_dir/下 __main__.py 

然后执行  

python /root/.ansible/tmp/ansible-tmp-1489477306.61-275734926719932/ping.py execute 
