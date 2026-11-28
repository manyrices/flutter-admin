import fs from 'node:fs';
import path from 'node:path';

const projectRoot = path.resolve(import.meta.dirname, '..');

export const dataFiles = {
  users: path.resolve(projectRoot, process.env.USERS_FILE ?? 'user_list_data.json'),
  chat: path.resolve(projectRoot, process.env.CHAT_FILE ?? 'chat_message_data.json'),
  videos: path.resolve(projectRoot, process.env.VIDEO_FILE ?? 'video_data.json'),
  orders: path.resolve(projectRoot, process.env.ORDER_FILE ?? 'order.json'),
};

const state = {
  users: [],
  chatRaw: null,
  videos: [],
  orders: [],
};

const watchers = [];

function readJson(file) {
  let raw;
  try {
    raw = fs.readFileSync(file, 'utf8');
  } catch (err) {
    throw new Error(`无法读取数据文件 ${file}: ${err.message}`);
  }
  try {
    return JSON.parse(raw);
  } catch (err) {
    throw new Error(`数据文件 ${file} 不是合法 JSON: ${err.message}`);
  }
}

/**
 * 从磁盘重新加载数据。
 */
export function reload() {
  const users = readJson(dataFiles.users);
  if (!Array.isArray(users)) {
    throw new Error(`用户数据顶层必须是数组: ${dataFiles.users}`);
  }

  const chatData = readJson(dataFiles.chat);

  let videos = [];
  if (fs.existsSync(dataFiles.videos)) {
    videos = readJson(dataFiles.videos);
    if (!Array.isArray(videos) || videos.some((url) => typeof url !== 'string')) {
      throw new Error(`视频数据必须是字符串数组: ${dataFiles.videos}`);
    }
  }

  let orders = [];
  if (fs.existsSync(dataFiles.orders)) {
    const orderData = readJson(dataFiles.orders);
    const orderList = Array.isArray(orderData) ? orderData : orderData?.data;
    if (!Array.isArray(orderList)) {
      throw new Error(`订单数据必须是数组或包含 data 数组: ${dataFiles.orders}`);
    }
    orders = orderList;
  }

  state.users = users;
  state.chatRaw = chatData;
  state.videos = videos;
  state.orders = orders;
}

/**
 * 返回用户数据文件的完整原始内容。
 */
export function getUsersRaw() {
  return state.users;
}

/**
 * 返回 user_list_data.json 中的全部用户。
 */
export function listUsers() {
  return [...state.users];
}

/**
 * 返回聊天数据文件的完整原始内容。
 */
export function getChatRaw() {
  return state.chatRaw;
}

export function listVideos() {
  return [...state.videos];
}

/**
 * 返回 order.json 中的全部订单（data.orders）。
 */
export function listOrders() {
  return [...state.orders];
}

/**
 * 监听数据文件变化并自动重载。
 */
export function startWatching(onReload) {
  if (watchers.length > 0) return;

  for (const file of Object.values(dataFiles)) {
    if (!fs.existsSync(file)) continue;

    let timer = null;
    try {
      const watcher = fs.watch(file, () => {
        clearTimeout(timer);
        timer = setTimeout(() => {
          try {
            reload();
            onReload?.(file);
          } catch (err) {
            console.error(
              `[nullmock] 自动重载失败 (${path.basename(file)}): ${err.message}`,
            );
          }
        }, 150);
      });
      watcher.on('error', (err) => {
        console.error(`[nullmock] 监听 ${path.basename(file)} 失败: ${err.message}`);
      });
      watchers.push(watcher);
    } catch (err) {
      console.warn(`[nullmock] 无法监听 ${path.basename(file)}: ${err.message}`);
    }
  }
}
