# git常用配置汇总\n\n参考

https://git-scm.com/book/zh/v2/%E8%B5%B7%E6%AD%A5-%E5%88%9D%E6%AC%A1%E8%BF%90%E8%A1%8C-Git-%E5%89%8D%E7%9A%84%E9%85%8D%E7%BD%AE

https://www.liaoxuefeng.com/wiki/896043488029600/898732837407424

https://blog.csdn.net/cuiyaonan2000/article/details/20368693


https://learngitbranching.js.org/?locale=zh_CN


- 配置用户信息

```bash
git config --global user.name "Your Name"
git config --global user.email "email@example.com"
```

- 配置编辑器

```
git config --global core.editor "vim"
```

- 配置编码--防止中文乱码

```
git config --global core.quotepath false
```


- 配置颜色

```
git config --global color.ui true
git config --global color.status auto  
git config --global color.diff auto  
git config --global color.branch auto  
git config --global color.interactive auto 
```


- 配置别名

```bash
git config --global alias.st status
git config --global alias.co checkout
git config --global alias.ci commit
git config --global alias.br branch
git config --global alias.lg "log --color --graph --pretty=format:'%Cred%h%Creset -%C(yellow)%d%Creset %s %Cgreen(%cr) %C(bold blue)<%an>%Creset' --abbrev-commit"
```


- 保存密码

```
git config --global credential.helper store
```


- 忽略filemode变化

  文件属性发生变化时，比如755-->644 git默认也会认为发生了修改，可以通过下面的命令忽略

  ```
  git config --global --add core.filemode false
  ```

  


- 查看配置

```
git config -l
git config --global -l
git config --system -l
git config --local -l
```


---

~/.gitconfig

```
cat ~/.gitconfig
[credential]
        helper = store
[user]
        name = ma.leibj
        email = ma.leibj@99cloud.net
[core]
        quotepath = false
        editor = vim
        filemode = false
        excludesfile = ~/.gitignore
        autocrlf = input
        safecrlf = true
[color]
        status = auto
        diff = auto
        branch = auto
        interactive = auto
        ui = true
[alias]
        st = status
        co = checkout
        ci = commit
        br = branch
        lg = log --color --graph --pretty=format:'%Cred%h%Creset -%C(yellow)%d%Creset %s %Cgreen(%cr) %C(bold blue)<%an>%Creset' --abbrev-commit
```


git 打包文件 导出

参考:

```
git archive --prefix=deployment/ -o ../deployment.tar.gz master
```


查看某个文件 谁 什么时候 修改过什么

```
git blame xxx文件
```

全局gitignore配置

```
git config --global core.excludesfile ~/.gitignore

```

git 在linux出现^M符号解决方法
git config --global core.autocrlf input
git config --global core.safecrlf true

解释
#提交时转换为LF，检出时不转换
git config --global core.autocrlf input
#拒绝提交包含混合换行符的文件
git config --global core.safecrlf true

提交规范 参考  
https://libery.cn/2019/11/18/git-commit-message-generate-changelog/
