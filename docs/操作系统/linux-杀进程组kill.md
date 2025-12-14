# linux 杀进程组kill\n\n参考 https://blog.csdn.net/FJEagle/article/details/78775689


第一种 pkill


第二种 kill -x  **-pid**

即，对于一组进程，杀的时候，加上负号     即    负号+父pid  这样能杀一组
