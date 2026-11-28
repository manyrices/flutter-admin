# nullmock

零依赖的 IM Mock API 服务，直接读取目录下的 JSON 数据，为前端联调提供用户列表、会话摘要、消息分页、发送消息、已读、搜索、视频列表等接口。

- 无需安装依赖，Node.js ≥ 20.11
- 支持 CORS，浏览器直接调用
- 支持分页 / 游标、请求延迟、模拟错误
- 修改 JSON 文件后自动重载
- 写入接口只改内存，调用重置接口即可恢复原始数据

## 快速开始

```bash
npm start        # 启动服务，默认 http://127.0.0.1:3000
npm run dev      # 开发模式，src 变化时自动重启
npm test         # 运行接口测试
```

启动后可以先访问：

```bash
curl http://127.0.0.1:3000/api/health
curl "http://127.0.0.1:3000/api/users?page=1&pageSize=5&compact=1"
curl http://127.0.0.1:3000/api/sessions
curl "http://127.0.0.1:3000/api/sessions/session_10086/messages?limit=10"
curl http://127.0.0.1:3000/video/all
```

## 目录结构

```text
nullmock/
├── user_list_data.json     # 用户列表，40 条原始用户对象
├── chat_message_data.json  # 聊天会话，session_10086，20 条消息
├── video_data.json         # 视频地址列表，11 条
├── order.json              # 订单数据，data 数组共 20 条
├── server.js               # 启动入口
├── src/
│   ├── app.js              # HTTP 路由与服务创建
│   ├── ws.js               # 零依赖 WebSocket 集线器（握手、帧编解码、广播）
│   ├── store.js            # 数据加载、查询、写入、文件监听
│   ├── http.js             # 响应、参数、请求体等工具
│   └── errors.js           # ApiError
└── test/api.test.js        # node:test 接口测试
```

## 配置

| 环境变量 | 默认值 | 说明 |
| --- | --- | --- |
| `PORT` | `3000` | 监听端口 |
| `HOST` | `127.0.0.1` | 监听地址；真机/局域网调试可设为 `0.0.0.0` |
| `USERS_FILE` | `user_list_data.json` | 用户数据文件 |
| `CHAT_FILE` | `chat_message_data.json` | 聊天数据文件 |
| `VIDEO_FILE` | `video_data.json` | 视频地址文件（可不存在） |
| `ORDER_FILE` | `order.json` | 订单数据文件（可不存在） |
| `MOCK_QUIET` | 未设置 | 设为 `1` 关闭请求日志 |

```bash
PORT=8080 HOST=0.0.0.0 npm start
```

聊天文件支持两种格式：单个会话对象，或会话对象数组（数组即多个会话）。

## 响应格式

成功：

```json
{ "code": 0, "message": "ok", "data": {} }
```

失败（HTTP 状态码同步为错误码）：

```json
{ "code": 404, "message": "用户不存在: 123", "data": null }
```

## 接口一览

| 方法 | 路径 | 说明 |
| --- | --- | --- |
| GET | `/` | 接口目录与数据概况 |
| GET | `/api/health` | 健康检查 |
| GET | `/api/users` | 用户列表，支持搜索、分页、排序 |
| GET | `/api/users/:uid` | 单个用户原始对象 |
| POST | `/api/users/page` | 用户分页查询，支持 nickname 过滤（user_list_data.json） |
| GET | `/api/me?sessionId=` | 当前登录用户 |
| GET | `/api/sessions` | 会话摘要列表 |
| GET | `/api/sessions/:sessionId` | 单个会话摘要 |
| GET | `/api/sessions/:sessionId/messages` | 消息分页 |
| POST | `/api/sessions/:sessionId/messages` | 发送消息（内存） |
| POST | `/api/sessions/:sessionId/read` | 标记已读（内存） |
| GET | `/api/search?keyword=` | 同时搜索用户和消息 |
| GET | `/api/unread/count` | 会话未读消息数量 |
| POST | `/api/chat/send` | 发送聊天消息，稍作变化后经 WebSocket 广播 |
| WS | `/api/chat/ws` | 聊天消息推送（WebSocket） |
| POST | `/api/live/send` | 发送直播评论，经直播 WebSocket 返回自动回复 |
| WS | `/api/live/ws` | 直播文字互动，每 3 秒循环推送一条评论 |
| GET | `/api/videos` | 视频地址列表（包装结构） |
| GET | `/api/videos/page` | 随机生成的视频信息分页（封面 / 时长 / 点赞 / 评论） |
| GET | `/video/all` | 视频地址列表（裸数组，前端约定路径） |
| POST | `/api/order` | 订单分页查询，支持 name 过滤（order.json） |
| POST | `/api/admin/reset` | 从文件重置内存数据 |

