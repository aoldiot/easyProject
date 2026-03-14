# EasyProject 部署指南

## 概述

本文档详细说明如何部署 EasyProject 应用程序，包括开发环境搭建、生产环境部署和运维管理。

## 系统要求

### 开发环境

- **Flutter SDK**: 3.0.0 或更高版本
- **Dart SDK**: 2.17.0 或更高版本
- **Node.js**: 16.0.0 或更高版本（用于 Web 构建）
- **Docker**: 20.10.0 或更高版本
- **Docker Compose**: 2.0.0 或更高版本

### 生产环境

- **服务器**: Ubuntu 20.04 LTS 或更高版本
- **内存**: 最少 4GB RAM
- **存储**: 最少 20GB 可用空间
- **网络**: 稳定的互联网连接

## 开发环境搭建

### 1. 安装 Flutter

```bash
# 下载 Flutter SDK
wget https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_3.16.0-stable.tar.xz

# 解压到目标目录
tar xf flutter_linux_3.16.0-stable.tar.xz -C /opt/

# 添加到 PATH
echo 'export PATH="$PATH:/opt/flutter/bin"' >> ~/.bashrc
source ~/.bashrc

# 验证安装
flutter doctor
```

### 2. 安装 Appwrite

```bash
# 克隆 Appwrite 仓库
git clone https://github.com/appwrite/appwrite.git
cd appwrite

# 启动 Appwrite 服务
docker-compose up -d

# 验证服务状态
docker-compose ps
```

### 3. 配置 Appwrite

1. **访问控制台**: `http://localhost:80`
2. **创建项目**: 
   - 项目名称: `EasyProject`
   - 项目ID: `68ca919e0002078d9b9c`
3. **创建数据库**: `project_management`
4. **创建集合**:
   - `users` - 用户表
   - `tenants` - 租户表
   - `projects` - 项目表
   - `tasks` - 任务表

### 4. 配置集合属性

#### users 集合属性

| 属性名 | 类型 | 大小 | 必填 | 默认值 |
|--------|------|------|------|--------|
| name | String | 128 | ✅ | - |
| username | String | 128 | ✅ | - |
| phone | String | 20 | ✅ | - |
| password | String | 255 | ✅ | - |
| departmentId | String | 50 | ❌ | - |
| avatar | String | 10 | ❌ | - |
| email | String | 255 | ❌ | - |
| role | String | 50 | ❌ | 成员 |
| isActive | Boolean | - | ❌ | true |
| tenantId | String | 50 | ✅ | - |
| createTime | String | 50 | ✅ | - |
| updateTime | String | 50 | ✅ | - |

#### tenants 集合属性

| 属性名 | 类型 | 大小 | 必填 | 默认值 |
|--------|------|------|------|--------|
| name | String | 128 | ✅ | - |
| code | String | 50 | ✅ | - |
| description | String | 500 | ❌ | - |
| isActive | Boolean | - | ✅ | true |
| createTime | String | 50 | ✅ | - |
| updateTime | String | 50 | ✅ | - |

#### projects 集合属性

| 属性名 | 类型 | 大小 | 必填 | 默认值 |
|--------|------|------|------|--------|
| name | String | 128 | ✅ | - |
| description | String | 1000 | ❌ | - |
| projectLead | String | 50 | ❌ | - |
| startTime | String | 50 | ❌ | - |
| endTime | String | 50 | ❌ | - |
| members | String[] | - | ❌ | [] |
| status | String | 50 | ❌ | - |
| priority | String | 50 | ❌ | - |
| tenantId | String | 50 | ✅ | - |
| teamId | String | 50 | ❌ | - |
| createTime | String | 50 | ✅ | - |
| updateTime | String | 50 | ✅ | - |

#### tasks 集合属性

| 属性名 | 类型 | 大小 | 必填 | 默认值 |
|--------|------|------|------|--------|
| title | String | 255 | ✅ | - |
| description | String | 1000 | ❌ | - |
| projectId | String | 50 | ✅ | - |
| assignee | String | 50 | ❌ | - |
| startTime | String | 50 | ❌ | - |
| endTime | String | 50 | ❌ | - |
| priority | String | 20 | ❌ | - |
| status | String | 20 | ❌ | - |
| tenantId | String | 50 | ✅ | - |
| teamId | String | 50 | ❌ | - |
| createTime | String | 50 | ✅ | - |
| updateTime | String | 50 | ✅ | - |

### 5. 配置索引

为以下字段创建索引以提高查询性能：

#### users 集合索引
- `phone` (唯一索引)
- `tenantId` (普通索引)

#### projects 集合索引
- `tenantId` (普通索引)
- `teamId` (普通索引)
- `projectLead` (普通索引)

#### tasks 集合索引
- `projectId` (普通索引)
- `assignee` (普通索引)
- `tenantId` (普通索引)
- `teamId` (普通索引)

### 6. 配置权限

#### 数据库权限
- **读取**: 认证用户
- **写入**: 认证用户
- **删除**: 认证用户

#### 集合权限
- **users**: 用户只能读写自己的记录
- **tenants**: 用户只能读写自己的租户
- **projects**: 用户只能读写自己的项目和团队项目
- **tasks**: 用户只能读写自己的任务和团队任务

