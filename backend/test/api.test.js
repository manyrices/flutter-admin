import assert from 'node:assert/strict';
import { after, before, test } from 'node:test';

import { createApp } from '../src/app.js';

let server;
let base;

before(async () => {
  server = createApp({ quiet: true, liveIntervalMs: 50 });
  await new Promise((resolve) => server.listen(0, '127.0.0.1', resolve));
  base = `http://127.0.0.1:${server.address().port}`;
});

after(async () => {
  await new Promise((resolve) => server.close(resolve));
});

async function api(pathname, options) {
  const res = await fetch(`${base}${pathname}`, options);
  const body = await res.json();
  return { status: res.status, headers: res.headers, body };
}

test('GET /api/users/raw 返回用户数据文件全部内容', async () => {
  const { status, body } = await api('/api/users/raw');
  assert.equal(status, 200);
  assert.equal(body.code, 0);
  assert.ok(Array.isArray(body.data));
  assert.ok(body.data.length >= 1);
});

test('POST /api/users/page 分页返回用户数据', async () => {
  const { status, body } = await api('/api/users/page', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ pageIndex: 1, pageSize: 5 }),
  });
  assert.equal(status, 200);
  assert.equal(body.code, 0);
  const { pageIndex, pageSize, total, totalPages, list } = body.data;
  assert.equal(pageIndex, 1);
  assert.equal(pageSize, 5);
  assert.ok(Number.isInteger(total) && total >= 1);
  assert.equal(totalPages, Math.ceil(total / 5));
  assert.equal(list.length, Math.min(5, total));
  assert.ok(list[0].uid && list[0].nickname);
});

test('POST /api/users/page 按 nickname 模糊过滤', async () => {
  const all = await api('/api/users/page', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ pageIndex: 1, pageSize: 100 }),
  });
  const keyword = all.body.data.list[0].nickname.slice(0, 1);

  const { status, body } = await api('/api/users/page', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ pageIndex: 1, pageSize: 100, nickname: keyword }),
  });
  assert.equal(status, 200);
  assert.ok(body.data.total >= 1);
  assert.ok(body.data.total <= all.body.data.total);
  for (const user of body.data.list) {
    assert.ok(user.nickname.includes(keyword));
  }
});

test('POST /api/users/page 默认参数、越界页码与非法参数', async () => {
  const beyond = await api('/api/users/page', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ pageIndex: 999 }),
  });
  assert.equal(beyond.status, 200);
  assert.deepEqual(beyond.body.data.list, []);

  const defaults = await api('/api/users/page', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: '{}',
  });
  assert.equal(defaults.body.data.pageIndex, 1);
  assert.equal(defaults.body.data.pageSize, 10);

  for (const payload of [{ pageIndex: 0 }, { pageIndex: 'abc' }, { pageSize: 101 }]) {
    const { status } = await api('/api/users/page', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(payload),
    });
    assert.equal(status, 400, `${JSON.stringify(payload)} 应返回 400`);
  }

  assert.equal((await api('/api/users/page')).status, 405);
});

test('GET /api/videos 返回视频列表', async () => {
  const { status, body } = await api('/api/videos');
  assert.equal(status, 200);
  assert.equal(body.code, 0);
  assert.ok(Array.isArray(body.data));
  assert.ok(body.data.length >= 1);
});

