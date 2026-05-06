# Skills Manager - Docker 容器管理 SKILL

使用 Docker 容器提供隔离的 Node.js 环境，通过 `npx skills` CLI 统一管理 opencode（需安装在宿主机）的全局 SKILL。

## 目录结构

```
~/projects/skills-manager/
├── Dockerfile
├── docker-compose.yml
├── run.sh
└── README.md
```

## 快速开始

### 构建和启动容器

```bash
cd ~/projects/skills-manager
./run.sh build
```

### 技能管理

#### 安装、更新、删除

```bash
cd ~/projects/skills-manager

# 更新所有技能
./run.sh run --rm skills-manager skills update

# 安装 github repo 技能
./run.sh run --rm skills-manager skills add <github-user>/<repo> -g -a opencode -y

# 安装子目录技能（使用 --skill 参数）
./run.sh run --rm skills-manager skills add <github-user>/<repo> --skill <skill-name> -g -a opencode -y
# 例如安装 neat-freak
./run.sh run --rm skills-manager skills add KKKKhazix/khazix-skills --skill neat-freak -g -a opencode -y

# 更新指定技能
./run.sh run --rm skills-manager skills update -a opencode <skill-name>

# 删除指定技能
./run.sh run --rm skills-manager skills remove -a opencode <skill-name>

# 查看已安装技能
./run.sh run --rm skills-manager skills list -a opencode

# 搜索技能
./run.sh run --rm skills-manager skills find

# 查看技能详情
./run.sh run --rm skills-manager skills get <skill-name> -a opencode
```

**参数说明**：
- **参数顺序**：`<source>` 必须放在最前面，选项参数（`-g`, `-a`, `-y`, `--skill`）放在后面
- **`-g` 参数**：全局安装
- **`-a opencode` 参数**：指定为 opencode 安装
- **`--skill` 参数**：安装仓库中的指定技能（用于子目录技能）
- **`-y` 参数**：跳过确认提示
- **`skills update` 是增量更新**：只更新有变化的技能

#### 子目录技能判断规则（如何判断是否需要 --skill 参数）

1. URL 结构分析

| URL 模式 | 类型 | 判断依据 |
|----------|------|---------|
| `github.com/user/repo` | 根目录技能 | 路径只有 2 层（/user/repo） |
| `github.com/user/repo/tree/main/xxx` | 子目录技能 | 包含 `/tree/` 关键字 |
| `github.com/user/repo/blob/main/xxx/SKILL.md` | 子目录技能 | 包含 `/blob/` 关键字 |

2. 技能名提取规则

- URL 包含 `/tree/<branch>/skill-name` → 技能名 = `skill-name`（路径最后一部分）
- URL 包含 `/blob/<branch>/path/to/skill/SKILL.md` → 技能名 = 目录名

3. 示例对照表

| URL 示例 | 命令 |
|----------|------|
| `github.com/obra/superpowers` | `skills add obra/superpowers -g -a opencode -y` |
| `github.com/KKKKhazix/khazix-skills/tree/main/neat-freak` | `skills add KKKKhazix/khazix-skills --skill neat-freak -g -a opencode -y` |
| `github.com/anthropics/skills/blob/main/skill-creator/SKILL.md` | `skills add anthropics/skills --skill skill-creator -g -a opencode -y` |

### 进入容器（如需要调试）

```bash
./run.sh run --rm --job skills-manager bash
```

```bash
./run.sh run --rm -it skills-manager bash
```

- -it：分配一个 伪终端 (pseudo-TTY) 并保持 STDIN 打开，让你可以交互式地与容器对话（如键盘输入）。适合需要交互式 shell 的调试场景。
- --job：是 非交互式 运行，用于一次性任务/作业。假设命令不需要 TTY，会忽略 -it 标志。当你只想运行一个命令并退出时使用。

### 容器挂载路径说明

```
容器内路径                    说明
~/.agents/skills/        skills CLI 默认安装路径
~/.config/opencode/skills/  OpenCode 默认扫描路径（全局配置）
```

只挂载 `~/.agents/skills/` 是因为 skills CLI 只往这个目录安装，OpenCode 会同时扫描两个目录。
