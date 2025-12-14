# git拆分大仓库\n\ngit拆分大仓库

参考 https://www.jianshu.com/p/a107f2eaa1d6/

---

## 整理：

两个方案，一个是使用git filter-branch，一个是使用git subtree，经过测试发现，filter-branch可以保留所以分支/tag信息

---
## git filter-branch方案：

```bash
# 重写提交历史
git filter-branch --tag-name-filter cat --prune-empty --subdirectory-filter <sub_dir_name> -- --all
# –-tag-name-filter <command> 该参数控制我们要如何处理旧的 tag，cat 即表示原样输出
# -–prune-empty 删除空的（对子目录没有影响的）提交
# --subdirectory-filter <directory> 指定子目录路径
# --all 参数必须跟在 -- 后面，表示对所有分支进行操作。如果你只想保存当前分支，也可以不添加此参数

# 清理.git的 object文件夹
git reset --hard
git for-each-ref --format="%(refname)" refs/original/ |xargs -n 1 git update-ref -d
git reflog expire --expire=now --all
git gc --aggressive --prune=now

# 其他参数可以查看 git filter-branch --help

# 修改remote地址
git remote rm origin
git remote add origin <new-git-url>
# 重新推送（现在gitlab上建个空库)
git push -u origin master

```

---
## git subtree方案：

```bash
#进入代码目录
cd <source-project>
# -P 指定要拆分的子目录 -b 创建新分支
git subtree split -P <prefix>  -b <temp-branch>
# 在父目录创建一个空文件夹，然后初始化仓库
cd ..
mkdir <sub-project>
cd <sub-project>
git init
# 从之前拆分出的分支pull
git pull <source-project path> <temp-branch>

```

---
示例:
 
```bash
# 某仓库文件如下:
AAA:
  BBB/XXX
  CCC/YYY

# 要拆分CCC为一个独立的仓库
git subtree split -P CCC -b sub_ccc
cd .. && mkdir new_ccc && cd new_ccc
git init
git pull ./AAA sub_ccc
git log
```
