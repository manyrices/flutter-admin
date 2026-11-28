import fs from 'node:fs';
import path from 'node:path';

import { ApiError } from './errors.js';

const projectRoot = path.resolve(import.meta.dirname, '..');

export const videoDir = path.resolve(projectRoot, process.env.VIDEO_DIR ?? 'video');

const MIME_TYPES = {
  '.mp4': 'video/mp4',
  '.m4v': 'video/x-m4v',
  '.webm': 'video/webm',
  '.mov': 'video/quicktime',
  '.avi': 'video/x-msvideo',
  '.mkv': 'video/x-matroska',
  '.mp3': 'audio/mpeg',
  '.m4a': 'audio/mp4',
  '.aac': 'audio/aac',
  '.ogg': 'audio/ogg',
  '.wav': 'audio/wav',
  '.flac': 'audio/flac',
  '.jpg': 'image/jpeg',
  '.jpeg': 'image/jpeg',
  '.png': 'image/png',
  '.gif': 'image/gif',
  '.webp': 'image/webp',
  '.svg': 'image/svg+xml',
};

/**
 * 把 URL 片段解析成 videoDir 内的绝对路径，拒绝目录穿越。
 */
export function resolveVideoPath(filename) {
  if (!filename || filename.includes('/') || filename.includes('\\') || filename === '..' || filename === '.') {
    throw new ApiError(400, `非法文件名: ${filename}`);
  }
  const root = path.resolve(videoDir);
  const filePath = path.resolve(root, filename);
  if (path.dirname(filePath) !== root) {
    throw new ApiError(400, `非法文件名: ${filename}`);
  }
  return filePath;
}

export function videoDirExists() {
  return fs.existsSync(videoDir) && fs.statSync(videoDir).isDirectory();
}

/**
 * 以静态文件方式返回视频，支持 Range / HEAD，供 <video> 拖动播放。
 */
export function serveVideo(req, res, filename) {
  if (!videoDirExists()) {
    throw new ApiError(404, `视频目录不存在: ${videoDir}`);
  }

  const filePath = resolveVideoPath(filename);

  let stat;
  try {
    stat = fs.statSync(filePath);
  } catch {
    throw new ApiError(404, `视频不存在: ${filename}`);
  }
  if (!stat.isFile()) {
    throw new ApiError(404, `视频不存在: ${filename}`);
  }

  const size = stat.size;
  const headers = {
    'Content-Type': MIME_TYPES[path.extname(filename).toLowerCase()] ?? 'application/octet-stream',
    'Accept-Ranges': 'bytes',
    'Cache-Control': 'public, max-age=3600',
    'Last-Modified': stat.mtime.toUTCString(),
  };

  const range = req.headers.range;
  if (range) {
    const match = /^bytes=(\d*)-(\d*)$/.exec(range.trim());
    if (!match || (match[1] === '' && match[2] === '')) {
      res.writeHead(416, { ...headers, 'Content-Range': `bytes */${size}` });
      res.end();
      return;
    }

    let start;
    let end;
    if (match[1] === '') {
      // 后缀范围：最后 N 个字节
      const suffix = Number(match[2]);
      start = Math.max(0, size - suffix);
      end = size - 1;
    } else {
      start = Number(match[1]);
      end = match[2] === '' ? size - 1 : Math.min(Number(match[2]), size - 1);
    }

    if (start >= size || start > end) {
      res.writeHead(416, { ...headers, 'Content-Range': `bytes */${size}` });
      res.end();
      return;
    }

    headers['Content-Range'] = `bytes ${start}-${end}/${size}`;
    headers['Content-Length'] = end - start + 1;
    res.writeHead(206, headers);
    if (req.method === 'HEAD') {
      res.end();
      return;
    }
    pipeFile(res, filePath, { start, end });
    return;
  }

  headers['Content-Length'] = size;
  res.writeHead(200, headers);
  if (req.method === 'HEAD') {
    res.end();
    return;
  }
  pipeFile(res, filePath);
}

function pipeFile(res, filePath, options) {
  const stream = fs.createReadStream(filePath, options);
  stream.on('error', () => res.destroy());
  stream.pipe(res);
}
