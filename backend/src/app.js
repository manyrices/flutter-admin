import http from 'node:http';

import { ApiError } from './errors.js';
import {
  applyCors,
  intField,
  intParam,
  readJsonBody,
  sendError,
  sendJson,
  sendOk,
  sleep,
} from './http.js';
import * as store from './store.js';
import { streamVideoFile } from './videoDir.js';
import { WsHub } from './ws.js';

const WS_PATH = '/api/chat/ws';
const LIVE_WS_PATH = '/api/live/ws';
const BOT_SENDER_ID = 'mock_bot';

const LIVE_COMMENTS = [
  { senderId: 'live_user_01', text: '主播好，刚进直播间！' },
  { senderId: 'live_user_02', text: '这个画面也太清晰了吧' },
  { senderId: 'live_user_03', text: '哈哈哈，说得有意思' },
  { senderId: 'live_user_04', text: '已关注，期待下一场直播' },
  { senderId: 'live_user_05', text: '可以再看一遍刚才的操作吗？' },
  { senderId: 'live_user_06', text: '学到了，感谢分享' },
  { senderId: 'live_user_07', text: '直播间的朋友们大家好' },
  { senderId: 'live_user_08', text: '今天的主题很实用' },
  { senderId: 'live_user_09', text: '点赞支持一下 👍' },
  { senderId: 'live_user_10', text: '有问题可以直接在评论区交流吗？' },
  { senderId: 'live_user_11', text: '需要注意的是，ShadInput 组件本身的构造参数中，文档里明确列出的主要是 selectionColor（选中文本的高亮色），关于光标颜色，主要是在主题（Theme）层面进行配置。如果你希望针对单个输入框设置，可能需要查看其主题覆盖的用法，或者确认所用版本是否支持直接在 ShadInput 上传入 cursorColor。' },
];

const VIDEO_FEED_TOTAL = 50;

function randomInt(min, max) {
  return Math.floor(Math.random() * (max - min + 1)) + min;
}

/**
 * 随机生成 50 条视频信息，每次调用结果都不同。
 */
function buildVideoFeed() {
  return Array.from({ length: VIDEO_FEED_TOTAL }, (_, index) => {
    const id = `video_${String(index + 1).padStart(4, '0')}`;
    const likeCount = randomInt(0, 500_000);
    return {
      id,
      cover: `https://picsum.photos/seed/${id}-${randomInt(0, 99_999)}/720/1280`,
      duration: randomInt(5, 600),
      likeCount,
      commentCount: randomInt(0, Math.min(likeCount, 20_000)),
    };
  });
}

const ENDPOINTS = [
  'GET    /api/users/raw',
  'POST   /api/users/page',
  'GET    /api/videos',
  'GET    /api/videos/page',
  'GET    /api/videos/:filename',
  'GET    /api/chat/raw',
  'GET    /api/unread/count',
  'POST   /api/order',
  'POST   /api/chat/send',
  'POST   /api/live/send',
  `WS     ${WS_PATH}`,
  `WS     ${LIVE_WS_PATH}`,
];

