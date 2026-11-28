import path from 'node:path';

import { createApp } from './src/app.js';
import { startWatching } from './src/store.js';

const port = Number(process.env.PORT ?? 3000);
if (!Number.isInteger(port) || port < 0 || port > 65535) {
  console.error(`[nullmock] PORT 不合法: ${process.env.PORT}`);
  process.exit(1);
}

const host = process.env.HOST ?? '127.0.0.1';
const quiet = process.env.MOCK_QUIET === '1';

let server;
try {
  server = createApp({ quiet });
} catch (err) {
  console.error(`[nullmock] 启动失败: ${err.message}`);
  process.exit(1);
}

startWatching((file) => {
  console.log(`[nullmock] 检测到数据变更，已重新加载 ${path.basename(file)}`);
});

server.on('error', (err) => {
  if (err.code === 'EADDRINUSE') {
    console.error(`[nullmock] 端口 ${port} 已被占用，可用 PORT=3001 npm start 换一个端口`);
  } else {
    console.error('[nullmock] 服务错误:', err);
  }
  process.exit(1);
});

server.listen(port, host, () => {
  const displayHost = host === '0.0.0.0' ? 'localhost' : host;
  console.log('');
  console.log('  nullmock · Mock API');
  console.log(`  地址     http://${displayHost}:${port}`);
  console.log(`  用户数据 http://${displayHost}:${port}/api/users/raw`);
  console.log(`  用户分页 POST http://${displayHost}:${port}/api/users/page`);
  console.log(`  视频列表 http://${displayHost}:${port}/api/videos`);
  console.log(`  视频分页 http://${displayHost}:${port}/api/videos/page`);
  console.log(`  视频流   http://${displayHost}:${port}/api/videos/sea.mp4`);
  console.log(`  聊天数据 http://${displayHost}:${port}/api/chat/raw`);
  console.log(`  订单查询 POST http://${displayHost}:${port}/api/order`);
  console.log(`  发送消息 POST http://${displayHost}:${port}/api/chat/send`);
  console.log(`  消息推送 ws://${displayHost}:${port}/api/chat/ws`);
  console.log(`  直播互动 ws://${displayHost}:${port}/api/live/ws`);
  console.log(`  直播发送 POST http://${displayHost}:${port}/api/live/send`);
  console.log(`  未读消息 http://${displayHost}:${port}/api/unread/count`);
  console.log('  按 Ctrl+C 停止服务');
  console.log('');
});

for (const signal of ['SIGINT', 'SIGTERM']) {
  process.on(signal, () => {
    server.close(() => process.exit(0));
  });
}
