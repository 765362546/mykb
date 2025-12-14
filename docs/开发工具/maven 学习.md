# maven 学习

## 参考

https://maven.apache.org/

腾讯课堂 maven 实战教程 和 [maven] 视频教程

## 概念

### 基本原理

pom.xml --> 本地仓库 --> [镜像仓库]-->远程仓库

### gav 坐标

groupId: 组织 ID，一般是公司、团体名称
artifactId：实际项目的 ID，一般是项目、模块名称
version:版本，开发中的版本一般打上 SNAPSHOT 标记
Type/packaging :包类型，如 JAR,EAR,POM…
classifier:分类，如二进制包、源、文档
通过这个规则就可以定位到世界上任何一个构件。

### 特点

1.  依赖管理
2.  传递性依赖 a 依赖 b，b 依赖 c， a 项目中，只需要定义依赖 b，会自动导入 c
3.  循环依赖问题，通过 build-helper-maven-plugin 插件 或 重构两个循环依赖的项目
4.  依赖调解 传递性依赖中，同一个包有多个版本时， 最短路径优先和第一声明优先
    - a 依赖 b 和 c， b 和 c 都依赖 d，但是版本不一样 --> 看 pom 中定义的顺序，即第一声明优先
    - a 依赖 b，b 依赖 c，b 和 c 都依赖 d，但是版本不一样 --> 最短路径，a 引入的与 b 中的 d 版本一致
5.  maven 有三套 classpath，分别对应构建的三个阶段
    - 编译 classpath
    - 运行 classpath
    - 测试 classpath
6.  依赖的范围 scope
    - compile：编译依赖范围，在三个 classpath 都有效。
    - test：测试依赖范围，在编译代码和运行代码是无效。
    - provided：已提供的依赖范围，在编译和测试的时候有效，在运行的时候无效。例如 servlet-api,因为容器已经提供，在运行的时候是不需要的。
    - runtime：运行时依赖范围，仅在测试和运行的时候有效。例如 jdbc 只有在测试和运行的时候才有效。
    - system：系统依赖范围，与 provided 范围一致，但是依赖是通过系统变量来指定依赖，不利于移植。
    - import(在 maven2.0.9 后支持)：导入依赖范围，对三个 classpath 没有实际影响。

### 三级仓库结构

1.  远程公用仓库  
    https://mvnrepository.com
2.  内部中央仓库  
    私服，比如使用 nexus
3.  本地仓库  
    默认在$user.home/.m2/repository

## 安装

https://maven.apache.org/download.cgi
https://maven.apache.org/configure.html

### 下载并解压

略

### 配置环境变量

JAVA_HOME
PATH

### 配置 settings.xml

https://maven.apache.org/settings.html

${maven.home}/conf/settings.xml  -- global settings
${user.home}/.m2/settings.xml -- user settings

#### 常用的几个配置

1.  本地仓库路径
    <localRepository>${user.home}/.m2/repository</localRepository>

2.  配置镜像
    https://developer.aliyun.com/mvn/guide

```xml
<mirror>
  <id>aliyunmaven</id>
  <mirrorOf>*</mirrorOf>
  <name>阿里云公共仓库</name>
  <url>https://maven.aliyun.com/repository/public</url>
</mirror>
```

如果某项目需要使用其他仓库的包，可以添加<repository></repository>，以 spring 为例

```xml
<repository>
  <id>spring</id>
  <url>https://maven.aliyun.com/repository/spring</url>
  <releases>
    <enabled>true</enabled>
  </releases>
  <snapshots>
    <enabled>true</enabled>
  </snapshots>
</repository>
```

### 用户密码等

有的仓库，是需要用户和密码的，而这些不应该包含在 pom.xml 中--- 代码一般会托管到 git 上，容易泄露，而且也不便于移植

```xml
// settings.xml中
 <servers>
    <server>
      <id>server001</id>
      <username>my_login</username>
      <password>my_password</password>
      <privateKey>${user.home}/.ssh/id_dsa</privateKey>
      <passphrase>some_passphrase</passphrase>
      <filePermissions>664</filePermissions>
      <directoryPermissions>775</directoryPermissions>
      <configuration></configuration>
    </server>
  </servers>
```

pom.xml中  repositories and distributionManagement 可以引用
https://maven.apache.org/pom.html#Repositories
https://maven.apache.org/pom.html#Distribution_Management


## 常用命令

mvn dependency:tree
mvn [] -D"maven.test.skip=true"

clean
package
test
install
deploy

## pom

https://maven.apache.org/guides/introduction/introduction-to-the-pom.html
https://maven.apache.org/pom.html


## 依赖

路径最短者优先，顺序次之

## 排除依赖

## 继承

两种继承方式

父项目 --> 打包类型为 pom

第一种： 父项目中，写到 dependencies 中的，子项目会依赖;  
第二种： 父项目中，写到 dependencyManagement 中的，子项目根据需要，写入自己的 dependency 中，并且不需要写版本

properties 中，定义变量，比如各个依赖的版本号，方便以后调整

## 聚合

## 生命周期
https://maven.apache.org/guides/introduction/introduction-to-the-lifecycle.html

## 常用插件

https://maven.apache.org/plugins/index.html


## 自定义

### build

https://maven.apache.org/guides/mini/guide-configuring-plugins.html#configuring-build-plugins

### 发布

## 最佳实践

### 将本地第三方jar，上传到nexus

https://maven.apache.org/plugins/maven-deploy-plugin/deploy-file-mojo.html#packaging


1. settings.xml中 server段，定义好用户名密码
2. 将需要上传的jar或pom准备好，注意不要直接放到本地仓库目录中，否则会报错 Cannot deploy artifact from the local repository
3. 执行 mvn deploy:deploy-file xxxx 
   参数说明:
   -DrepositoryId  -- settings.xml中定义的用户名密码的id
   -Dfile 需要上传的文件
   -Durl  仓库地址

   -Dxxx 完整gav信息如 -DgroupId -DartifactId -Dversion
   如果已经有pom.xml了，可以不指定上述信息，直接指定 -DpomFile
  


mvn deploy:deploy-file -DrepositoryId=99cloud-yl-maven-releases  -Durl=http://hub.maleilearn.io:8081/repository/maven-3rd/ -Dfile=upcommon-exception-1.0.0.jar -DpomFile=upcommon-exception-1.0.0.pom
