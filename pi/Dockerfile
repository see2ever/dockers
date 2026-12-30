FROM node:24.18.0-trixie-slim

ENV LANG=C.UTF-8 LC_ALL=C.UTF-8 TZ=Asia/Singapore

# 基础工具 + Python（含 pip）+ PDF/Office 系统依赖
RUN apt-get update \
  && apt-get install -y --no-install-recommends \
     curl ca-certificates vim git gh \
     python3 python3-pip python-is-python3 \
     qpdf poppler-utils \
     tesseract-ocr tesseract-ocr-chi-sim \
  && rm -rf /var/lib/apt/lists/*

# Python 库（Debian trixie 有 PEP 668 限制，容器内用 --break-system-packages 是安全的）
RUN python3 -m pip install --break-system-packages --no-cache-dir \
     pypdf pdfplumber reportlab \
     pytesseract pdf2image \
     openpyxl python-pptx

# 安装 pi 本体；docx/pptxgenjs 装到根 /node_modules，任意路径下 CJS/ESM 都可解析
RUN npm install -g @earendil-works/pi-coding-agent@1.12.0 \
  && npm install -g docx pptxgenjs \
  && corepack enable pnpm

# 安装 rtk（install.sh 锁到 commit，binary 锁到 release 版本）
RUN curl -fsSL https://raw.githubusercontent.com/rtk-ai/rtk/ef7b6a06737aac64203b0d87cb779c8df592af43/install.sh \
  | RTK_VERSION=v1.3.0 RTK_INSTALL_DIR=/usr/local/bin sh

# 切到 node 用户，装扩展（会写入 /home/node/.pi/agent/npm）
USER node

RUN git config --global core.editor true \
  && pi install npm:@ff-labs/pi-fff \
  && pi install npm:pi-rtk-optimizer \
  && pi install npm:pi-cache-graph \
  && pi install npm:pi-web-access \
  && pi install npm:@gotgenes/pi-permission-system \
  && pi install npm:pi-mcp-adapter \
  && pi install npm:pi-mono-figma \
  && pi install npm:pi-powerpoint

# ~/.pi 运行时会被宿主机挂载覆盖，先把扩展挪到镜像内独立路径，由 entrypoint 注入
RUN mv /home/node/.pi/agent/npm /tmp/pi-npm

COPY --chown=node:node --chmod=755 entrypoint.sh /home/node/entrypoint.sh
ENTRYPOINT ["/home/node/entrypoint.sh"]