### 用户列表

```http
GET /api/users?keyword=&page=1&pageSize=20&followStatus=&sort=nickname&compact=1
```

| 参数 | 说明 |
| --- | --- |
| `keyword` / `q` | 匹配昵称、抖音号、short_id、uid、签名 |
| `page` | 页码，从 1 开始，默认 1 |
| `pageSize` | 每页条数，1–100，默认 20 |
| `followStatus` | 按 `follow_status` 过滤，如 `1` |
| `sort` | `nickname` 按昵称排序，默认保持原顺序 |
| `compact` | `1` 时返回精简字段：`uid/nickname/avatar/signature/uniqueId/shortId/followStatus/followerStatus/isBlock/verifyReason` |

响应：

```json
{
  "code": 0,
  "message": "ok",
  "data": {
    "list": [],
    "total": 40,
    "page": 1,
    "pageSize": 20,
    "totalPages": 2,
    "hasMore": true
  }
}
```

不加 `compact=1` 时 `list` 返回原始抖音用户对象，包含 `avatar_thumb`、`avatar_small`、`follow_status` 等字段。头像地址取 `avatar_thumb.url_list[0]`，精简模式下已展开为 `avatar`。

### 用户分页查询

```http
POST /api/users/page
Content-Type: application/json

{ "pageIndex": 1, "pageSize": 10, "nickname": "安" }
```

| 字段 | 说明 |
| --- | --- |
| `pageIndex` | 页码，从 1 开始，默认 1 |
| `pageSize` | 每页条数，1–100，默认 10 |
| `nickname` | 可选，按 `nickname` 模糊过滤（不区分大小写，先过滤再分页） |

数据来自根目录 `user_list_data.json`，`list` 返回原始用户对象，响应格式：

```json
{
  "code": 0,
  "message": "ok",
  "data": {
    "pageIndex": 1,
    "pageSize": 10,
    "total": 40,
    "totalPages": 4,
    "list": []
  }
}
```

`total` / `totalPages` 为过滤后的统计；页码超出范围时 `list` 为空数组；编辑 `user_list_data.json` 保存后自动重载。

### 会话与消息

会话摘要包含：`sessionId`、`conversation`、`currentUserId`、`unreadCount`、`messageCount`、`lastMessage`、`updatedAt`、`paging`。

消息分页：

```http
GET /api/sessions/session_10086/messages?limit=20&before=msg_0010
GET /api/sessions/session_10086/messages?limit=20&after=msg_0020
```

- 不传游标：返回最新 `limit` 条。
- `before=<messageId>`：返回该消息之前的 `limit` 条，用于上拉加载历史。
- `after=<messageId>`：返回该消息之后的 `limit` 条，用于增量轮询。
- 返回的 `oldestCursor` / `latestCursor` 可直接用于下一次 `before` / `after`。
- `hasMore` 分别表示“还有更早的消息”或“还有更新的消息”。

```json
{
  "sessionId": "session_10086",
  "messages": [],
  "hasMore": true,
  "oldestCursor": "msg_0001",
  "latestCursor": "msg_0005",
  "total": 20
}
```

消息结构保持数据文件原样，`type` 支持 `text`、`image`、`emoji`、`system`、`voice`、`video`、`file`、`date_header`。

### 发送消息

```bash
curl -X POST http://127.0.0.1:3000/api/sessions/session_10086/messages \
  -H "Content-Type: application/json" \
  -d '{"type":"text","payload":{"text":"你好"},"replyToId":"msg_0020"}'
```

