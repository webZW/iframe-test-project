#!/bin/bash

echo "🛑 停止iframe跨域测试服务器..."

PROJECT_DIR="/Users/poitech/SELF_DEVELOP/iframe-test-project"

# 停止服务器
if [ -f "$PROJECT_DIR/server_a.pid" ]; then
    kill $(cat "$PROJECT_DIR/server_a.pid") 2>/dev/null
    rm "$PROJECT_DIR/server_a.pid"
    echo "✅ 域名A服务器已停止"
fi

if [ -f "$PROJECT_DIR/server_b.pid" ]; then
    kill $(cat "$PROJECT_DIR/server_b.pid") 2>/dev/null
    rm "$PROJECT_DIR/server_b.pid"
    echo "✅ 域名B服务器已停止"
fi

if [ -f "$PROJECT_DIR/server_c.pid" ]; then
    kill $(cat "$PROJECT_DIR/server_c.pid") 2>/dev/null
    rm "$PROJECT_DIR/server_c.pid"
    echo "✅ 域名C服务器已停止"
fi

# 清理可能残留的Python HTTP服务器进程
pkill -f "python.*http.server.*808[0-2]" 2>/dev/null

echo "🎉 所有服务器已停止"
