# EasyProject - 现代化协作与积分管理系统

EasyProject 是一款基于 Flutter 和 Manifest 框架构建的现代化项目协作与积分管理系统。它集成了任务管理、组织架构协作、以及灵活的积分奖励机制，旨在提升团队生产力并量化贡献。

---

## 🎨 项目亮点功能

### 1. 核心看板与任务管理
通过直观的仪表盘和列表，清晰管理您的个人待办事项和项目进度。支持任务状态流转（代办、进行中、已完成等）。
![Dashboard](./images/仪表板.png)
![Dashboard](./images/个人代办.png)
*图 1：核心看板视图，展示个人工作流与项目统计*

### 2. 精细化的项目/缺陷追踪
提供详尽的详情面板，支持富文本描述、操作历史记录、状态变更以及图片附件。

![Task Detail](./images/项目管理.png)
![Task Detail](./images/项目积分.png)
![Task Detail](./images/项目缺陷管理.png)
![Task Detail](./images/新建任务.png)
![Task Detail](./images/项目详情.png)
*图 2：深度任务追踪，记录每一次状态变更与讨论*

### 3. 多维度组织与项目空间
支持创建多个组织和项目，精细化管理成员权限（管理员、普通成员、观察员）。

![Organization](./images/个人中心.png)
*图 3：组织架构管理*

### 4. 灵活的积分计算引擎
项目的一大亮点，支持自定义积分计算公式。您可以根据任务类型、优先级及完成速度，量化团队成员的贡献。

![Points Formula](./images/积分公式.png)
![Points Formula](./images/积分公式管理.png)
*图 4：积分公式配置界面，支持自定义计算逻辑*

---

## 🏗️ 技术架构

项目采用了前后端分离的现代化架构：

### 前端 (Client)
- **框架**: [Flutter](https://flutter.dev/) (3.x)
- **状态管理**: [Riverpod](https://riverpod.dev/)
- **UI 组件**: 适配多种屏幕尺寸，支持桌面 (macOS) 和 Web 端。
- **关键库**: 
  - `flutter_quill`: 富文本编辑器
  - `flutter_adaptive_scaffold`: 多端自适应布局
  - `http`: 异步 API 通信

### 后端 (Server)
- **引擎**: [Manifest](https://manifest.build/) (基于 Node.js)
- **数据库**: PostgreSQL (运行于 Docker 容器)
- **核心逻辑**: 通过 `manifest.yml` 声明式定义实体（Users, Organizations, Projects, Tasks, Points Formulas），极速实现 RESTful API 和管理控制台。

---

## 🚀 快速开始

### 1. 环境准备
确保您的计算机已安装以下工具：
- [Docker](https://www.docker.com/) & Docker Compose
- [Flutter SDK](https://docs.flutter.dev/get-started/install)
- [Node.js](https://nodejs.org/) (推荐 v18+)

### 2. 启动数据库
在项目根目录下找到 `docker-compose.yml`：
```bash
docker-compose up -d
```

### 3. 启动后端
进入 `server` 目录并启动：
```bash
cd server
npm install
npm start
```
*后台管理面板地址: http://localhost:1111*

### 4. 启动前端
进入 `client/client` 目录：

**作为 macOS 桌面应用运行：**
```bash
cd client
flutter pub get
flutter run -d macos
```

**作为 Web 应用运行：**
```bash
flutter run -d chrome --web-port 8080
```

---

## 📅 路线图
- [x] 核心项目与任务模块
- [x] 多组织协作模式
- [x] 动态积分公式计算
- [ ] 数据分析可视化报表
- [ ] 自动化通知提醒
