import crypto from 'node:crypto';

const WS_GUID = '258EAFA5-E914-47DA-95CA-C5AB0DC85B11';
const MAX_PAYLOAD = 1024 * 1024;

const OP_CONTINUATION = 0x0;
const OP_TEXT = 0x1;
const OP_CLOSE = 0x8;
const OP_PING = 0x9;
const OP_PONG = 0xa;

function acceptKey(key) {
  return crypto.createHash('sha1').update(key + WS_GUID).digest('base64');
}

/**
 * 编码一个服务端发出的 WebSocket 帧（服务端帧不掩码）。
 */
export function encodeFrame(data, opcode = OP_TEXT) {
  const payload = Buffer.isBuffer(data) ? data : Buffer.from(data, 'utf8');
  const length = payload.length;

  let header;
  if (length < 126) {
    header = Buffer.from([0x80 | opcode, length]);
  } else if (length < 65536) {
    header = Buffer.alloc(4);
    header[0] = 0x80 | opcode;
    header[1] = 126;
    header.writeUInt16BE(length, 2);
  } else {
    header = Buffer.alloc(10);
    header[0] = 0x80 | opcode;
    header[1] = 127;
    header.writeBigUInt64BE(BigInt(length), 2);
  }
  return Buffer.concat([header, payload]);
}

/**
 * 增量解析客户端帧，支持分片缓冲、掩码、扩展长度。
 */
class FrameParser {
  constructor(onFrame) {
    this.buffer = Buffer.alloc(0);
    this.onFrame = onFrame;
  }

  push(chunk) {
    this.buffer = this.buffer.length ? Buffer.concat([this.buffer, chunk]) : chunk;
    let frame;
    while ((frame = this.readFrame())) this.onFrame(frame);
  }

  readFrame() {
    const buf = this.buffer;
    if (buf.length < 2) return null;

    const first = buf[0];
    const second = buf[1];
    const fin = (first & 0x80) !== 0;
    const opcode = first & 0x0f;
    const masked = (second & 0x80) !== 0;
    let length = second & 0x7f;
    let offset = 2;

    if (length === 126) {
      if (buf.length < offset + 2) return null;
      length = buf.readUInt16BE(offset);
      offset += 2;
    } else if (length === 127) {
      if (buf.length < offset + 8) return null;
      if (buf.readBigUInt64BE(offset) > BigInt(MAX_PAYLOAD)) {
        throw new Error('WebSocket 帧超过大小限制');
      }
      length = Number(buf.readBigUInt64BE(offset));
      offset += 8;
    }
    if (length > MAX_PAYLOAD) throw new Error('WebSocket 帧超过大小限制');

    let maskKey = null;
    if (masked) {
      if (buf.length < offset + 4) return null;
      maskKey = buf.subarray(offset, offset + 4);
      offset += 4;
    }

    if (buf.length < offset + length) return null;

    let payload = buf.subarray(offset, offset + length);
    if (maskKey) {
      const unmasked = Buffer.alloc(length);
      for (let i = 0; i < length; i += 1) unmasked[i] = payload[i] ^ maskKey[i & 3];
      payload = unmasked;
    } else {
      payload = Buffer.from(payload);
    }

    this.buffer = buf.subarray(offset + length);
    return { fin, opcode, payload };
  }
}

/**
 * 零依赖的极简 WebSocket 集线器：握手、收发文本帧、广播。
 */
export class WsHub {
  constructor({ path, onConnect, onMessage } = {}) {
    this.path = path;
    this.onConnect = onConnect;
    this.onMessage = onMessage;
    this.clients = new Set();
    this.nextId = 0;
  }

  get clientCount() {
    return this.clients.size;
  }

  /**
   * 处理 HTTP upgrade 请求，完成 RFC 6455 握手并接管 socket。
   */
  handleUpgrade(req, socket, head) {
    const key = req.headers['sec-websocket-key'];
    const upgrade = (req.headers.upgrade ?? '').toLowerCase();
    if (upgrade !== 'websocket' || typeof key !== 'string' || !key) {
      socket.write('HTTP/1.1 400 Bad Request\r\nConnection: close\r\n\r\n');
      socket.destroy();
      return;
    }

    socket.write(
      'HTTP/1.1 101 Switching Protocols\r\n'
        + 'Upgrade: websocket\r\n'
        + 'Connection: Upgrade\r\n'
        + `Sec-WebSocket-Accept: ${acceptKey(key)}\r\n\r\n`,
    );
    socket.setNoDelay(true);

    const client = { id: (this.nextId += 1), socket, fragments: null };
    const parser = new FrameParser((frame) => {
      try {
        this.handleFrame(client, frame);
      } catch {
        this.drop(client);
      }
    });

    socket.on('data', (chunk) => {
      try {
        parser.push(chunk);
      } catch {
        this.drop(client);
      }
    });
    socket.on('error', () => this.drop(client));
    socket.on('close', () => this.clients.delete(client));

    this.clients.add(client);
    this.onConnect?.(client);

    if (head?.length) {
      try {
        parser.push(head);
      } catch {
        this.drop(client);
      }
    }
  }

  handleFrame(client, { fin, opcode, payload }) {
    switch (opcode) {
      case OP_PING:
        client.socket.write(encodeFrame(payload, OP_PONG));
        return;
      case OP_PONG:
        return;
      case OP_CLOSE:
        try {
          client.socket.write(encodeFrame(payload, OP_CLOSE));
        } catch {
          // 对端可能已断开
        }
        client.socket.end();
        this.clients.delete(client);
        return;
      case OP_TEXT:
      case OP_CONTINUATION: {
        if (opcode === OP_TEXT && !fin) {
          client.fragments = [payload];
          return;
        }
        if (opcode === OP_CONTINUATION) {
          if (!client.fragments) throw new Error('意外的连续帧');
          client.fragments.push(payload);
          if (!fin) return;
          payload = Buffer.concat(client.fragments);
          client.fragments = null;
        }
        const text = payload.toString('utf8');
        let data;
        try {
          data = JSON.parse(text);
        } catch {
          data = text;
        }
        this.onMessage?.(client, data);
        return;
      }
      default:
        // 暂不支持二进制等其他帧
        this.drop(client);
    }
  }

  send(client, event) {
    if (!this.clients.has(client)) return;
    try {
      client.socket.write(encodeFrame(JSON.stringify(event)));
    } catch {
      this.drop(client);
    }
  }

  broadcast(event) {
    const frame = encodeFrame(JSON.stringify(event));
    for (const client of [...this.clients]) {
      try {
        client.socket.write(frame);
      } catch {
        this.drop(client);
      }
    }
  }

  /**
   * 向所有连接发送 ping 帧，保持长连接不被中间代理判为空闲。
   */
  pingAll() {
    const frame = encodeFrame(Buffer.alloc(0), OP_PING);
    for (const client of [...this.clients]) {
      try {
        client.socket.write(frame);
      } catch {
        this.drop(client);
      }
    }
  }

  drop(client) {
    this.clients.delete(client);
    client.socket.destroy();
  }

  closeAll() {
    for (const client of [...this.clients]) {
      try {
        client.socket.write(encodeFrame(Buffer.alloc(0), OP_CLOSE));
      } catch {
        // 忽略已断开的连接
      }
      client.socket.destroy();
    }
    this.clients.clear();
  }
}
