/**
 * 带 HTTP 状态码的业务错误，由统一错误处理中间件序列化为响应。
 */
export class ApiError extends Error {
  constructor(status, message, code = status) {
    super(message);
    this.name = 'ApiError';
    this.status = status;
    this.code = code;
  }
}
