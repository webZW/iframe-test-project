#!/usr/bin/env python3
"""
简单的HTTP服务器用于测试iframe跨域功能
使用不同端口模拟不同域名
"""

import http.server
import socketserver
import threading
import time
import os
import sys
from urllib.parse import urlparse

class CORSHTTPRequestHandler(http.server.SimpleHTTPRequestHandler):
    def __init__(self, *args, directory=None, **kwargs):
        super().__init__(*args, directory=directory, **kwargs)
    
    def end_headers(self):
        # 添加CORS头部
        self.send_header('Access-Control-Allow-Origin', '*')
        self.send_header('Access-Control-Allow-Methods', 'GET, POST, OPTIONS')
        self.send_header('Access-Control-Allow-Headers', 'Origin, X-Requested-With, Content-Type, Accept, Authorization')
        self.send_header('X-Frame-Options', 'SAMEORIGIN')
        super().end_headers()
    
    def do_OPTIONS(self):
        self.send_response(200)
        self.end_headers()

def start_server(port, directory, name):
    """启动HTTP服务器"""
    handler = lambda *args, **kwargs: CORSHTTPRequestHandler(*args, directory=directory, **kwargs)
    
    with socketserver.TCPServer(("", port), handler) as httpd:
        print(f"✅ {name} 服务器启动成功")
        print(f"   📍 端口: {port}")
        print(f"   📁 目录: {directory}")
        print(f"   🌐 访问: http://localhost:{port}")
        print()
        
        try:
            httpd.serve_forever()
        except KeyboardInterrupt:
            print(f"🛑 {name} 服务器已停止")

def main():
    print("🚀 启动iframe跨域测试环境...")
    print("=" * 50)
    
    # 项目根目录
    project_dir = "/Users/poitech/SELF_DEVELOP/iframe-test-project"
    
    # 服务器配置
    servers = [
        (8080, f"{project_dir}/www/testA", "域名A (testA.poi-t.cn)"),
        (8081, f"{project_dir}/www/testB", "域名B (testB.poi-t.cn)"),
        (8082, f"{project_dir}/www/testC", "域名C (testC.poi-t.cn)")
    ]
    
    # 检查目录是否存在
    for port, directory, name in servers:
        if not os.path.exists(directory):
            print(f"❌ 目录不存在: {directory}")
            return
    
    # 启动服务器线程
    threads = []
    
    for port, directory, name in servers:
        thread = threading.Thread(
            target=start_server, 
            args=(port, directory, name),
            daemon=True
        )
        thread.start()
        threads.append(thread)
        time.sleep(0.5)  # 稍等一下再启动下一个服务器
    
    print("🎉 所有服务器启动完成！")
    print()
    print("📋 测试地址:")
    print("   🌐 域名 A (最外层): http://localhost:8080")
    print("   🔗 域名 B (中间层): http://localhost:8081")  
    print("   🎯 域名 C (最内层): http://localhost:8082")
    print()
    print("📝 测试说明:")
    print("   1. 打开浏览器访问 http://localhost:8080")
    print("   2. 页面会自动嵌套显示 B 和 C 域名的内容")
    print("   3. 使用页面上的按钮测试跨域通信功能")
    print("   4. 查看浏览器控制台了解跨域限制详情")
    print()
    print("🛑 停止服务: 按 Ctrl+C")
    print("=" * 50)
    
    try:
        # 保持主线程运行
        while True:
            time.sleep(1)
    except KeyboardInterrupt:
        print("\n🛑 正在停止所有服务器...")
        print("✅ 测试环境已关闭")

if __name__ == "__main__":
    main()
