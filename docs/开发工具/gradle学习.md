# gradle学习

## 概述

https://blog.csdn.net/weixin_34162695/article/details/91630981
https://gradle.org/
https://docs.gradle.org/current/userguide/userguide.html


maven 使用xml
gradle 使用groovy语言（dsl）


groovy基于jvm的敏捷的动态语言，既可以用于面向对象编程，又可以用作纯粹的脚本语言

### groovy与java对比

1. groovy是完全兼容java语法
2. 以换行为结束，java必须有分号
3. 类、方法、字段都是公共的，没有访问权限限制
4. 默认生成具名（键值对）参数构造器
5. 字段不定义访问权限时，编译器自动给字段添加getter/setter方法
6. 字段可以使用.来获取;无访问权限的可以用getter/setter方法来调用
7. 方法可以省略return关键字，自动检索最后一行的结果作为返回值
8. 空值比较，不会抛空指针

### groovy高级特性

1. assert断言
2. 可选类型: 可以用def来表示任意类型（弱类型）
3. 方法调用: 调用方法时 参数可以不加括号
4. 字符串定义: 三种方式，单引号、双引号、三个单引号
5. 集合API: 集合的定义比java的简单，但是兼容java的API
6. 闭包: groovy的一大特性，跟方法类似的代码块，可以赋值给一个变量，可以作为参数传给一个方法

## groovy代码语法

### groovy安装

https://groovy.apache.org/
https://mirrors.aliyun.com/apache/groovy/

groovy -v
groovyconsole
groovysh

### 基础

变量 弱类型 直接 def 变量名=变量值  def也可以省略(经验证，最好别省略)
方法调用时，括号可以省略 比如  println('hello world') 等价于 println 'hello world'
断言 assert AA XX BB
字符串 可以单引号 双引号 三单引号 三双引号 -- 单引号是强引用，双引号是弱引用 可以直接用$变量名 取值， 三引号定义的字符串，打印时能保留格式

集合 list和map  list就是数组[1,2,3] map也像是数组，里面的元素是key:value格式的 -- 注意不是大括号，是中括号
其中 list增加元素，有一种非常方便的方法  list << 'xxx' 等价于 list.add('xxx)

闭包 简单理解就是用{}括起来的代码块 跟方法类似，可以带参或不带参
闭包可以赋给一个变量也可以当做参数传递给一个方法，在方法中调用闭包

闭包的定义格式:
{
  [param1,param2 ->]  //这里的中括号指的是可选，即可以带参数也可以不带
  执行体
}

示例:
def d1 = {  println '赋值给变量的闭包 没带参数' }
def d2 = { val -> println "赋值给变量的闭包 带参数 $val 这里用的双引号" }

def m1(clo){ clo() } //参数是个闭包,不带参数
def m2(clo){ clo("hello") } //参数是个闭包,带参数
m1 d1 //这里省略了括号
m2 d2  

## gradle

### 安装
https://gradle.org/install/

### 构建脚本
build.gradle 相当于 maven的pom.xml

两个基本概念
project  
task  

语法
task 任务名称 { 
  闭包 写任务内容
}

task 任务名称(参数) {
  闭包 写任务内容
}

第一种不带()，其实是没有参数时，省略了括号

task 任务名称 {
    //任务调用前执行
    doFirst { println 'xx do first'}

    println 'run task xx'    // config 阶段就会执行  

    // 任务调用后执行
    doLast { println 'xx do last'}
}

任务依赖 关键词 dependsOn 三种方式:
1. 定义任务时 参数依赖
2. 任务内部依赖
3. 外部添加依赖

示例:
task t1 {
  println 'xxx'
}
task t2(dependsOn: 't1'){
  println '依赖t1 在参数中'
}
task t3{
  dependsOn: 't1'
  println '依赖t1 在内部'
}

task t4 {
  println 'xxx'
}
t4.dependsOn t1   //外部依赖

//动态任务 -- 用的不多
4.times {  //遍历4
  val ->   // 变量 0 1 2 3 
  task "tk$val" {
    doLast {
    println "the task is tk$val"
    }
  }
}

//给task添加属性
task 任务名 {
  ext.属性名 = 属性值
  调用时，  使用  $属性名
}

task t5 {
  ext.myproperties='hahahaha'
  doLast {
    println "task t5 name is $myproperties"
  }
}

### 生命周期
初始化阶段  配置阶段 执行阶段

初始化阶段： 
  通过 settings.gradle 判断有哪些项目需要初始化， 加载所有需要初始化的项目的build.gradle文件并为每个项目创建project对象

配置阶段:
  执行各项目下的build.gradle脚本，完成project的配置，并且构造task任务依赖关系图以便在执行阶段按依赖关系执行task中的配置代码

  配置代码： 配置阶段就要执行的代码 就是task 的{}中，不包含在doFirst和doLast中的代码

执行阶段：
  通过配置阶段的task图，按顺序执行需要执行的任务中的动作代码
   
   动作代码： 就是task 的{}中，doFirst和doLast代码

gradle包含很多钩子，可以在settings.gradle和build.gradle中修改这些钩子，实现某些功能

### 依赖管理

1. 工件坐标（jar坐标)
group name version -- 跟maven一样

2. 仓库
公共仓库（中央仓库) mavenCentral/jcenter
gradle没有自己的中央仓库，可配置使用maven仓库

本地仓库 mavenLocal
配置从本地maven仓库获取依赖的jar包 

自定义maven仓库  即maven仓库私服
maven {
  'url': 'xxx'
}

可以参考阿里maven库配置向导
 https://developer.aliyun.com/mvn/guide
allProjects {
  repositories {
    maven {
      url 'https://maven.aliyun.com/repository/public/'
    }
    maven {
      url 'https://maven.aliyun.com/repository/spring/'
    }
    mavenLocal()
    mavenCentral()
  }
}

文件仓库 本地某个文件夹，几乎不用这个

可以在 repositories 中配置多个，会按顺序查找

3. 依赖阶段

注: 下面写的是教程中说的，新版本可能有新的配置 implementation testImplementation
源码依赖: compile,runtime 
测试依赖: testCompile,testRuntime 仅测试时依赖
providedCompile  由中间件提供，编译时会用到的，但是打包时不用打进去，因为中间件会提供

dependencies {
  compile '[GROUP_ID]:[ARTIFACT_ID]:[VERSION]'
}

模块间依赖 
implementation project(':其他模块名')

3. 依赖传递性

A依赖B C依赖A -- C肯定依赖B

依赖版本冲突 -- 依赖的同一个包，版本不同时，gradle的默认规则是，使用这些版本中版本号最高的 --- maven是最短路径原则+优先声明原则
gradle的版本冲突手动解决方案
1) 排除某个包的传递性依赖
示例
    implementation('org.hibernate:hibernate-core:3.6.3.Final') {
      exclude group: 'org.slf4j' ,module: 'slf4j-api'  //排除默认依赖的slf4j-api
    }
2) 禁用传递性依赖
transitive = false

3) 手动指定版本
xxx
4) 不自动处理版本冲突 -- 会有报错提示，便于排除
failOnVersionConflict

4. 多项目构建
父项目中 指定默认值
allprojects
subprojects
比如定义group version repositories dependencies plugins

5. 项目发布
添加maven-publish 插件
配置发布任务
发布到远程私服、本地仓库

plugins {
  id 'maven-publish'
}
publishing {
    publications {
  myLibrary(MavenPublication) {
  from components.java
  }
  }
  repositories {
  maven {
  url '../../consuming/maven-repo'
  }
  }
}

6. gretty容器插件
支持tomcat netty 以及热部署等
