# git中文乱码解决\n\n

解决方法：

git config --global core.quotepath false


解决前后对比

```
root@99cloud-malei:~/workspace/学习笔记2021-99cloud# git status
位于分支 master
未跟踪的文件:
  （使用 "git add <文件>..." 以包含要提交的内容）
        "elasticsearch-es\345\270\270\347\224\250\346\223\215\344\275\234.txt"
        "\346\237\245\347\234\213\345\203\265\345\260\270\350\277\233\347\250\213.txt"
        "\346\237\245\347\234\213\346\237\220\350\277\233\347\250\213\345\206\205\345\255\230\344\275\277\347\224\250\346\203\205\345\206\265.txt"

提交为空，但是存在尚未跟踪的文件（使用 "git add" 建立跟踪）
root@99cloud-malei:~/workspace/学习笔记2021-99cloud# git config --global core.quotepath false
root@99cloud-malei:~/workspace/学习笔记2021-99cloud# git status
位于分支 master
未跟踪的文件:
  （使用 "git add <文件>..." 以包含要提交的内容）
        elasticsearch-es常用操作.txt
        查看僵尸进程.txt
        查看某进程内存使用情况.txt

```
