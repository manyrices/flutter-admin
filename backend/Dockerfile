FROM node:22-alpine

WORKDIR /app

# 后端零依赖，这一步只是保留标准的 Node 构建流程
COPY package*.json ./
RUN npm install --omit=dev

COPY . .

ENV NODE_ENV=production
ENV PORT=8080
EXPOSE 8080

CMD ["node", "server.js"]
