# Gitea CI/CD 环境部署指南

## 📋 概述

这是一个完整的 Gitea CI/CD 环境，包含：
- **Gitea**: Git 代码托管平台（自托管 GitHub 替代方案）
- **MariaDB**: 数据库服务
- **act_runner**: Gitea Actions 运行器
- **Nginx**: 反向代理和负载均衡

## 🚀 快速开始

### 前置要求
- Docker 和 Docker Compose 已安装
- 足够的磁盘空间（建议至少 10GB）

### 部署步骤

```bash
# 1. 进入项目目录
cd /home/zhengzongwei/work/apps/cicd

# 2. 检查并配置环境变量
# 重要：请修改 .env 中的默认密码！
vi .env

# 3. 构建镜像并启动服务
./build_and_deploy.sh

# 4. 检查服务健康状态
./health_check.sh
```

## 📚 脚本说明

### 主要脚本

| 脚本 | 功能 |
|------|------|
| `build_and_deploy.sh` | 构建 Gitea 镜像并部署所有服务 |
| `health_check.sh` | 检查服务健康状态 |
| `config/generate-env.sh` | 从 YAML 配置生成环境变量 |

### build_and_deploy.sh 用法

```bash
./build_and_deploy.sh         # 完整部署（默认）
./build_and_deploy.sh build   # 只构建镜像
./build_and_deploy.sh run     # 只运行服务（假设镜像已构建）
./build_and_deploy.sh clean   # 停止服务并清理资源
./build_and_deploy.sh status  # 查看服务状态
./build_and_deploy.sh logs    # 查看服务日志
./build_and_deploy.sh doctor  # 收集诊断信息
./build_and_deploy.sh help    # 显示帮助信息
```

### health_check.sh 用法

```bash
./health_check.sh  # 检查所有服务状态
```

检查内容：
- ✅ 容器运行状态
- ✅ 服务端口连通性
- ✅ Gitea API 响应
- ✅ 磁盘空间
- ✅ Docker 资源使用
- ✅ 错误日志分析

## 🔧 配置说明

### 环境变量 (.env)

```bash
# 通用配置
BASE_PATH=/data/apps/cicd          # 基础路径
DOMAIN=code.dev.com                # 域名

# MariaDB 配置
MARIADB_TAG=12.1.2-noble           # 镜像版本
MARIADB_PORT=16130                 # 宿主机端口
MARIADB_ROOT_PASSWORD=xxx          # ⚠️ 请修改默认密码
MARIADB_PASSWORD=xxx               # ⚠️ 请修改默认密码

# Gitea 配置
GITEA_VERSION=1.25.3              # 镜像版本
GITEA_PORT=9527                    # Web 端口
GITEA_SSH_PORT=9528                # SSH 端口
GITEA_ADMIN_PASSWORD=xxx          # ⚠️ 请修改默认密码

# Act Runner 配置
GITEA_RUNNER_REGISTRATION_TOKEN=xxx  # ⚠️ 首次部署后需从 Gitea 获取

# Nginx 配置
NGINX_PORT=80                      # HTTP 端口
NGINX_SSL_PORT=443                 # HTTPS 端口
NGINX_SSH_PORT=2222                # Nginx 转发 SSH 端口
```

### 自定义 Gitea 镜像

Dockerfile 预装了以下工具：
- asciidoctor - AsciiDoc 文档渲染
- pandoc - 通用文档转换器
- jupyter - Jupyter Notebook 支持

## 🌐 服务访问

部署成功后，可通过以下方式访问：

| 服务 | 地址 | 说明 |
|------|------|------|
| Gitea Web | http://localhost:9527 | Git 代码托管界面 |
| Gitea SSH | localhost:9528 | Git SSH 克隆 |
| MariaDB | localhost:16130 | 数据库连接 |
| Nginx HTTP | http://localhost:80 | Nginx Web 服务 |

### SSH 简化配置

为了避免每次使用 `-p 9528` 指定端口，可添加 SSH 配置：

```bash
mkdir -p ~/.ssh
cat >> ~/.ssh/config <<'EOF'
Host code.dev.com
  HostName localhost
  Port 9528
  User git
  IdentitiesOnly yes
EOF
chmod 600 ~/.ssh/config
```

