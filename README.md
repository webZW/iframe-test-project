# iframe 跨域测试环境

这是一个用于测试嵌套 iframe 跨域问题的完整测试环境，模拟了三层域名嵌套的场景。

## 🎯 项目目标

测试和演示以下跨域场景：
- **域名 A** (`testA.poi-t.cn`) 嵌套 **域名 B** (`testB.poi-t.cn`)
- **域名 B** (`testB.poi-t.cn`) 嵌套 **域名 C** (`testC.poi-t.cn`)
- 三个域名共享相同主域名 `poi-t.cn`，但子域名不同

## 📁 项目结构

```
iframe-test-project/
├── nginx/
│   ├── nginx.conf                 # 基础 nginx 配置
│   └── nginx-cors-solution.conf   # 包含 CORS 解决方案的配置
├── www/
│   ├── testA/
│   │   └── index.html            # 域名 A 页面（最外层）
│   ├── testB/
│   │   └── index.html            # 域名 B 页面（中间层）
│   └── testC/
│       └── index.html            # 域名 C 页面（最内层）
├── start-test.sh                 # 启动测试环境脚本
├── stop-test.sh                  # 停止测试环境脚本
└── README.md                     # 项目说明文档
```

## 🚀 快速开始

### 1. 环境要求

- **操作系统**: macOS / Linux
- **Web 服务器**: nginx
- **权限**: sudo 权限（用于修改 hosts 文件）

### 2. 安装 nginx

```bash
# macOS
brew install nginx

# Ubuntu/Debian
sudo apt-get install nginx

# CentOS/RHEL
sudo yum install nginx
```

### 3. 启动测试环境

```bash
# 进入项目目录
cd /Users/poitech/SELF_DEVELOP/iframe-test-project

# 启动测试环境（需要 sudo 权限）
sudo ./start-test.sh
```

### 4. 访问测试页面

打开浏览器访问：**http://testA.poi-t.cn**

## 🧪 测试功能

### 页面层级结构

```
testA.poi-t.cn (最外层)
    └── iframe: testB.poi-t.cn (中间层)
            └── iframe: testC.poi-t.cn (最内层)
```

### 测试项目

1. **跨域访问测试**
   - 测试 iframe 之间的直接 DOM 访问
   - 验证同源策略的限制

2. **PostMessage 通信测试**
   - 父子页面之间的消息传递
   - 跨域消息的安全验证

3. **Cookie 和存储测试**
   - 跨域 Cookie 共享
   - LocalStorage 隔离验证

4. **多层嵌套通信**
   - A → B → C 的消息传递链
   - 消息转发和路由机制

## 🔧 跨域解决方案

### 1. 基础配置 (`nginx.conf`)

```nginx
# 允许被嵌入到 iframe 中
add_header X-Frame-Options "SAMEORIGIN" always;

# 基础 CORS 支持
add_header Access-Control-Allow-Origin "*" always;
add_header Access-Control-Allow-Methods "GET, POST, OPTIONS" always;
```

### 2. 完整解决方案 (`nginx-cors-solution.conf`)

包含三种不同的跨域策略：

#### 域名 A - 宽松策略
```nginx
# 允许所有跨域请求
add_header Access-Control-Allow-Origin "*" always;
add_header X-Frame-Options "ALLOWALL" always;
```

#### 域名 B - 同域策略  
```nginx
# 只允许同主域名
add_header Access-Control-Allow-Origin "http://testA.poi-t.cn" always;
add_header X-Frame-Options "SAMEORIGIN" always;
```

#### 域名 C - 严格策略
```nginx
# 只允许特定域名
add_header Access-Control-Allow-Origin "http://testB.poi-t.cn" always;
add_header X-Frame-Options "ALLOW-FROM http://testB.poi-t.cn" always;
```

### 3. JavaScript 解决方案

#### PostMessage 通信
```javascript
// 发送消息
iframe.contentWindow.postMessage(message, 'http://target-domain.com');

// 接收消息
window.addEventListener('message', function(event) {
    if (event.origin === 'http://trusted-domain.com') {
        // 处理消息
    }
});
```

#### 域名设置
```javascript
// 设置 document.domain 为主域名（仅适用于子域名）
document.domain = 'poi-t.cn';
```

## 🐛 常见跨域问题

### 1. iframe 被阻止加载

**错误**: `Refused to display in a frame because it set 'X-Frame-Options' to 'deny'`

**解决方案**:
```nginx
# 移除或修改 X-Frame-Options
add_header X-Frame-Options "SAMEORIGIN" always;
# 或使用 CSP
add_header Content-Security-Policy "frame-ancestors 'self' *.poi-t.cn;" always;
```

### 2. 无法访问 iframe 内容

**错误**: `Blocked a frame with origin "http://testA.poi-t.cn" from accessing a cross-origin frame`

**解决方案**:
- 使用 PostMessage API 进行通信
- 设置 `document.domain` 为相同的主域名

### 3. Cookie 无法共享

**解决方案**:
```nginx
# 设置 Cookie 的 Domain 为主域名
add_header Set-Cookie "name=value; Domain=.poi-t.cn; Path=/; SameSite=None; Secure" always;
```

## 📊 测试结果分析

### 预期行为

1. **直接 DOM 访问**: ❌ 被同源策略阻止
2. **PostMessage 通信**: ✅ 正常工作
3. **Cookie 共享**: ⚠️ 需要正确配置
4. **LocalStorage**: ❌ 各域名独立

### 浏览器控制台日志

测试时请关注浏览器控制台的以下信息：
- CORS 错误信息
- Frame 加载状态
- PostMessage 通信日志
- 安全策略警告

## 🛑 停止测试环境

```bash
# 停止服务并清理配置
sudo ./stop-test.sh
```

## 📚 扩展阅读

- [MDN - Same-origin policy](https://developer.mozilla.org/en-US/docs/Web/Security/Same-origin_policy)
- [MDN - Window.postMessage()](https://developer.mozilla.org/en-US/docs/Web/API/Window/postMessage)
- [MDN - X-Frame-Options](https://developer.mozilla.org/en-US/docs/Web/HTTP/Headers/X-Frame-Options)
- [CORS 详解](https://developer.mozilla.org/en-US/docs/Web/HTTP/CORS)

## 🤝 贡献

欢迎提交 Issue 和 Pull Request 来改进这个测试环境。

## 📄 许可证

MIT License
