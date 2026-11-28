import { ApiError } from './errors.js';

export function applyCors(res) {
  res.setHeader('Access-Control-Allow-Origin', '*');
  res.setHeader('Access-Control-Allow-Methods', 'GET,POST,PUT,PATCH,DELETE,OPTIONS');
  res.setHeader(
    'Access-Control-Allow-Headers',
    'Content-Type,Authorization,X-Mock-Delay,X-Mock-Status',
  );
  res.setHeader('Access-Control-Max-Age', '86400');
}

export function sendJson(res, status, body) {
  const payload = JSON.stringify(body);
  res.writeHead(status, {
    'Content-Type': 'application/json; charset=utf-8',
    'Content-Length': Buffer.byteLength(payload),
    'Cache-Control': 'no-store',
  });
  res.end(payload);
}

export function sendOk(res, data, message = 'ok') {
  sendJson(res, 200, { code: 0, message, data });
}

export function sendError(res, status, message, code = status) {
  sendJson(res, status, { code, message, data: null });
}

/**
 * 读取并解析 JSON 请求体，空请求体视为 {}。
 */
export function readJsonBody(req, limit = 1024 * 1024) {
  return new Promise((resolve, reject) => {
    const chunks = [];
    let size = 0;

    req.on('data', (chunk) => {
      size += chunk.length;
      if (size > limit) {
        reject(new ApiError(413, `请求体超过 ${limit} 字节限制`));
        req.destroy();
        return;
      }
      chunks.push(chunk);
    });

    req.on('end', () => {
      const raw = Buffer.concat(chunks).toString('utf8').trim();
      if (!raw) {
        resolve({});
        return;
      }
      try {
        resolve(JSON.parse(raw));
      } catch (err) {
        reject(new ApiError(400, `JSON 解析失败: ${err.message}`));
      }
    });

    req.on('error', reject);
  });
}

export function intParam(
  params,
  name,
  fallback,
  min = Number.MIN_SAFE_INTEGER,
  max = Number.MAX_SAFE_INTEGER,
) {
  const raw = params.get(name);
  if (raw == null || raw === '') return fallback;
  if (!/^-?\d+$/.test(raw.trim())) {
    throw new ApiError(400, `参数 ${name} 必须是整数`);
  }
  const value = Number(raw);
  if (value < min || value > max) {
    const range = max === Number.MAX_SAFE_INTEGER ? `>= ${min}` : `${min}..${max}`;
    throw new ApiError(400, `参数 ${name} 必须为 ${range} 的整数`);
  }
  return value;
}

/**
 * 读取 JSON 请求体中的整数字段，缺省时返回 fallback，兼容数字与整数字符串。
 */
export function intField(
  obj,
  name,
  fallback,
  min = Number.MIN_SAFE_INTEGER,
  max = Number.MAX_SAFE_INTEGER,
) {
  const raw = obj?.[name];
  if (raw == null || raw === '') return fallback;
  let value = NaN;
  if (typeof raw === 'number') {
    value = raw;
  } else if (typeof raw === 'string' && /^-?\d+$/.test(raw.trim())) {
    value = Number(raw);
  }
  if (!Number.isInteger(value) || value < min || value > max) {
    const range = max === Number.MAX_SAFE_INTEGER ? `>= ${min}` : `${min}..${max}`;
    throw new ApiError(400, `字段 ${name} 必须为 ${range} 的整数`);
  }
  return value;
}

export function boolParam(value) {
  return value === '1' || value === 'true' || value === 'yes';
}

export function sleep(ms) {
  return new Promise((resolve) => setTimeout(resolve, ms));
}