字段：

| 字段 | 必填 | 说明 |
| --- | --- | --- |
| `type` | 是 | 消息类型 |
| `payload` | 是 | 对象；`text` 类型必须含字符串 `payload.text` |
| `senderId` | 否 | 默认当前用户 `currentUserId` |
| `timestamp` | 否 | 毫秒时间戳，默认当前时间 |
| `status` | 否 | 默认 `sent` |
| `replyToId` | 否 | 必须指向已存在的消息 |

成功返回 `201`，`data` 为新建消息（自动生成 `msg_xxxx` id）。

消息只写入内存；调用下面的重置接口或修改 JSON 文件后即恢复。

### 标记已读

```http
POST /api/sessions/session_10086/read
Content-Type: application/json

{ "upTo": "msg_0018" }
```

- 不传 `upTo`：把会话中所有来自他人的未读消息标记为已读。
- 传 `upTo`：只标记该消息及更早的消息。

响应：`{ "updated": 1, "unreadCount": 0 }`。

未读判定：有 `senderId`、不是当前用户发送、`type !== "date_header"` 且 `status !== "read"`。

### 搜索

```http
GET /api/search?keyword=你好&limit=20
```

返回 `{ keyword, users, totalUsers, messages, totalMessages }`，`users` 为精简用户对象，`messages` 为 `{ sessionId, message }` 数组，按时间倒序。

### 模拟聊天对话（POST + WebSocket）

`POST /api/chat/send` 收到一条消息后，由 `mock_bot` 把它稍作变化（文本变为 `收到：xxx`，原文保留在 `payload.echo`），返回 `201`，同时通过 WebSocket 广播给所有连接 `ws://127.0.0.1:3000/api/chat/ws` 的客户端。

```bash
curl -X POST http://127.0.0.1:3000/api/chat/send \
  -H "Content-Type: application/json" \
  -d '{"text":"今天天气不错"}'
```

浏览器端接收推送：

```js
const ws = new WebSocket('ws://127.0.0.1:3000/api/chat/ws');
ws.onmessage = (event) => {
  const msg = JSON.parse(event.data);
  // { type: 'hello', data: { clientId, clients } }   连接成功后的欢迎事件
  // { type: 'message', data: { ... } }               POST 触发广播的消息
  // { type: 'ack', data: ... }                       客户端主动 send 后的回执
  console.log(msg);
};
```

广播的消息结构与 `chat_message_data.json` 中的消息一致：

```json
{
  "type": "message",
  "data": {
    "id": "msg_ws_0001",
    "type": "text",
    "senderId": "mock_bot",
    "timestamp": 1793164332400,
    "status": "sent",
    "replyToId": null,
    "payload": { "text": "收到：今天天气不错", "echo": "今天天气不错" }
  }
}
```

WebSocket 服务为零依赖手写实现（RFC 6455 握手与帧编解码），与 HTTP 接口共用同一端口。本地 mock 使用 `ws://`；如需 `wss://`（TLS），可放在带证书的 Nginx 反向代理之后。

### 模拟直播文字互动

连接 `ws://127.0.0.1:3000/api/live/ws` 后，无需发送任何请求，服务端会每 3 秒向所有已连接客户端循环广播一条中文评论。连接成功时会先收到 `hello` 事件，之后接收 `text` 事件：

```js
const liveWs = new WebSocket('ws://127.0.0.1:3000/api/live/ws');

liveWs.onmessage = (event) => {
  const message = JSON.parse(event.data);
  if (message.type === 'text') {
    console.log(message.data.senderId, message.data.payload.text);
  }
};
```

也可以调用发送接口，服务端会立即通过直播 WebSocket 向所有客户端广播 `收到：对应内容`：

```bash
curl -X POST http://127.0.0.1:3000/api/live/send \
  -H "Content-Type: application/json" \
  -d '{"text":"主播你好"}'
```

上面的请求会推送 `payload.text` 为 `收到：主播你好` 的文本消息。接口响应中的 `data` 与 WebSocket 推送的 `data` 相同。

文本消息示例：