export function createApp({ quiet = false, liveIntervalMs = 3000 } = {}) {
  store.reload();

  const hub = new WsHub({
    path: WS_PATH,
    onConnect: (client) => {
      hub.send(client, {
        type: 'hello',
        data: { clientId: client.id, clients: hub.clientCount },
      });
    },
    onMessage: (client, data) => {
      hub.send(client, { type: 'ack', data });
    },
  });

  const liveHub = new WsHub({
    path: LIVE_WS_PATH,
    onConnect: (client) => {
      liveHub.send(client, {
        type: 'hello',
        data: { clientId: client.id, clients: liveHub.clientCount, scene: 'live' },
      });
    },
  });
  const hubs = new Map([[hub.path, hub], [liveHub.path, liveHub]]);

  // 定期发送 ping 帧，避免反向代理/云平台把长时间静默的 WebSocket 连接判定为空闲
  const heartbeatTimer = setInterval(() => {
    hub.pingAll();
    liveHub.pingAll();
  }, 30_000);
  heartbeatTimer.unref();

  let liveSeq = 0;
  const liveTimer = setInterval(() => {
    if (liveHub.clientCount === 0) return;

    const comment = LIVE_COMMENTS[liveSeq % LIVE_COMMENTS.length];
    liveSeq += 1;
    liveHub.broadcast({
      type: 'text',
      data: {
        id: `msg_live_${String(liveSeq).padStart(4, '0')}`,
        type: 'text',
        senderId: comment.senderId,
        timestamp: Date.now(),
        status: 'sent',
        replyToId: null,
        payload: { text: comment.text },
      },
    });
  }, liveIntervalMs);
  liveTimer.unref();

  const server = http.createServer((req, res) => {
    const startedAt = process.hrtime.bigint();

    res.on('finish', () => {
      if (quiet) return;
      const elapsedMs = Number(process.hrtime.bigint() - startedAt) / 1e6;
      console.log(
        `${req.method} ${req.url} → ${res.statusCode} (${elapsedMs.toFixed(1)}ms)`,
      );
    });

    handleRequest(req, res, hub, liveHub).catch((err) => handleError(err, res));
  });

  server.on('upgrade', (req, socket, head) => {
    let pathname;
    try {
      pathname = new URL(req.url ?? '/', 'http://nullmock.local').pathname;
    } catch {
      socket.destroy();
      return;
    }
    const targetHub = hubs.get(pathname);
    if (!targetHub) {
      socket.write('HTTP/1.1 404 Not Found\r\nConnection: close\r\n\r\n');
      socket.destroy();
      return;
    }
    targetHub.handleUpgrade(req, socket, head);
  });

  server.on('close', () => {
    clearInterval(heartbeatTimer);
    clearInterval(liveTimer);
    hub.closeAll();
    liveHub.closeAll();
  });

  return server;
}

async function handleRequest(req, res, hub, liveHub) {
  applyCors(res);

  const method = req.method ?? 'GET';
  if (method === 'OPTIONS') {
    res.writeHead(204);
    res.end();
    return;
  }

  let url;
  try {
    url = new URL(req.url ?? '/', 'http://nullmock.local');
  } catch {
    throw new ApiError(400, '请求 URL 不合法');
  }

  let pathname;
  try {
    pathname = decodeURIComponent(url.pathname);
  } catch {
    throw new ApiError(400, '请求路径编码不合法');
  }
  if (pathname.length > 1 && pathname.endsWith('/')) {
    pathname = pathname.slice(0, -1);
  }

  const params = url.searchParams;

  const delay = resolveDelay(params, req);
  if (delay > 0) await sleep(delay);

  const forcedStatus = resolveForcedStatus(params, req);
  if (forcedStatus) {
    sendError(res, forcedStatus, params.get('_error') || `模拟错误（${forcedStatus}）`);
    return;
  }

  const segments = pathname.split('/').filter(Boolean);
  await route(req, res, method, pathname, segments, params, hub, liveHub);
}

let replySeq = 0;
let liveReplySeq = 0;

function buildLiveReply(body) {
  if (body == null || typeof body !== 'object' || Array.isArray(body)) {
    throw new ApiError(400, '请求体必须是 JSON 对象');
  }
  const { text } = body;
  if (typeof text !== 'string' || !text.trim()) {
    throw new ApiError(400, 'text 必须是非空字符串');
  }
  if (text.length > 2000) {
    throw new ApiError(400, 'text 长度不能超过 2000');
  }

  liveReplySeq += 1;
  return {
    id: `msg_live_reply_${String(liveReplySeq).padStart(4, '0')}`,
    type: 'text',
    senderId: 'live_bot',
    timestamp: Date.now(),
    status: 'sent',
    replyToId: null,
    payload: { text },
  };
}

/**
 * 把收到的消息稍作变化：由 mock_bot 回一条「收到：xxx」，
 * 原内容保留在 payload.echo 中。
 */
function buildBotReply(body) {
  if (body == null || typeof body !== 'object' || Array.isArray(body)) {
    throw new ApiError(400, '请求体必须是 JSON 对象');
  }
  const { text } = body;
  if (typeof text !== 'string' || !text.trim()) {
    throw new ApiError(400, 'text 必须是非空字符串');
  }
  if (text.length > 2000) {
    throw new ApiError(400, 'text 长度不能超过 2000');
  }

  replySeq += 1;
  return {
    id: `msg_ws_${String(replySeq).padStart(4, '0')}`,
    type: 'text',
    senderId: "user_alice",
    timestamp: Date.now(),
    status: 'sent',
    replyToId: null,
    payload: {
      text: `收到：${text}`,
    },
  };
}

