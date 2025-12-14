## overcommit测试

重要指标

vm.overcommit_memory

vm.overcommit_ratio

vm.oom_kill_allocating_task


参考

https://www.kernel.org/doc/Documentation/sysctl/vm.txt

https://blog.csdn.net/william0318/article/details/102937801


sysctl -a|egrep 'overcommit_memory|oom_kill_allocating_task'


监控下

cat /proc/meminfo |grep Commit
CommitLimit:     3879976 kB
Committed_AS:    1688388 kB


使用prometheus的node_exporter

node_memory_Committed_AS_bytes{instance='172.20.151.169:9100'}
node_memory_CommitLimit_bytes{instance='172.20.151.169:9100'}


### 目的：

验证下执行器上，当发生oom时，会杀掉哪些进程

期望：

只杀掉ansible任务，别杀java，这样能保证执行器本身能正常运行，只是任务执行失败。


### 测试方法

写了个任务模板，只在执行器上执行

具体的命令是 stress-ng --vm 2 --vm-bytes 800m --vm-hang 60 --timeout 60s

利用stress-ng，占用大量内存，上述命令，占用内存约 2*800m 并保持60s  执行时长为60s

总内存：4g

java参数: -Xms1024m -Xmx2048m

配置两个调度计划，理论上，一个能成功，第二个会oom


- 第一轮

  vm.overcommit_memory = 1

  vm.oom_kill_allocating_task = 1

结果：一个成功，一个oom，且stress-ng被杀，java正常，当前任务失败

但是oom_kill_allocating_task =1时，其他进程，也在申请内存，导致其他进程，也可能被杀掉


- 第二轮

  vm.overcommit_memory = 1

  vm.oom_kill_allocating_task = 0

  

  远程终端卡死，无法远程进去了，控制台也无法操作----可能是虚拟机本身的问题

  

  

  
