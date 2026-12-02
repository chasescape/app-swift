# 用 Docker 启动项目

Docker Desktop 就是带鲸鱼图标的软件。它负责在隔离环境中启动前端和后端，这样不需要手动安装 Node.js、Python 和项目依赖。

## 第一次使用

1. 安装 [Docker Desktop for Mac](https://www.docker.com/products/docker-desktop/)。Apple 芯片电脑选择 Apple silicon 版本。
2. 打开 Docker Desktop，等顶部菜单栏的鲸鱼图标显示 Docker 正在运行。
3. 打开项目中的 `.env`，确认第一行已经填写 Tushare Token。
4. 在项目目录执行：

```bash
docker compose up --build
```

第一次需要下载和构建运行环境，可能要几分钟。看到 `frontend` 和 `backend` 都启动后，访问：

```text
http://127.0.0.1:5173
```

## 以后启动和停止

后台启动：

```bash
docker compose up -d
```

停止：

```bash
docker compose down
```

查看运行状态：

```bash
docker compose ps
```

查看后端日志：

```bash
docker compose logs -f backend
```

代码或依赖发生变化后重新构建：

```bash
docker compose up -d --build
```

## 数据放在哪里

SQLite 数据库仍保存在项目的 `backend/data/app.db`。Docker 只是使用这个目录，不会把数据库关在容器内部，所以执行 `docker compose down` 或重新构建不会删除行情缓存和 Notebook。

`.env` 不会被复制进镜像，只在启动后端时读取。不要把 `.env` 上传到 Git 或发给别人。

## 备份

先停止服务，再复制数据库文件：

```bash
docker compose down
cp backend/data/app.db backend/data/app-backup.db
```

## 常见问题

- 提示 `docker: command not found`：Docker Desktop 尚未安装，或安装后没有重新打开终端。
- 打不开网页：先运行 `docker compose ps`，确认两个服务都是运行状态。
- 修改 Token 后没有生效：运行 `docker compose restart backend`。
- 5173 端口被占用：先停止本机正在运行的 Vite，或把 `docker-compose.yml` 中的 `5173:80` 改为 `5174:80`。
