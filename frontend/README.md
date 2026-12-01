# 作品展前端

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

`public/design-runtime.js` 由 HTML 直接加载，再通过浏览器原生模块加载设计资源。不要在 Vue 源码中直接 import `public/assets/` 下的 JS；Vite 开发模式会拒绝这类导入。

## 目录与后端接入

- `src/views/` 放页面，`src/components/` 放通用组件。
- `src/services/projects.js` 是作品数据访问入口，页面只调用 `getProjects()`。
- `public/data/projects.json` 保存当前公开报名资料快照，作品上线后更新对应的 `status` 和 `demoUrl`。
- `src/styles/` 放站点主题和响应式样式。

当前数据来自公开报名 PR，按提交者去重，当前 16 组已上线，PR #13 因镜像拉取失败暂待接入。同一提交者重复报名时只展示一份；罗德岛特勤小队的展示资料关联最新 PR #27，运行镜像使用其 PR #18 的有效摘要，入口为 `/g/18/`。首屏可切换预览作品资料；列表支持状态筛选、搜索、排序与分页，点击标题或作品介绍查看完整内容。

常规桌面每页显示 6 组作品，平板每页显示 4 组，手机和高度较低的桌面窗口每页显示 3 组。筛选、搜索或排序变化后自动回到第一页。

`public/assets/` 是本页实际使用的 design-taste-frontend 样式和动效模块；`public/fonts/` 保存本地字体及 OFL 许可证，页面不依赖外部字体请求。设计检查记录位于 `.taste-skill/`，不随 `dist/` 发布。

后端技术待定。后续 API 返回与 JSON 相同的 `{ updatedAt, projects }` 结构，可在构建环境设置 `VITE_PROJECTS_API_URL=/api/projects`。该变量会进入前端产物，只填写公开接口地址。接口字段见 `src/services/projects.js` 中的 JSDoc。

后续功能包括后台录入、发布状态和展示顺序管理。