test('GET /api/videos/page 分页返回随机视频信息', async () => {
  const { status, body } = await api('/api/videos/page?pageIndex=1&pageSize=10');
  assert.equal(status, 200);
  assert.equal(body.code, 0);
  const { pageIndex, pageSize, total, totalPages, list } = body.data;
  assert.equal(pageIndex, 1);
  assert.equal(pageSize, 10);
  assert.equal(total, 50);
  assert.equal(totalPages, 5);
  assert.equal(list.length, 10);
  for (const video of list) {
    assert.match(video.id, /^video_\d{4}$/);
    assert.match(video.cover, /^https:\/\/picsum\.photos\/seed\//);
    assert.ok(Number.isInteger(video.duration) && video.duration >= 5 && video.duration <= 600);
    assert.ok(Number.isInteger(video.likeCount) && video.likeCount >= 0);
    assert.ok(
      Number.isInteger(video.commentCount)
        && video.commentCount >= 0
        && video.commentCount <= Math.min(video.likeCount, 20_000),
    );
  }
});

test('GET /api/videos/page 每次请求随机生成且支持越界页码', async () => {
  const first = await api('/api/videos/page?pageSize=50');
  const second = await api('/api/videos/page?pageSize=50');
  assert.notDeepEqual(first.body.data.list, second.body.data.list);

  const beyond = await api('/api/videos/page?pageIndex=999');
  assert.equal(beyond.status, 200);
  assert.deepEqual(beyond.body.data.list, []);

  for (const query of ['pageIndex=0', 'pageIndex=abc', 'pageSize=101']) {
    const { status } = await api(`/api/videos/page?${query}`);
    assert.equal(status, 400, `${query} 应返回 400`);
  }

  assert.equal((await api('/api/videos/page', { method: 'POST' })).status, 405);
});

test('GET /api/videos/:filename 流式返回视频并支持 Range', async () => {
  const res = await fetch(`${base}/api/videos/sea.mp4`);
  assert.equal(res.status, 200);
  assert.equal(res.headers.get('content-type'), 'video/mp4');
  assert.equal(res.headers.get('accept-ranges'), 'bytes');
  await res.body.cancel();

  const ranged = await fetch(`${base}/api/videos/sea.mp4`, {
    headers: { Range: 'bytes=0-1023' },
  });
  assert.equal(ranged.status, 206);
  assert.equal(ranged.headers.get('content-range')?.startsWith('bytes 0-1023/'), true);
  const buf = await ranged.arrayBuffer();
  assert.equal(buf.byteLength, 1024);
});

test('GET /api/videos/:filename 文件不存在返回 404', async () => {
  const { status } = await api('/api/videos/not-exist.mp4');
  assert.equal(status, 404);
});

test('GET /api/chat/raw 返回聊天数据文件全部内容', async () => {
  const { status, body } = await api('/api/chat/raw');
  assert.equal(status, 200);
  assert.equal(body.code, 0);
  assert.ok(body.data != null);
});

test('POST /api/order 分页返回订单数据', async () => {
  const { status, body } = await api('/api/order', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ pageIndex: 1, pageSize: 5 }),
  });
  assert.equal(status, 200);
  assert.equal(body.code, 0);
  const { pageIndex, pageSize, total, totalPages, list } = body.data;
  assert.equal(pageIndex, 1);
  assert.equal(pageSize, 5);
  assert.ok(Number.isInteger(total) && total >= 1);
  assert.equal(totalPages, Math.ceil(total / 5));
  assert.equal(list.length, Math.min(5, total));
  assert.ok(list[0].id && list[0].orderNumber && list[0].customer);
});

test('POST /api/order 按 name 模糊过滤商品名称', async () => {
  const all = await api('/api/order', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ pageIndex: 1, pageSize: 100 }),
  });
  const keyword = all.body.data.list[0].items[0].name.slice(0, 2);

  const { status, body } = await api('/api/order', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ pageIndex: 1, pageSize: 100, name: keyword }),
  });
  assert.equal(status, 200);
  assert.ok(body.data.total >= 1);
  assert.ok(body.data.total <= all.body.data.total);
  for (const order of body.data.list) {
    assert.ok(order.items.some((item) => item.name.includes(keyword)));
  }
});

test('POST /api/order 默认参数、越界页码与非法参数', async () => {
  const beyond = await api('/api/order', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ pageIndex: 999 }),
  });
  assert.equal(beyond.status, 200);
  assert.deepEqual(beyond.body.data.list, []);

  const defaults = await api('/api/order', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: '{}',
  });
  assert.equal(defaults.body.data.pageIndex, 1);
  assert.equal(defaults.body.data.pageSize, 10);

  for (const payload of [{ pageIndex: 0 }, { pageIndex: 'abc' }, { pageSize: 101 }]) {
    const { status } = await api('/api/order', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(payload),
    });
    assert.equal(status, 400, `${JSON.stringify(payload)} 应返回 400`);
  }

  assert.equal((await api('/api/order')).status, 405);
});

test('GET /api/unread/count 返回会话未读数量', async () => {
  const { status, body } = await api('/api/unread/count');
  assert.equal(status, 200);
  assert.deepEqual(body, {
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
});

test('已删除的接口返回 404', async () => {
  for (const pathname of [
    '/api/health',
    '/api/users',
    '/api/me',
    '/api/sessions',
    '/api/search?keyword=a',
    '/api/videos/files',
    '/video/all',
  ]) {
    const { status } = await api(pathname);
    assert.equal(status, 404, `${pathname} 应返回 404`);
  }
});

test('POST 请求返回 405', async () => {
  const { status } = await api('/api/videos', { method: 'POST' });
  assert.equal(status, 405);
});

test('支持 _status 模拟错误', async () => {
  const { status, body } = await api('/api/videos?_status=503');
  assert.equal(status, 503);
  assert.equal(body.code, 503);
});

test('POST /api/chat/send 缺少 text 返回 400', async () => {
  const { status, body } = await api('/api/chat/send', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ text: '   ' }),
  });
  assert.equal(status, 400);
  assert.equal(body.code, 400);
});

