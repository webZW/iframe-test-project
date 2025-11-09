#!/usr/bin/env python3
"""
测试不同nginx配置的HTTP响应头
模拟不同的iframe访问策略
"""

import http.server
import socketserver
import threading
import time
import os

class StrictPolicyHandler(http.server.SimpleHTTPRequestHandler):
    """严格策略 - 禁止iframe嵌套"""
    def __init__(self, *args, **kwargs):
        super().__init__(*args, directory="/Users/poitech/SELF_DEVELOP/iframe-test-project/www/testA", **kwargs)
    
    def end_headers(self):
        # 严格的iframe策略
        self.send_header('X-Frame-Options', 'DENY')
        self.send_header('Content-Security-Policy', "frame-ancestors 'none';")
        self.send_header('Access-Control-Allow-Origin', '*')
        super().end_headers()

class ModeratePolicyHandler(http.server.SimpleHTTPRequestHandler):
    """中等策略 - 只允许同源嵌套"""
    def __init__(self, *args, **kwargs):
        super().__init__(*args, directory="/Users/poitech/SELF_DEVELOP/iframe-test-project/www/testB", **kwargs)
    
    def end_headers(self):
        # 中等的iframe策略
        self.send_header('X-Frame-Options', 'SAMEORIGIN')
        self.send_header('Content-Security-Policy', "frame-ancestors 'self';")
        self.send_header('Access-Control-Allow-Origin', 'http://localhost:8080')
        super().end_headers()

class PermissivePolicyHandler(http.server.SimpleHTTPRequestHandler):
    """宽松策略 - 允许所有iframe嵌套"""
    def __init__(self, *args, **kwargs):
        super().__init__(*args, directory="/Users/poitech/SELF_DEVELOP/iframe-test-project/www/testC", **kwargs)
    
    def end_headers(self):
        # 宽松的iframe策略
        self.send_header('Content-Security-Policy', "frame-ancestors *;")
        self.send_header('Access-Control-Allow-Origin', '*')
        self.send_header('Access-Control-Allow-Methods', 'GET, POST, OPTIONS')
        self.send_header('Access-Control-Allow-Headers', '*')
        super().end_headers()

def start_server(port, handler_class, name):
    """启动HTTP服务器"""
    with socketserver.TCPServer(("", port), handler_class) as httpd:
        print(f"✅ {name} 服务器启动成功 (端口 {port})")
        try:
            httpd.serve_forever()
        except KeyboardInterrupt:
            print(f"🛑 {name} 服务器已停止")

def main():
    print("🔧 启动iframe策略测试服务器...")
    print("=" * 50)
    
    # 服务器配置
    servers = [
        (8080, StrictPolicyHandler, "严格策略 (DENY)"),
        (8081, ModeratePolicyHandler, "中等策略 (SAMEORIGIN)"),
        (8082, PermissivePolicyHandler, "宽松策略 (允许所有)")
    ]
    
    # 启动服务器线程
    threads = []
    for port, handler_class, name in servers:
        thread = threading.Thread(
            target=start_server, 
            args=(port, handler_class, name),
            daemon=True
        )
        thread.start()
        threads.append(thread)
        time.sleep(0.5)
    
    print()
    print("🎉 所有服务器启动完成！")
    print()
    print("📋 测试地址和策略:")
    print("   🔒 严格策略: http://localhost:8080 (X-Frame-Options: DENY)")
    print("   ⚖️ 中等策略: http://localhost:8081 (X-Frame-Options: SAMEORIGIN)")  
    print("   🔓 宽松策略: http://localhost:8082 (允许所有iframe)")
    print()
    print("🔍 测试命令:")
    print("   curl -I http://localhost:8080  # 查看严格策略响应头")
    print("   curl -I http://localhost:8081  # 查看中等策略响应头")
    print("   curl -I http://localhost:8082  # 查看宽松策略响应头")
    print()
    print("📝 预期效果:")
    print("   - 8080: 页面无法在任何iframe中显示")
    print("   - 8081: 页面只能在同源iframe中显示")
    print("   - 8082: 页面可以在任意iframe中显示")
    print()
    print("🛑 停止服务: 按 Ctrl+C")
    print("=" * 50)
    
    try:
        while True:
            time.sleep(1)
    except KeyboardInterrupt:
        print("\n🛑 正在停止所有服务器...")
        print("✅ 测试环境已关闭")

if __name__ == "__main__":
    main()