之后可直接使用：
```bash
git clone git@code.dev.com:owner/repo.git
```

## 🔍 首次部署重要步骤

### 1. 修改 .env 中的密码

```bash
# 修改以下密码为强密码
MARIADB_ROOT_PASSWORD=YourStrongPassword
MARIADB_PASSWORD=YourStrongPassword
GITEA_ADMIN_PASSWORD=YourStrongPassword
```

### 2. 获取 Runner 注册 Token

```bash
# 等待服务启动完成
./health_check.sh

# 访问 http://localhost:9527
# 登录后进入：设置 -> Actions -> Runners
# 点击 "New Runner"，复制注册令牌

# 更新 .env
vi .env
# 修改：GITEA_RUNNER_REGISTRATION_TOKEN=你的令牌

# 重启 runner 容器
docker-compose restart act_runner
```

## 🛠️ 管理命令

### 容器管理

```bash
# 查看所有容器状态
docker-compose ps

# 查看特定服务日志
docker-compose logs -f gitea-server
docker-compose logs -f mariadb-cicd

# 重启服务
docker-compose restart gitea-server
docker-compose restart              # 重启所有服务

# 停止服务
docker-compose down                  # 停止所有容器
docker-compose stop <service>        # 停止特定服务

# 启动服务
docker-compose up -d                 # 启动所有服务
docker-compose up -d <service>       # 启动特定服务
```

### 数据管理

```bash
# 备份数据
cd /data/apps/cicd
tar -czf backup_$(date +%Y%m%d).tar.gz data/

# 恢复数据
tar -xzf backup_YYYYMMDD.tar.gz
```

### 清理资源

```bash
# 清理未使用的 Docker 资源
docker system prune -a --volumes

# 清理悬空镜像
docker image prune

# 清理未使用的卷
docker volume prune
```

## 🐛 故障排查

### 问题 1: 端口被占用

```bash
# 检查端口占用
sudo lsof -i :9527
sudo lsof -i :9528
sudo lsof -i :16130

# 修改 .env 中的端口配置
```

### 问题 2: 服务启动失败

```bash
# 查看详细日志
docker-compose logs -f

# 查看特定容器日志
docker logs -f gitea-server
docker logs -f mariadb-cicd

# 使用 doctor 命令收集诊断信息
./build_and_deploy.sh doctor
```

### 问题 3: Runner 无法连接

```bash
# 检查 runner 配置
docker exec act_runner cat /data/config.yaml

# 检查 runner 日志
docker logs act_runner

# 重新注册 runner（获取新 token 后）
docker-compose stop act_runner
docker-compose rm -f act_runner
# 更新 .env 中的 GITEA_RUNNER_REGISTRATION_TOKEN
docker-compose up -d act_runner
```

### 问题 4: 数据库连接失败

```bash
# 检查数据库是否就绪
docker exec mariadb-cicd mysql -uroot -p -e "SELECT 1"

# 查看 Gitea 配置
docker exec gitea-server cat /etc/gitea/app.ini
```

## 📈 监控和维护

### 定期任务

```bash
# 每周健康检查
./health_check.sh

# 清理 Docker 资源（每月）
docker system prune -a --volumes

# 备份数据（每周）
cd /data/apps/cicd
tar -czf backup_$(date +%Y%m%d).tar.gz data/
find /data/apps/cicd/backup_*.tar.gz -mtime +30 -delete
```

### 日志轮转

```bash
# 配置日志轮转（可选）
sudo vi /etc/logrotate.d/docker-compose
```

## 🔒 安全建议

1. **修改默认密码** - 部署后立即修改所有默认密码
2. **使用 HTTPS** - 配置 SSL 证书
3. **防火墙设置** - 只开放必要端口
4. **定期备份** - 定期备份数据和配置
5. **更新镜像** - 定期更新容器镜像版本
6. **限制访问** - 使用 VPN 或 IP 白名单

## 📞 获取帮助

```bash
# 查看脚本帮助
./build_and_deploy.sh help
./health_check.sh

# 查看部署日志
tail -f /data/apps/cicd/logs/deploy.log
```

## 📄 许可证

MIT License