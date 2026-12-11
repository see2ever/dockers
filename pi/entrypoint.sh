#!/bin/sh
set -e

# ~/.pi 被宿主机挂载后镜像内的扩展不可见，启动时用镜像里的 /tmp/pi-npm 覆盖回去
# 比对 package-lock.json，镜像内容没变就跳过，避免每次启动都重写宿主目录
if [ -d /tmp/pi-npm ]; then
  mkdir -p /home/node/.pi/agent
  if ! cmp -s /tmp/pi-npm/package-lock.json /home/node/.pi/agent/npm/package-lock.json; then
    rm -rf /home/node/.pi/agent/npm
    cp -R /tmp/pi-npm /home/node/.pi/agent/npm
  fi
fi

exec "$@"
