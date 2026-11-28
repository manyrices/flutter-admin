# flutter-admin

Flutter 管理端 + Node Mock API 的 monorepo。

## 目录结构

| 目录 | 说明 |
| --- | --- |
| [`frontend/`](frontend/) | Flutter 应用，Web 版部署在 GitHub Pages |
| [`backend/`](backend/) | 零依赖 Node Mock API（REST + WebSocket），详见 [`backend/README.md`](backend/README.md) |

## 本地运行

后端（Node >= 20.11）：

```bash
cd backend
npm install
npm start          # http://127.0.0.1:3000
```

前端：

```bash
cd frontend
flutter pub get
flutter run -d chrome
```

前端默认请求 `http://127.0.0.1:3000/api`。可通过编译参数指定其他地址：

```bash
flutter run -d chrome --dart-define=API_BASE_URL=https://your-api.example.com/api
```

## 部署

- **前端**：推送到 `master` 后，GitHub Actions 自动构建并发布到
  <https://manyrices.github.io/flutter-admin/>（workflow 见
  [`.github/workflows/deploy-web.yml`](.github/workflows/deploy-web.yml)）。
  线上 API 地址来自仓库变量 `API_BASE_URL`；修改后手动触发一次 workflow。
- **后端**：用 [Render](https://render.com) 按 [`render.yaml`](render.yaml) 创建
  Web Service（免费层，`rootDir: backend`，已设置 `HOST=0.0.0.0`）。
  部署完成后把服务地址（形如 `https://flutter-admin-api.onrender.com/api`）
  写入仓库变量 `API_BASE_URL`，再重新部署前端。
