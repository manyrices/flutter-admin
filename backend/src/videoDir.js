import fs from 'node:fs';
import path from 'node:path';

import { ApiError } from './errors.js';

const videoDir = path.resolve(import.meta.dirname, '..', 'video');

const MIME_TYPES = {
  '.mp4': 'video/mp4',
  '.m4v': 'video/x-m4v',
  '.webm': 'video/webm',
  '.mov': 'video/quicktime',
  '.ogg': 'video/ogg',
  '.mkv': 'video/x-matroska',
};

function resolveVideoFile(name) {
  if (!name || name.includes('/') || name.includes('\\') || name.includes('..')) {
    throw new ApiError(400, '文件名不合法');
  }
  const file = path.join(videoDir, name);
  if (!fs.existsSync(file) || !fs.statSync(file).isFile()) {
    throw new ApiError(404, `视频文件不存在: ${name}`);
  }
  return file;
}

/**
 * 流式返回 video/ 文件夹中的视频文件，支持 Range 请求（拖动进度条）。
 */
export function streamVideoFile(req, res, name) {
  const file = resolveVideoFile(name);
  const stat = fs.statSync(file);
  const type = MIME_TYPES[path.extname(file).toLowerCase()] ?? 'application/octet-stream';

  res.setHeader('Content-Type', type);
  res.setHeader('Accept-Ranges', 'bytes');
  // 允许浏览器缓存，重复播放时不再消耗服务器流量（免费额度通常按出站流量计）
  res.setHeader('Cache-Control', 'public, max-age=86400');

  const range = req.headers.range;
  if (range) {
    const match = /^bytes=(\d*)-(\d*)$/.exec(range);
    if (match && (match[1] || match[2])) {
      const start = match[1]
        ? Number(match[1])
        : Math.max(0, stat.size - Number(match[2]));
      const end = match[1]
        ? Math.min(match[2] ? Number(match[2]) : stat.size - 1, stat.size - 1)
        : stat.size - 1;
      if (start > end || start >= stat.size) {
        res.writeHead(416, { 'Content-Range': `bytes */${stat.size}` });
        res.end();
        return;
      }
      res.writeHead(206, {
        'Content-Range': `bytes ${start}-${end}/${stat.size}`,
        'Content-Length': end - start + 1,
      });
      fs.createReadStream(file, { start, end }).pipe(res);
      return;
    }
  }

  res.writeHead(200, { 'Content-Length': stat.size });
  fs.createReadStream(file).pipe(res);
}
