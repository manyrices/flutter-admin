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


