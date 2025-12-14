# Git命令补全和PS1配置

## 参考链接

- [Git官方命令补全和提示脚本](https://github.com/git/git/tree/master/contrib/completion)

## 1. Git命令补全

Git提供了命令补全功能，可以帮助你更快地输入Git命令和选项。

### 1.1 配置方法

1. 下载或复制Git源码中的`git-completion.bash`脚本

2. 将脚本添加到你的shell配置文件中（如`~/.bashrc`或`~/.bash_profile`）：

```bash
# Git命令补全
source /path/to/git-completion.bash
```

3. 重新加载shell配置：

```bash
source ~/.bashrc
```

## 2. Git PS1配置

Git PS1可以在你的命令提示符中显示当前Git仓库的状态，包括分支名称、修改状态等。

### 2.1 配置方法

1. 下载或复制Git源码中的`git-prompt.sh`脚本

2. 将脚本添加到你的shell配置文件中：

```bash
# Git PS1配置
source /path/to/git-prompt.sh

# 自定义PS1提示符
export PS1='\[\033[01;32m\]\u@\h\[\033[00m\]:\[\033[01;34m\]\w\[\033[00m\]$(__git_ps1 " (%s)")\\$ '
```

3. 重新加载shell配置：

```bash
source ~/.bashrc
```

## 3. 完整配置示例

以下是一个完整的配置示例，将Git命令补全和PS1配置结合起来：

```bash
# Git命令补全和PS1配置

# 检查是否存在git-completion.bash，如果不存在则下载
if [ ! -f ~/.git-completion.bash ]; then
    curl -L https://raw.githubusercontent.com/git/git/master/contrib/completion/git-completion.bash -o ~/.git-completion.bash
fi

# 检查是否存在git-prompt.sh，如果不存在则下载
if [ ! -f ~/.git-prompt.sh ]; then
    curl -L https://raw.githubusercontent.com/git/git/master/contrib/completion/git-prompt.sh -o ~/.git-prompt.sh
fi

# 加载配置
source ~/.git-completion.bash
source ~/.git-prompt.sh

# 配置PS1，显示Git分支信息
export GIT_PS1_SHOWDIRTYSTATE=1       # 显示修改状态
export GIT_PS1_SHOWSTASHSTATE=1       # 显示stash状态
export GIT_PS1_SHOWUNTRACKEDFILES=1   # 显示未跟踪文件
export GIT_PS1_SHOWUPSTREAM="auto"     # 显示上游分支状态
export GIT_PS1_SHOWCOLORHINTS=1       # 显示颜色提示
export PS1='\[\033[01;32m\]\u@\h\[\033[00m\]:\[\033[01;34m\]\w\[\033[00m\]$(__git_ps1 " (%s)")\\$ '
```

## 4. 配置说明

- `GIT_PS1_SHOWDIRTYSTATE=1`：显示修改状态（* 表示修改，+ 表示暂存）
- `GIT_PS1_SHOWSTASHSTATE=1`：如果有stash，则显示$符号
- `GIT_PS1_SHOWUNTRACKEDFILES=1`：如果有未跟踪文件，则显示%符号
- `GIT_PS1_SHOWUPSTREAM="auto"`：显示上游分支与当前分支的关系（< 表示落后，> 表示领先，<> 表示分叉，= 表示一致）
- `GIT_PS1_SHOWCOLORHINTS=1`：启用颜色提示

## 5. 效果示例

配置完成后，你的命令提示符会显示类似以下内容：

```
user@hostname:~/projects/myrepo (master *+)$ 
```

其中：
- `(master)` 表示当前在master分支
- `*` 表示有未暂存的修改
- `+` 表示有已暂存但未提交的修改

## 6. 注意事项

1. 确保你有curl或wget命令来下载脚本
2. 不同的shell（如bash、zsh）可能需要不同的配置方法
3. 可以根据个人喜好自定义PS1的颜色和格式