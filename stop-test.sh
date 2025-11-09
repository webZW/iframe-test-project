#!/bin/bash

# iframe 跨域测试环境停止脚本
# 作者: AI Assistant
# 用途: 停止 nginx 服务器并清理配置

echo "🛑 停止 iframe 跨域测试环境..."

# 检查是否为 root 用户
if [ "$EUID" -ne 0 ]; then
    echo "❌ 请使用 sudo 运行此脚本"
    exit 1
fi

HOSTS_FILE="/etc/hosts"

# 1. 停止 nginx 服务
echo "🔄 停止 nginx 服务..."
if pgrep nginx > /dev/null; then
    nginx -s quit
    sleep 2
    
    # 如果还有进程，强制杀死
    if pgrep nginx > /dev/null; then
        echo "⚠️  强制停止 nginx 进程..."
        pkill -9 nginx
    fi
    
    echo "✅ nginx 服务已停止"
else
    echo "ℹ️  nginx 服务未运行"
fi

# 2. 询问是否清理 hosts 文件
echo ""
read -p "🗑️  是否要从 hosts 文件中移除测试域名? (y/N): " -n 1 -r
echo ""

if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo "🧹 清理 hosts 文件..."
    
    # 移除测试域名相关行
    if grep -q "iframe 跨域测试域名" "$HOSTS_FILE"; then
        # 创建临时文件，移除测试域名部分
        awk '
        /# iframe 跨域测试域名/ { skip = 1; next }
        skip && /^$/ { skip = 0; next }
        skip && /^127\.0\.0\.1.*poi-t\.cn/ { next }
        !skip { print }
        ' "$HOSTS_FILE" > "$HOSTS_FILE.tmp"
        
        mv "$HOSTS_FILE.tmp" "$HOSTS_FILE"
        echo "✅ 测试域名已从 hosts 文件中移除"
    else
        echo "ℹ️  hosts 文件中未找到测试域名"
    fi
else
    echo "ℹ️  保留 hosts 文件中的测试域名"
fi

# 3. 验证清理结果
echo "🔍 验证清理结果..."

if ! pgrep nginx > /dev/null; then
    echo "✅ nginx 进程已完全停止"
else
    echo "⚠️  仍有 nginx 进程在运行"
fi

if ! lsof -i :80 &> /dev/null; then
    echo "✅ 端口 80 已释放"
else
    echo "⚠️  端口 80 仍被占用"
fi

echo ""
echo "🎉 iframe 跨域测试环境已停止！"
echo ""
echo "📋 如需重新启动:"
echo "   sudo /Users/poitech/SELF_DEVELOP/iframe-test-project/start-test.sh"
echo ""