async function route(req, res, method, pathname, segments, params, hub, liveHub) {
  if (segments.length === 0) {
    requireMethod('GET', method, pathname);
    sendOk(res, {
      name: 'nullmock',
      version: '1.0.0',
      description: '数据文件 Mock API',
      endpoints: ENDPOINTS,
    });
    return;
  }

  // 模拟直播互动：POST 发送评论后，通过直播 WebSocket 返回自动回复
  if (pathname === '/api/live/send') {
    requireMethod('POST', method, pathname);
    const body = await readJsonBody(req);
    const reply = buildLiveReply(body);
    sendJson(res, 201, { code: 0, message: 'ok', data: reply });
    liveHub.broadcast({ type: 'text', data: reply });
    return;
  }

  // 模拟聊天对话：POST 收到消息后稍作变化，经 WebSocket 广播给所有连接
  if (pathname === '/api/chat/send') {
    requireMethod('POST', method, pathname);
    const body = await readJsonBody(req);
    replySeq += 1;
    sendJson(res, 201, {
      code: 0, message: 'ok', data: {
        id: `msg_ws_${String(replySeq).padStart(4, '0')}`,
        type: 'text',
        senderId: "user_me",
        timestamp: Date.now(),
        status: 'sent',
        replyToId: null,
        payload: {
          text: body.text,
        },
      }
    });
    setTimeout(() => {
      const reply = buildBotReply(body);
      hub.broadcast({ type: 'text', data: reply });
    }, 2000)
    return;
  }

  // 分页查询 order.json 中的订单，支持按商品名称模糊过滤
  if (pathname === '/api/order') {
    requireMethod('POST', method, pathname);
    const body = await readJsonBody(req);
    const pageIndex = intField(body, 'pageIndex', 1, 1);
    const pageSize = intField(body, 'pageSize', 10, 1, 100);
    const keyword = typeof body.name === 'string' ? body.name.trim().toLowerCase() : '';
    const orders = store.listOrders();
    const filtered = keyword
      ? orders.filter((order) =>
          (order.items ?? []).some(
            (item) => typeof item?.name === 'string' && item.name.toLowerCase().includes(keyword),
          ),
        )
      : orders;
    const total = filtered.length;
    const start = (pageIndex - 1) * pageSize;
    sendOk(res, {
      pageIndex,
      pageSize,
      total,
      totalPages: Math.ceil(total / pageSize),
      list: filtered.slice(start, start + pageSize),
    });
    return;
  }

  // 分页查询 user_list_data.json 中的用户，支持按昵称模糊过滤
  if (pathname === '/api/users/page') {
    requireMethod('POST', method, pathname);
    const body = await readJsonBody(req);
    const pageIndex = intField(body, 'pageIndex', 1, 1);
    const pageSize = intField(body, 'pageSize', 10, 1, 100);
    const nickname = typeof body.nickname === 'string' ? body.nickname.trim().toLowerCase() : '';
    const users = store.listUsers();
    const filtered = nickname
      ? users.filter(
          (user) =>
            typeof user?.nickname === 'string' && user.nickname.toLowerCase().includes(nickname),
        )
      : users;
    const total = filtered.length;
    const start = (pageIndex - 1) * pageSize;
    sendOk(res, {
      pageIndex,
      pageSize,
      total,
      totalPages: Math.ceil(total / pageSize),
      list: filtered.slice(start, start + pageSize),
    });
    return;
  }

  requireMethod('GET', method, pathname);

  // 返回用户数据文件的完整原始内容
  if (pathname === '/api/users/raw') {
    sendOk(res, store.getUsersRaw());
    return;
  }

  // 返回会话未读消息数量
  if (pathname === '/api/unread/count') {
    sendJson(res, 200, {
      success: true,
      data: {
        total: 5,
        conversations: [
          {
            conversation_id: 'user_12345',
            conversation_type: 'single',
            unread_count: 2,
          },
          {
            conversation_id: 'group_67890',
            conversation_type: 'group',
            unread_count: 3,
          },
        ],
      },
    });
    return;
  }

  // 分页返回随机生成的视频信息（封面、时长、点赞数、评论数）
  if (pathname === '/api/videos/page') {
    const pageIndex = intParam(params, 'pageIndex', 1, 1);
    const pageSize = intParam(params, 'pageSize', 10, 1, 100);
    const feed = buildVideoFeed();
    const start = (pageIndex - 1) * pageSize;
    sendOk(res, {
      pageIndex,
      pageSize,
      total: feed.length,
      totalPages: Math.ceil(feed.length / pageSize),
      list: feed.slice(start, start + pageSize),
    });
    return;
  }

  // 返回视频 URL 列表，按当前请求的协议/域名补全，避免部署后仍指向 127.0.0.1
  if (pathname === '/api/videos') {
    const origin = requestOrigin(req);
    const list = store.listVideos().map((url) => absolutizeUrl(url, origin));
    sendOk(res, list);
    return;
  }

  // 流式返回 video/ 文件夹中的视频文件，支持 Range 请求
  if (segments.length === 3 && segments[0] === 'api' && segments[1] === 'videos') {
    streamVideoFile(req, res, segments[2]);
    return;
  }

  // 返回聊天数据文件的完整原始内容
  if (pathname === '/api/chat/raw') {
    sendOk(res, store.getChatRaw());
    return;
  }

  throw new ApiError(404, `接口不存在: ${pathname}`);
}