## 生产环境部署

### 1. 服务器准备

```bash
# 更新系统
sudo apt update && sudo apt upgrade -y

# 安装必要工具
sudo apt install -y curl wget git nginx certbot python3-certbot-nginx

# 安装 Docker
curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh
sudo usermod -aG docker $USER

# 安装 Docker Compose
sudo curl -L "https://github.com/docker/compose/releases/download/v2.20.0/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
sudo chmod +x /usr/local/bin/docker-compose
```

### 2. 部署 Appwrite

```bash
# 创建应用目录
sudo mkdir -p /opt/easyproject
cd /opt/easyproject

# 克隆 Appwrite
sudo git clone https://github.com/appwrite/appwrite.git
cd appwrite

# 配置环境变量
sudo cp .env.example .env
sudo nano .env
```

**环境变量配置**:
```env
# Appwrite 配置
_APP_ENV=production
_APP_WORKER_PER_CORE=6
_APP_REDIS_HOST=redis
_APP_REDIS_PORT=6379
_APP_REDIS_USER=
_APP_REDIS_PASS=
_APP_REDIS_DB=0

# 数据库配置
_APP_DB_HOST=mariadb
_APP_DB_PORT=3306
_APP_DB_USER=user
_APP_DB_PASS=password
_APP_DB_SCHEMA=appwrite

# 存储配置
_APP_STORAGE_DEVICE=local
_APP_STORAGE_S3_ACCESS_KEY=
_APP_STORAGE_S3_SECRET=
_APP_STORAGE_S3_BUCKET=
_APP_STORAGE_S3_REGION=

# 域名配置
_APP_DOMAIN=your-domain.com
_APP_DOMAIN_TARGET=your-domain.com
```

```bash
# 启动服务
sudo docker-compose up -d

# 验证服务状态
sudo docker-compose ps
```

### 3. 配置 Nginx

```bash
# 创建 Nginx 配置
sudo nano /etc/nginx/sites-available/easyproject
```

**Nginx 配置**:
```nginx
server {
    listen 80;
    server_name your-domain.com;

    location / {
        proxy_pass http://localhost:80;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
```

```bash
# 启用站点
sudo ln -s /etc/nginx/sites-available/easyproject /etc/nginx/sites-enabled/
sudo nginx -t
sudo systemctl reload nginx
```

### 4. 配置 SSL 证书

```bash
# 使用 Let's Encrypt 获取 SSL 证书
sudo certbot --nginx -d your-domain.com

# 自动续期
sudo crontab -e
# 添加以下行
0 12 * * * /usr/bin/certbot renew --quiet
```

### 5. 部署 Flutter 应用

```bash
# 克隆项目
git clone https://github.com/your-username/easyproject.git
cd easyproject

# 安装依赖
flutter pub get

# 构建 Web 应用
flutter build web --release

# 部署到 Nginx
sudo cp -r build/web/* /var/www/html/
```

## 环境配置

### 开发环境

```dart
// lib/services/appwrite_service.dart
static const String projectId = '68ca919e0002078d9b9c';
static const String endpoint = 'http://127.0.0.1/v1';
static const String databaseId = 'project_management';

void init() {
  _client = Client()
      .setEndpoint(endpoint)
      .setProject(projectId)
      .setSelfSigned(status: true); // 开发环境
}
```

### 生产环境

```dart
// lib/services/appwrite_service.dart
static const String projectId = 'your-production-project-id';
static const String endpoint = 'https://your-domain.com/v1';
static const String databaseId = 'project_management';

void init() {
  _client = Client()
      .setEndpoint(endpoint)
      .setProject(projectId)
      .setSelfSigned(status: false); // 生产环境
}
```

## 监控和日志

### 1. 应用监控

```bash
# 安装监控工具
sudo apt install -y htop iotop nethogs

# 监控系统资源
htop
iotop
nethogs
```

### 2. 日志管理

```bash
# 查看 Appwrite 日志
sudo docker-compose logs -f appwrite

# 查看 Nginx 日志
sudo tail -f /var/log/nginx/access.log
sudo tail -f /var/log/nginx/error.log

# 配置日志轮转
sudo nano /etc/logrotate.d/easyproject
```

**日志轮转配置**:
```
/var/log/easyproject/*.log {
    daily
    missingok
    rotate 52
    compress
    delaycompress
    notifempty
    create 644 www-data www-data
}
```

### 3. 性能监控

```bash
# 安装监控脚本
sudo nano /opt/easyproject/monitor.sh
```

