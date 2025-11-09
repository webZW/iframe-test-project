#!/bin/bash

# iframe 跨域测试环境启动脚本
# 作者: AI Assistant
# 用途: 启动 nginx 服务器并配置域名解析

echo "🚀 启动 iframe 跨域测试环境..."

# 检查是否为 root 用户
if [ "$EUID" -ne 0 ]; then
    echo "❌ 请使用 sudo 运行此脚本"
    exit 1
fi

# 项目根目录
PROJECT_DIR="/Users/poitech/SELF_DEVELOP/iframe-test-project"
NGINX_CONF="$PROJECT_DIR/nginx/nginx.conf"
HOSTS_FILE="/etc/hosts"

echo "📁 项目目录: $PROJECT_DIR"

# 1. 备份原始 hosts 文件
if [ ! -f "$HOSTS_FILE.backup" ]; then
    echo "💾 备份原始 hosts 文件..."
    cp "$HOSTS_FILE" "$HOSTS_FILE.backup"
fi

# 2. 添加域名解析到 hosts 文件
echo "🌐 配置域名解析..."

# 检查是否已经添加了测试域名
if ! grep -q "testA.poi-t.cn" "$HOSTS_FILE"; then
    echo "➕ 添加测试域名到 hosts 文件..."
    cat >> "$HOSTS_FILE" << EOF

# iframe 跨域测试域名 - 由 iframe-test-project 添加
127.0.0.1    testA.poi-t.cn
127.0.0.1    testB.poi-t.cn  
127.0.0.1    testC.poi-t.cn
EOF
    echo "✅ 域名解析配置完成"
else
    echo "✅ 测试域名已存在于 hosts 文件中"
fi

# 3. 检查 nginx 是否已安装
if ! command -v nginx &> /dev/null; then
    echo "❌ nginx 未安装，请先安装 nginx"
    echo "   macOS: brew install nginx"
    echo "   Ubuntu: sudo apt-get install nginx"
    echo "   CentOS: sudo yum install nginx"
    exit 1
fi

# 4. 停止现有的 nginx 服务
echo "🛑 停止现有的 nginx 服务..."
nginx -s quit 2>/dev/null || true
sleep 2

# 5. 启动 nginx 服务
echo "🔄 启动 nginx 服务..."
if nginx -c "$NGINX_CONF" -t; then
    nginx -c "$NGINX_CONF"
    echo "✅ nginx 服务启动成功"
else
    echo "❌ nginx 配置文件测试失败"
    exit 1
fi

# 6. 验证服务状态
echo "🔍 验证服务状态..."
sleep 2

# 检查端口是否监听
if lsof -i :80 &> /dev/null; then
    echo "✅ nginx 正在监听端口 80"
else
    echo "❌ nginx 未能正确启动"
    exit 1
fi

# 7. 测试域名访问
echo "🧪 测试域名访问..."

for domain in "testA.poi-t.cn" "testB.poi-t.cn" "testC.poi-t.cn"; do
    if curl -s -o /dev/null -w "%{http_code}" "http://$domain" | grep -q "200"; then
        echo "✅ $domain 访问正常"
    else
        echo "⚠️  $domain 访问异常"
    fi
done

echo ""
echo "🎉 iframe 跨域测试环境启动完成！"
echo ""
echo "📋 测试地址:"
echo "   🌐 域名 A (最外层): http://testA.poi-t.cn"
echo "   🔗 域名 B (中间层): http://testB.poi-t.cn"  
echo "   🎯 域名 C (最内层): http://testC.poi-t.cn"
echo ""
echo "📝 测试说明:"
echo "   1. 打开浏览器访问 http://testA.poi-t.cn"
echo "   2. 页面会自动嵌套显示 B 和 C 域名的内容"
echo "   3. 使用页面上的按钮测试跨域通信功能"
echo "   4. 查看浏览器控制台了解跨域限制详情"
echo ""
echo "🛑 停止服务:"
echo "   sudo $PROJECT_DIR/stop-test.sh"
echo ""