function requireMethod(expected, actual, pathname) {
  if (actual === expected) return;
  const error = new ApiError(405, `${pathname} 仅支持 ${expected} 请求`);
  error.allow = expected;
  throw error;
}

function firstHeader(req, name) {
  const value = req.headers[name];
  return Array.isArray(value) ? value[0] : value;
}

/**
 * 推断请求对外的协议与域名：本地直连用 Host，部署在反向代理后（Render、Nginx 等）
 * 优先使用 X-Forwarded-* 头。
 */
function requestOrigin(req) {
  const proto = (firstHeader(req, 'x-forwarded-proto') ?? '').split(',')[0].trim() || 'http';
  const host =
    (firstHeader(req, 'x-forwarded-host') ?? '').split(',')[0].trim()
    || firstHeader(req, 'host');
  return host ? `${proto}://${host}` : '';
}

const LOCAL_HOSTS = new Set(['localhost', '127.0.0.1', '0.0.0.0', '::1', '[::1]']);

/**
 * 把数据文件里写死的本机地址（如 http://127.0.0.1:3000/...）替换成当前部署地址，
 * 相对路径也补全；这样前端在 https 页面上不会被混合内容拦截。
 */
function absolutizeUrl(url, origin) {
  if (!origin) return url;
  if (url.startsWith('/')) return `${origin}${url}`;
  let parsed;
  try {
    parsed = new URL(url);
  } catch {
    return url;
  }
  if (!LOCAL_HOSTS.has(parsed.hostname)) return url;
  return `${origin}${parsed.pathname}${parsed.search}`;
}

function boundedInt(value, min, max) {
  if (value == null || value === '') return null;
  const number = Number(value);
  if (!Number.isInteger(number) || number < min || number > max) return null;
  return number;
}

function resolveDelay(params, req) {
  const raw = params.get('_delay') ?? firstHeader(req, 'x-mock-delay');
  if (raw == null || raw === '') return 0;
  const delay = boundedInt(raw, 0, 10_000);
  if (delay == null) {
    throw new ApiError(400, '_delay 必须是 0..10000 之间的整数');
  }
  return delay;
}

function resolveForcedStatus(params, req) {
  const raw = params.get('_status') ?? firstHeader(req, 'x-mock-status');
  if (raw == null || raw === '') return null;
  const status = boundedInt(raw, 400, 599);
  if (status == null) {
    throw new ApiError(400, '_status 必须是 400..599 之间的整数');
  }
  return status;
}

function handleError(err, res) {
  if (res.headersSent) {
    res.end();
    return;
  }

  if (err instanceof ApiError) {
    if (err.allow) res.setHeader('Allow', err.allow);
    sendError(res, err.status, err.message, err.code);
    return;
  }

  console.error('[nullmock] 未处理异常:', err);
  sendError(res, 500, '服务器内部错误');
}