**监控脚本**:
```bash
#!/bin/bash

# 检查服务状态
check_service() {
    if systemctl is-active --quiet $1; then
        echo "$1 is running"
    else
        echo "$1 is not running"
        # 发送告警邮件
        echo "Service $1 is down" | mail -s "Service Alert" admin@your-domain.com
    fi
}

# 检查磁盘空间
check_disk() {
    usage=$(df / | awk 'NR==2 {print $5}' | sed 's/%//')
    if [ $usage -gt 80 ]; then
        echo "Disk usage is high: $usage%"
        # 发送告警邮件
        echo "Disk usage is $usage%" | mail -s "Disk Alert" admin@your-domain.com
    fi
}

# 检查内存使用
check_memory() {
    usage=$(free | awk 'NR==2{printf "%.0f", $3*100/$2}')
    if [ $usage -gt 80 ]; then
        echo "Memory usage is high: $usage%"
        # 发送告警邮件
        echo "Memory usage is $usage%" | mail -s "Memory Alert" admin@your-domain.com
    fi
}

# 执行检查
check_service nginx
check_service docker
check_disk
check_memory
```

```bash
# 设置定时任务
sudo crontab -e
# 添加以下行（每5分钟检查一次）
*/5 * * * * /opt/easyproject/monitor.sh
```

## 备份和恢复

### 1. 数据库备份

```bash
# 创建备份脚本
sudo nano /opt/easyproject/backup.sh
```

**备份脚本**:
```bash
#!/bin/bash

BACKUP_DIR="/opt/backups"
DATE=$(date +%Y%m%d_%H%M%S)

# 创建备份目录
mkdir -p $BACKUP_DIR

# 备份数据库
docker exec appwrite-mariadb mysqldump -u root -ppassword appwrite > $BACKUP_DIR/database_$DATE.sql

# 备份文件
tar -czf $BACKUP_DIR/files_$DATE.tar.gz /opt/easyproject/appwrite/storage

# 删除7天前的备份
find $BACKUP_DIR -name "*.sql" -mtime +7 -delete
find $BACKUP_DIR -name "*.tar.gz" -mtime +7 -delete
```

### 2. 自动备份

```bash
# 设置定时备份（每天凌晨2点）
sudo crontab -e
# 添加以下行
0 2 * * * /opt/easyproject/backup.sh
```

### 3. 恢复数据

```bash
# 恢复数据库
docker exec -i appwrite-mariadb mysql -u root -ppassword appwrite < /opt/backups/database_20241201_020000.sql

# 恢复文件
tar -xzf /opt/backups/files_20241201_020000.tar.gz -C /
```

## 安全配置

### 1. 防火墙设置

```bash
# 配置 UFW 防火墙
sudo ufw enable
sudo ufw allow ssh
sudo ufw allow 80
sudo ufw allow 443
sudo ufw deny 3306  # 禁止外部访问数据库
```

### 2. SSH 安全

```bash
# 禁用 root 登录
sudo nano /etc/ssh/sshd_config
# 设置 PermitRootLogin no

# 使用密钥认证
ssh-keygen -t rsa -b 4096
ssh-copy-id user@server

# 重启 SSH 服务
sudo systemctl restart ssh
```

### 3. 应用安全

```bash
# 设置文件权限
sudo chown -R www-data:www-data /var/www/html
sudo chmod -R 755 /var/www/html

# 隐藏敏感文件
echo "Deny from all" | sudo tee /var/www/html/.env
```

## 故障排除

### 1. 常见问题

**问题**: Appwrite 服务无法启动
```bash
# 检查日志
sudo docker-compose logs appwrite

# 检查端口占用
sudo netstat -tlnp | grep :80

# 重启服务
sudo docker-compose restart
```

**问题**: 数据库连接失败
```bash
# 检查数据库状态
sudo docker-compose ps mariadb

# 检查数据库日志
sudo docker-compose logs mariadb

# 重启数据库
sudo docker-compose restart mariadb
```

**问题**: Nginx 502 错误
```bash
# 检查 Nginx 配置
sudo nginx -t

# 检查后端服务
sudo docker-compose ps

# 重启 Nginx
sudo systemctl restart nginx
```

### 2. 性能优化

```bash
# 优化 Nginx 配置
sudo nano /etc/nginx/nginx.conf
```

**Nginx 优化配置**:
```nginx
worker_processes auto;
worker_connections 1024;

http {
    gzip on;
    gzip_types text/plain text/css application/json application/javascript text/xml application/xml application/xml+rss text/javascript;
    
    client_max_body_size 10M;
    
    upstream appwrite {
        server localhost:80;
    }
    
    server {
        listen 80;
        server_name your-domain.com;
        
        location / {
            proxy_pass http://appwrite;
            proxy_set_header Host $host;
            proxy_set_header X-Real-IP $remote_addr;
            proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
            proxy_set_header X-Forwarded-Proto $scheme;
        }
    }
}
```

## 更新和维护

### 1. 应用更新

```bash
# 拉取最新代码
cd /opt/easyproject
git pull origin main

# 重新构建应用
flutter build web --release

# 部署更新
sudo cp -r build/web/* /var/www/html/
```

### 2. Appwrite 更新

```bash
# 更新 Appwrite
cd /opt/easyproject/appwrite
git pull origin main

# 重新构建镜像
sudo docker-compose build

# 重启服务
sudo docker-compose up -d
```

### 3. 系统更新

```bash
# 更新系统包
sudo apt update && sudo apt upgrade -y

# 重启服务
sudo systemctl restart nginx
sudo docker-compose restart
```

---

*最后更新: 2024年12月*
*版本: 1.0.0*