```json
{
  "type": "text",
  "data": {
    "id": "msg_live_0001",
    "type": "text",
    "senderId": "live_user_01",
    "timestamp": 1793164332400,
    "status": "sent",
    "replyToId": null,
    "payload": { "text": "主播好，刚进直播间！" }
  }
}
```

### 视频列表

```http
GET /video/all
```

按前端约定直接返回裸数组，不套 `{ code, message, data }`：

```json
[
  "http://localhost/video/sea.mp4",
  "http://localhost/video/16.9.mp4",
  "..."
]
```

同时提供包装版本，便于和其他接口保持一致：

```http
GET /api/videos
```

```json
{ "code": 0, "message": "ok", "data": { "list": ["..."], "total": 11 } }
```

数据来自 `video_data.json`，编辑保存后自动重载。注意这里只提供地址列表，视频文件本身需要由静态资源服务（如 Nginx 或本地媒体服务）提供；如果希望本项目直接托管 mp4 并支持 Range 拖动播放，可以放一个 `video/` 目录后扩展静态文件路由。

### 视频信息分页（随机生成）

```http
GET /api/videos/page?pageIndex=1&pageSize=10
```

| 参数 | 说明 |
| --- | --- |
| `pageIndex` | 页码，从 1 开始，默认 1 |
| `pageSize` | 每页条数，1–100，默认 10 |

共 50 条视频信息，**每次请求都会重新随机生成**（分页统计固定为 50 条，但两次请求拿到的字段值不同）：

```json
{
  "code": 0,
  "message": "ok",
  "data": {
    "pageIndex": 1,
    "pageSize": 10,
    "total": 50,
    "totalPages": 5,
    "list": [
      {
        "id": "video_0001",
        "cover": "https://picsum.photos/seed/video_0001-43210/720/1280",
        "duration": 186,
        "likeCount": 128394,
        "commentCount": 2038
      }
    ]
  }
}
```

| 字段 | 说明 |
| --- | --- |
| `id` | `video_0001` ~ `video_0050` |
| `cover` | 封面图地址，picsum 随机图片，尺寸 720×1280 |
| `duration` | 视频时长，单位秒（5–600） |
| `likeCount` | 点赞数量（0–500000） |
| `commentCount` | 评论数量，不超过点赞数且最多 20000 |

### 订单分页查询

```http
POST /api/order
Content-Type: application/json

{ "pageIndex": 1, "pageSize": 10, "name": "张" }
```

| 字段 | 说明 |
| --- | --- |
| `pageIndex` | 页码，从 1 开始，默认 1 |
| `pageSize` | 每页条数，1–100，默认 10 |
| `name` | 可选，按商品名称 `items[].name` 模糊过滤，订单内任一商品命中即返回该订单（先过滤再分页） |

数据来自根目录 `order.json` 的 `data` 数组，响应格式：

```json
{
  "code": 0,
  "message": "ok",
  "data": {
    "pageIndex": 1,
    "pageSize": 10,
    "total": 20,
    "totalPages": 2,
    "list": []
  }
}
```

`total` / `totalPages` 为过滤后的统计；页码超出范围时 `list` 为空数组；编辑 `order.json` 保存后自动重载。

## 调试辅助参数

任意接口都可以附加：

| 参数 / 请求头 | 说明 |
| --- | --- |
| `_delay=800` / `X-Mock-Delay: 800` | 延迟 0–10000ms 返回，用于测试 loading 态 |
| `_status=500` / `X-Mock-Status: 500` | 直接返回 400–599 错误，用于测试错误态 |
| `_error=自定义文案` | 配合 `_status` 自定义错误 `message` |

```bash
curl "http://127.0.0.1:3000/api/users?_delay=2000"
curl "http://127.0.0.1:3000/api/sessions?_status=500&_error=服务开小差了"
```

## 数据热更新与重置

- 服务监听 `USERS_FILE`、`CHAT_FILE`、`VIDEO_FILE` 和 `ORDER_FILE`，保存文件后自动重新加载，控制台会输出提示。
- `POST /api/admin/reset`：立即从文件重新加载，丢弃所有内存写入。

