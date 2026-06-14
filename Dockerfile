FROM node:20-slim

# 安装 git（使用 root）
RUN apt-get update && apt-get install -y git && rm -rf /var/lib/apt/lists/*

# 设置用户 HOME 路径与挂载路径一致
ENV HOME=/home/opencode

# 全局安装 skills
RUN npm install -g skills && rm -rf /home/opencode/.npm /root/.npm

ENV TZ=Asia/Shanghai
ENV NPM_CONFIG_REGISTRY=https://registry.npmmirror.com

CMD ["tail", "-f", "/dev/null"]
