# 巡检实验室展示前端

Vue 3、JavaScript、Vite 和 Element Plus。用于 `pg.talang.team` 的培训班结课作品展示。

## 本地运行

使用 Node.js 20.19+ 或 22.12+。

```bash
cd frontend
npm ci
npm run dev
```

打开终端显示的本地地址。开发服务器将 `/g/` 请求转发到现有公网入口，可直接体验已上线作品。

```bash
npm run build
npm run preview
```

`dist/` 是可独立部署的静态产物。正式网关需要提供整个 `dist/` 目录，并保留 `/g/` 的应用转发规则。

## 目录与后端接入

- `src/views/` 放页面，`src/components/` 放通用组件。
- `src/services/projects.js` 是作品数据访问入口，页面只调用 `getProjects()`。
- `public/data/projects.json` 保存当前公开报名资料快照，作品上线后更新对应的 `status` 和 `demoUrl`。
- `src/styles/` 放站点主题和响应式样式。

当前数据来自公开报名 PR，按提交者去重，仅 PR #5 标记为已上线。图片式地图是入口页面的示意插画。

后端技术待定。后续 API 返回与 JSON 相同的 `{ updatedAt, projects }` 结构，可在构建环境设置 `VITE_PROJECTS_API_URL=/api/projects`。该变量会进入前端产物，只填写公开接口地址。接口字段见 `src/services/projects.js` 中的 JSDoc。

后续功能包括后台录入、发布状态和展示顺序管理。
