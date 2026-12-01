# 作品展

培训班结课作品的展示入口，汇总智能巡检机器人仿真项目及其在线体验地址。前端使用 Vue 3、JavaScript 和 Element Plus，后端技术待定。

## 开发与构建

在 `frontend/` 中执行：

```bash
npm ci
npm run dev
npm run build
```

前端详细说明见 [frontend/README.md](frontend/README.md)。构建输出为 `frontend/dist/`，不提交到 Git。

## 部署文件

| 文件 | 用途 |
| --- | --- |
| `compose.yaml` | 启动展示网关，将 `frontend/dist/` 作为静态站点目录挂载。 |
| `nginx.conf` | 提供展示首页，将 `/g/<编号>/` 转发到对应的学员应用，并适配各应用的资源和 API 路径。 |
| `install-worker.sh` | 更新现有 `.10` 部署机上的前端产物与网关配置，包含配置检查、备份、失败回滚及健康检查。 |
| `install-frp.sh` | 为现有 FRP 客户端增加 `pg.talang.team` 路由，包含配置校验、备份与失败恢复。 |
| `patrol-showcase-origin.service` | 在 `.10` 上提供受来源网段限制的 FRP 内网入口，由 `install-worker.sh` 管理。 |

两个安装脚本服务于现有部署环境，需要保留以便更新或恢复。脚本使用的 IP、用户、目录和端口均为当前环境配置；其中 `install-worker.sh` 还依赖第 5 组应用的健康检查。它们不是通用安装程序。

`install-worker.sh` 接收一个已准备好的发布目录：

```text
发布目录/
├── compose.yaml
├── nginx.conf
├── patrol-showcase-origin.service
└── frontend/
    └── dist/
```

`install-frp.sh` 在已配置 FRP 的客户端上使用，依赖 `/etc/frp/frpc.toml`、备份目录以及 `frpc` 的校验、状态和热重载接口。FRP 凭据及服务器上的实际配置不放入本仓库。

根目录的旧静态首页已由 Vue 页面取代。当前页面入口为 `frontend/index.html`，部署时使用其构建产物。
