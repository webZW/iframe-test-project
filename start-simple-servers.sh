#!/bin/bash

echo "🚀 启动简单的iframe跨域测试环境..."

# 项目根目录
PROJECT_DIR="/Users/poitech/SELF_DEVELOP/iframe-test-project"

# 启动三个Python HTTP服务器
echo "启动域名A服务器 (端口8080)..."
cd "$PROJECT_DIR/www/testA"
/opt/anaconda3/bin/python -m http.server 8080 &
SERVER_A_PID=$!

echo "启动域名B服务器 (端口8081)..."
cd "$PROJECT_DIR/www/testB"
/opt/anaconda3/bin/python -m http.server 8081 &
SERVER_B_PID=$!

echo "启动域名C服务器 (端口8082)..."
cd "$PROJECT_DIR/www/testC"
/opt/anaconda3/bin/python -m http.server 8082 &
SERVER_C_PID=$!

# 等待服务器启动
sleep 2

echo ""
echo "🎉 所有服务器启动完成！"
echo ""
echo "📋 测试地址:"
echo "   🌐 域名 A (最外层): http://localhost:8080"
echo "   🔗 域名 B (中间层): http://localhost:8081"  
echo "   🎯 域名 C (最内层): http://localhost:8082"
echo ""
echo "📝 测试说明:"
echo "   1. 打开浏览器访问 http://localhost:8080"
echo "   2. 页面会自动嵌套显示 B 和 C 域名的内容"
echo "   3. 使用页面上的按钮测试跨域通信功能"
echo "   4. 查看浏览器控制台了解跨域限制详情"
echo ""
echo "🛑 停止服务: 运行 ./stop-simple-servers.sh"
echo ""

# 保存PID到文件
echo "$SERVER_A_PID" > "$PROJECT_DIR/server_a.pid"
echo "$SERVER_B_PID" > "$PROJECT_DIR/server_b.pid"
echo "$SERVER_C_PID" > "$PROJECT_DIR/server_c.pid"

# 等待用户中断
wait
