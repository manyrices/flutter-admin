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
- **后端**：部署在腾讯云 CloudBase 云托管（容器型），构建文件为
  [`backend/Dockerfile`](backend/Dockerfile)，服务配置见
  [`backend/cloudbaserc.json`](backend/cloudbaserc.json)。
  线上地址：`https://flutter-admin-api-356133-9-1258323932.sh.run.tcloudbase.com`
  （REST 在 `/api` 下，WebSocket 为 `wss://…/api/chat/ws` 和 `wss://…/api/live/ws`）。
  重新部署：

  ```bash
  cd backend
  tcb cloudrun deploy --port 8080 --min-num 0 --max-num 1 \
    --open-access-types PUBLIC \
    --env-params '{"HOST":"0.0.0.0","MOCK_QUIET":"1"}' --force --wait
  ```

- **前端调用线上 API**：把后端地址加 `/api` 写入仓库变量 `API_BASE_URL`，
  再手动触发 `Deploy Flutter Web to GitHub Pages` workflow（或推送 `frontend/`
  下的改动）。workflow 会通过 `--dart-define` 把地址编译进 Web 产物。
