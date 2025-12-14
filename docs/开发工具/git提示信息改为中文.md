# git提示信息改为中文\n\n---

## 问题：

在使用git命令时，提示信息是英文，对于英语不好的人非常不友好，而且对于一些专有名词，单纯的翻译，不一定准确

但是有的环境上，使用git，提示信息是中文，如何修改英文提示为中文提示？

## 排查方法

linux上，一切皆文件，那么git命令的提示信息，要么是git命令本身内置的，要么是加载了某些文件

1. 通过 strace -e trace=file  git help 命令，查看git加载的文件
2. 通过 git --help命令，查看提示信息，然后找一个提示信息，去上一步查看的的目录，去grep 

通过上述两部，发现在能正常显示中文的服务器上，加载或尝试加载了

```
/usr/share/locale/en_US.UTF-8/LC_MESSAGES/git.mo
```

里面有两个关键点，一个是en_US.UTF-8，一个是git.mo

en_US.UTF-8 字符集，通过locale命令，查看到当前的字符集确实是en_US.UTF-8

直接find /usr/share/locale -name git.mo

不同的环境上，显示的结果不同，有的环境上，很多不同字符集下，都有这个文件，有的什么都没有

没有git.mo的时候，提示信息应该是git命令本身内置的，有git.mo的时候，会根据当前locale设置，去读取当前字符集的git.mo

## 解决方法

1. 修改字符集 前提是那个字符集下，有git.mo

   缺点，修改字符集，会影响服务器上其他程序

2. 直接将/usr/share/locale/zh_CN/LC_MESSAGES/git.mo文件，覆盖到当前字符集的git.mo

   如果当前环境没有，可以从其他环境上拷贝，尽量保持git.mo与当前git版本一致
