#!/bin/bash

# nginx配置测试脚本
# 用于测试不同的iframe访问策略

PROJECT_DIR="/Users/poitech/SELF_DEVELOP/iframe-test-project"
NGINX_DIR="$PROJECT_DIR/nginx"

echo "🔧 nginx iframe访问策略测试工具"
echo "=================================="

# 检查nginx是否安装
if ! command -v nginx &> /dev/null; then
    echo "❌ nginx 未安装，请先安装 nginx"
    exit 1
fi

# 停止现有服务
echo "🛑 停止现有服务..."
nginx -s quit 2>/dev/null || true
sudo pkill -f nginx 
./stop-simple-servers.sh 2>/dev/null || true
sleep 2

# 显示可用配置
echo ""
echo "📋 可用的nginx配置："
echo "1. nginx-strict.conf     - 严格策略（测试iframe被阻止）"
echo "2. nginx-permissive.conf - 宽松策略（允许所有iframe）"
echo "3. nginx-mixed.conf      - 混合策略（不同层级不同策略）"
echo "4. nginx.conf           - 原始配置"
echo "5. nginx-online.conf     - 线上模式测试"
echo "6. 使用Python服务器     - 回到简单测试环境"
echo ""

# 获取用户选择
read -p "请选择配置 (1-6): " choice

case $choice in
    1)
        CONFIG_FILE="$NGINX_DIR/nginx-strict.conf"
        CONFIG_NAME="严格策略"
        ;;
    2)
        CONFIG_FILE="$NGINX_DIR/nginx-permissive.conf"
        CONFIG_NAME="宽松策略"
        ;;
    3)
        CONFIG_FILE="$NGINX_DIR/nginx-mixed.conf"
        CONFIG_NAME="混合策略"
        ;;
    4)
        CONFIG_FILE="$NGINX_DIR/nginx.conf"
        CONFIG_NAME="原始配置"
        ;;
    5)
        CONFIG_FILE="$NGINX_DIR/nginx-online.conf"
        CONFIG_NAME="线上模式测试"
        ;;
    6)
        echo "🐍 启动Python服务器..."
        ./start-simple-servers.sh
        exit 0
        ;;
    *)
        echo "❌ 无效选择"
        exit 1
        ;;
esac

echo ""
echo "🚀 启动nginx服务 - $CONFIG_NAME"
echo "配置文件: $CONFIG_FILE"

# 测试配置文件
if nginx -t -c "$CONFIG_FILE"; then
    echo "✅ 配置文件测试通过"
else
    echo "❌ 配置文件测试失败"
    exit 1
fi

# 启动nginx
if nginx -c "$CONFIG_FILE"; then
    echo "✅ nginx服务启动成功"
else
    echo "❌ nginx服务启动失败"
    exit 1
fi

# 等待服务启动
sleep 5

# 测试服务状态
echo ""
echo "🔍 测试服务状态..."
for port in 8080 8081 8082; do
    if curl -s -o /dev/null -w "%{http_code}" "http://localhost:$port" | grep -q "200"; then
        echo "✅ 端口 $port 服务正常"
    else
        echo "❌ 端口 $port 服务异常"
    fi
done

echo ""
echo "🎉 nginx服务启动完成！"
echo ""
echo "📋 测试地址:"
echo "   🌐 域名 A (最外层): http://localhost:8080"
echo "   🔗 域名 B (中间层): http://localhost:8081"  
echo "   🎯 域名 C (最内层): http://localhost:8082"
echo ""
echo "📝 当前配置: $CONFIG_NAME"
echo ""

case $choice in
    1)
        echo "🔒 严格策略测试要点:"
        echo "   - 域名A: 完全禁止iframe嵌套 (X-Frame-Options: DENY)"
        echo "   - 域名B: 只允许同源嵌套 (X-Frame-Options: SAMEORIGIN)"
        echo "   - 域名C: 允许特定域名嵌套"
        echo "   - 预期: 页面可能无法正常嵌套显示"
        ;;
    2)
        echo "🔓 宽松策略测试要点:"
        echo "   - 所有域名: 允许任意iframe嵌套"
        echo "   - CSP: frame-ancestors *"
        echo "   - CORS: 完全开放"
        echo "   - 预期: 所有iframe都能正常嵌套"
        ;;
    3)
        echo "⚖️ 混合策略测试要点:"
        echo "   - 域名A: 允许嵌套B和C"
        echo "   - 域名B: 只允许被A嵌套，可嵌套C"
        echo "   - 域名C: 只允许被B嵌套"
        echo "   - 预期: 按层级控制访问权限"
        ;;
    4)
        echo "📄 原始配置测试要点:"
        echo "   - 基础CORS支持"
        echo "   - X-Frame-Options: SAMEORIGIN"
        echo "   - 标准跨域策略"
        ;;
esac

echo ""
echo "🔍 测试建议:"
echo "   1. 打开浏览器访问 http://localhost:8080"
echo "   2. 打开开发者工具查看控制台"
echo "   3. 观察iframe加载情况和错误信息"
echo "   4. 测试PostMessage通信功能"
echo "   5. 检查网络面板的响应头"
echo ""
echo "🛑 停止服务: nginx -s quit"