```bash
curl -X POST http://127.0.0.1:3000/api/admin/reset
```

## 测试

```bash
npm test
```

测试覆盖分页搜索、游标翻页、消息写入与重置、已读、错误模拟、CORS 和参数校验。

## 部署

> 本仓库当前实际部署在**腾讯云 CloudBase 云托管（容器型）**，容器配置见
> [`Dockerfile`](Dockerfile)，部署命令和服务地址见根目录
> [`README.md`](../README.md)。下面的 Render 方案保留作为备选。

这个服务需要「长期运行的进程 + WebSocket」，不能用 Vercel / Netlify 这类纯 Serverless 函数（它们不支持任意路径的 WebSocket 升级和长连接）。推荐 **Render 免费 Web Service**：无需信用卡，自带 HTTPS/WSS。

### 1. 推到 GitHub

```bash
git init
git add .
git commit -m "nullmock backend"
git branch -M main
git remote add origin https://github.com/<你的账号>/<仓库名>.git
git push -u origin main
```

`video/` 约 51MB，单个文件最大 22MB，低于 GitHub 单文件 100MB 限制，不需要 Git LFS。

### 2. 在 Render 创建 Web Service

1. 注册 [render.com](https://render.com)（免费层不需要信用卡）。
2. New → Web Service → 选择刚推送的仓库。
3. Language 选 `Node`，Build Command 填 `npm install`，Start Command 填 `npm start`。
4. Plan 选 `Free`。
5. 环境变量：
   - `HOST=0.0.0.0` —— **必须**，默认的 `127.0.0.1` 在平台侧无法访问。
   - `MOCK_QUIET=1` —— 可选，关闭逐请求日志。
   - 不要手动设置 `PORT`，Render 会自动注入。
6. Create Web Service，等待部署完成，得到 `https://nullmock-xxxx.onrender.com`。

验证：

```bash
curl https://nullmock-xxxx.onrender.com/
curl https://nullmock-xxxx.onrender.com/api/users/raw
```

WebSocket 地址：`wss://nullmock-xxxx.onrender.com/api/chat/ws` 和 `wss://nullmock-xxxx.onrender.com/api/live/ws`。

### 3. 前端配置

| 本地 | 线上 |
| --- | --- |
| `http://127.0.0.1:3000` | `https://nullmock-xxxx.onrender.com` |
| `ws://127.0.0.1:3000/api/chat/ws` | `wss://nullmock-xxxx.onrender.com/api/chat/ws` |

- GitHub Pages 本身就是 HTTPS，后端必须用 `https` / `wss`，否则浏览器会按混合内容拦截。
- CORS 已对任意来源开放（`Access-Control-Allow-Origin: *`），`*.github.io` 可直接调用。
- `GET /api/videos` 会按当前请求的 Host 动态补全视频地址（替换写死的 `127.0.0.1`），本地和线上都能直接播放；视频响应允许浏览器缓存，减少重复下载。

### 4. 免费层限制（以官方文档为准）

- 15 分钟无流量后休眠，冷启动约 1 分钟；新 HTTP 请求或新 WebSocket 连接会唤醒。
- 已有 WebSocket 连接收到消息也算流量，不会因此休眠（2026-02 起的变更）。
- 每月 750 实例小时；7×24 约 744 小时，一个常驻服务刚好够用，休眠时不耗时长。
- 约 512MB 内存 / 0.1 CPU / 出站流量有限额。视频是流量大头，超出后可把 mp4 放到 Cloudflare R2（免费 10GB 存储、出站免费），只改 `video_data.json` 中的地址即可。
- 文件系统是临时的，重启、休眠或重新部署后回到仓库内容；本项目只读 JSON，不受影响。
- 前端需处理冷启动：首次请求/连接失败时重试，WebSocket 断开后自动重连（服务端每 30 秒发一次 ping 保持连接）。

> 若需要 7×24 不休眠，可改用 Oracle Cloud Always Free 虚拟机自建（需绑卡注册、自己运维），或用 Railway 付费额度；Fly.io 和 Koyeb 对新用户已无真正免费的常驻方案。