test('GET /api/chat/send 返回 405', async () => {
  const { status } = await api('/api/chat/send');
  assert.equal(status, 405);
});

function waitWsMessage(next, ms = 2000) {
  return Promise.race([
    next(),
    new Promise((_, reject) => {
      setTimeout(() => reject(new Error('等待 WebSocket 消息超时')), ms);
    }),
  ]);
}

test('POST /api/chat/send 的消息稍作变化后经 WebSocket 推送', async () => {
  const ws = new WebSocket(`${base.replace('http', 'ws')}/api/chat/ws`);
  const queue = [];
  const waiters = [];
  ws.onmessage = (event) => {
    const data = JSON.parse(event.data);
    if (waiters.length > 0) waiters.shift()(data);
    else queue.push(data);
  };
  const next = () => (queue.length > 0
    ? Promise.resolve(queue.shift())
    : new Promise((resolve) => waiters.push(resolve)));

  try {
    await new Promise((resolve, reject) => {
      ws.onopen = resolve;
      ws.onerror = reject;
    });

    const hello = await waitWsMessage(next);
    assert.equal(hello.type, 'hello');
    assert.ok(hello.data.clientId >= 1);

    const { status, body } = await api('/api/chat/send', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ text: '你好，机器人' }),
    });
    assert.equal(status, 201);
    assert.equal(body.code, 0);
    assert.equal(body.data.senderId, 'mock_bot');
    assert.equal(body.data.payload.text, '收到：你好，机器人');
    assert.equal(body.data.payload.echo, '你好，机器人');

    const pushed = await waitWsMessage(next);
    assert.equal(pushed.type, 'message');
    assert.deepEqual(pushed.data, body.data);
  } finally {
    ws.close();
  }
});

test('WebSocket 客户端发送消息会收到 ack', async () => {
  const ws = new WebSocket(`${base.replace('http', 'ws')}/api/chat/ws`);
  try {
    const ack = await new Promise((resolve, reject) => {
      ws.onerror = reject;
      ws.onmessage = (event) => {
        const data = JSON.parse(event.data);
        if (data.type === 'ack') resolve(data);
      };
      ws.onopen = () => ws.send(JSON.stringify({ ping: 1 }));
      setTimeout(() => reject(new Error('等待 ack 超时')), 2000);
    });
    assert.deepEqual(ack.data, { ping: 1 });
  } finally {
    ws.close();
  }
});

test('直播 WebSocket 循环推送文本互动消息', async () => {
  const ws = new WebSocket(`${base.replace('http', 'ws')}/api/live/ws`);
  const queue = [];
  const waiters = [];
  ws.onmessage = (event) => {
    const data = JSON.parse(event.data);
    if (data.type !== 'text') return;
    if (waiters.length > 0) waiters.shift()(data);
    else queue.push(data);
  };
  const next = () => (queue.length > 0
    ? Promise.resolve(queue.shift())
    : new Promise((resolve) => waiters.push(resolve)));

  try {
    await new Promise((resolve, reject) => {
      ws.onopen = resolve;
      ws.onerror = reject;
    });

    const first = await waitWsMessage(next);
    const second = await waitWsMessage(next);
    assert.equal(first.type, 'text');
    assert.equal(first.data.type, 'text');
    assert.ok(first.data.senderId);
    assert.ok(first.data.payload.text);
    assert.notEqual(first.data.id, second.data.id);
  } finally {
    ws.close();
  }
});

test('POST /api/live/send 通过直播 WebSocket 返回收到回复', async () => {
  const ws = new WebSocket(`${base.replace('http', 'ws')}/api/live/ws`);
  try {
    await new Promise((resolve, reject) => {
      ws.onopen = resolve;
      ws.onerror = reject;
    });

    const replyPromise = new Promise((resolve, reject) => {
      const timer = setTimeout(() => reject(new Error('等待直播回复超时')), 2000);
      ws.onerror = reject;
      ws.onmessage = (event) => {
        const data = JSON.parse(event.data);
        if (data.type === 'text' && data.data.payload.text === '收到：主播你好') {
          clearTimeout(timer);
          resolve(data);
        }
      };
    });

    const { status, body } = await api('/api/live/send', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ text: '主播你好' }),
    });
    assert.equal(status, 201);
    assert.equal(body.data.senderId, 'live_bot');
    assert.equal(body.data.payload.text, '收到：主播你好');

    const pushed = await replyPromise;
    assert.deepEqual(pushed.data, body.data);
  } finally {
    ws.close();
  }
});
