# nginx iframe配置测试指南

## 🎯 测试目标

通过不同的nginx配置验证各种iframe访问策略的效果，包括：
- X-Frame-Options 头部的不同设置
- Content-Security-Policy 的 frame-ancestors 指令
- CORS 策略对跨域访问的影响

## 🔧 可用配置

### 1. 严格策略 (`nginx-strict.conf`)

```nginx
# 域名A: 完全禁止iframe嵌套
add_header X-Frame-Options "DENY" always;
add_header Content-Security-Policy "frame-ancestors 'none';" always;

# 域名B: 只允许同源嵌套  
add_header X-Frame-Options "SAMEORIGIN" always;
add_header Content-Security-Policy "frame-ancestors 'self';" always;

# 域名C: 允许特定域名嵌套
add_header X-Frame-Options "ALLOWALL" always;
add_header Content-Security-Policy "frame-ancestors 'self' http://localhost:8081 http://localhost:8080;" always;
```

**预期效果**:
- ❌ 域名A无法被任何页面嵌套
- ⚠️ 域名B只能被同源页面嵌套
- ✅ 域名C可以被指定域名嵌套

### 2. 宽松策略 (`nginx-permissive.conf`)

```nginx
# 所有域名: 允许任意iframe嵌套
add_header Content-Security-Policy "frame-ancestors *;" always;
# 不设置 X-Frame-Options 或设为 ALLOWALL

# 宽松的CORS
add_header Access-Control-Allow-Origin "*" always;
add_header Access-Control-Allow-Methods "*" always;
add_header Access-Control-Allow-Headers "*" always;
```

**预期效果**:
- ✅ 所有页面都可以被任意域名嵌套
- ✅ 完全开放的跨域访问
- ✅ iframe嵌套完全正常工作

### 3. 混合策略 (`nginx-mixed.conf`)

```nginx
# 域名A: 作为容器，允许嵌套其他页面
add_header X-Frame-Options "SAMEORIGIN" always;
add_header Content-Security-Policy "frame-src 'self' http://localhost:8081 http://localhost:8082; frame-ancestors 'self';" always;

# 域名B: 选择性允许
add_header X-Frame-Options "ALLOW-FROM http://localhost:8080" always;
add_header Content-Security-Policy "frame-ancestors 'self' http://localhost:8080; frame-src 'self' http://localhost:8082;" always;

# 域名C: 严格限制
add_header X-Frame-Options "ALLOW-FROM http://localhost:8081" always;
add_header Content-Security-Policy "frame-ancestors http://localhost:8081;" always;
```

**预期效果**:
- ✅ A可以嵌套B和C
- ✅ B只能被A嵌套，可以嵌套C
- ✅ C只能被B嵌套
- 🎯 实现层级化的访问控制

## 🚀 使用方法

### 1. 启动测试

```bash
cd /Users/poitech/SELF_DEVELOP/iframe-test-project
./test-nginx-configs.sh
```

### 2. 选择配置

脚本会提示选择配置：
```
1. nginx-strict.conf     - 严格策略
2. nginx-permissive.conf - 宽松策略  
3. nginx-mixed.conf      - 混合策略
4. nginx.conf           - 原始配置
5. 使用Python服务器     - 简单测试环境
```

### 3. 访问测试页面

- **主页面**: http://localhost:8080
- **中间层**: http://localhost:8081
- **内层页面**: http://localhost:8082

## 🔍 测试要点

### A. X-Frame-Options 测试

| 值 | 效果 | 测试方法 |
|---|---|---|
| `DENY` | 完全禁止嵌套 | 页面无法在iframe中显示 |
| `SAMEORIGIN` | 只允许同源嵌套 | 只有相同域名可以嵌套 |
| `ALLOW-FROM uri` | 允许特定域名嵌套 | 只有指定域名可以嵌套 |

### B. Content-Security-Policy 测试

| frame-ancestors 值 | 效果 | 测试方法 |
|---|---|---|
| `'none'` | 禁止所有嵌套 | 等同于 X-Frame-Options: DENY |
| `'self'` | 只允许同源 | 等同于 X-Frame-Options: SAMEORIGIN |
| `*` | 允许所有域名 | 任意页面都可以嵌套 |
| `http://domain.com` | 允许特定域名 | 只有指定域名可以嵌套 |

### C. CORS 策略测试

| 配置 | 效果 | 测试方法 |
|---|---|---|
| `Access-Control-Allow-Origin: *` | 允许所有跨域请求 | PostMessage通信正常 |
| `Access-Control-Allow-Origin: domain` | 只允许特定域名 | 限制跨域通信 |
| 无CORS头 | 浏览器默认策略 | 可能阻止某些跨域操作 |

## 🧪 具体测试步骤

### 1. 严格策略测试

```bash
./test-nginx-configs.sh
# 选择 1 (严格策略)
```

**观察要点**:
- 打开 http://localhost:8080
- 检查浏览器控制台是否有iframe加载错误
- 查看网络面板的响应头
- 测试PostMessage通信是否受影响

**预期结果**:
```
Refused to display 'http://localhost:8080' in a frame because it set 'X-Frame-Options' to 'deny'.
```

### 2. 宽松策略测试

```bash
./test-nginx-configs.sh  
# 选择 2 (宽松策略)
```

**观察要点**:
- 所有iframe都应该正常加载
- PostMessage通信完全正常
- 没有跨域相关的错误信息

### 3. 混合策略测试

```bash
./test-nginx-configs.sh
# 选择 3 (混合策略)  
```

**观察要点**:
- 验证层级化的访问控制
- 检查每一层的嵌套权限
- 测试不同层级之间的通信

## 📊 测试结果记录

### 测试表格

| 配置策略 | 域名A→B嵌套 | 域名B→C嵌套 | PostMessage通信 | 控制台错误 |
|---------|------------|------------|----------------|-----------|
| 严格策略 | ❌ | ❌ | ✅ | X-Frame-Options错误 |
| 宽松策略 | ✅ | ✅ | ✅ | 无错误 |
| 混合策略 | ✅ | ✅ | ✅ | 无错误 |
| 原始配置 | ✅ | ✅ | ✅ | 无错误 |

### 响应头对比

**严格策略响应头**:
```http
X-Frame-Options: DENY
Content-Security-Policy: frame-ancestors 'none';
```

**宽松策略响应头**:
```http
Content-Security-Policy: frame-ancestors *;
Access-Control-Allow-Origin: *
```

**混合策略响应头**:
```http
X-Frame-Options: ALLOW-FROM http://localhost:8080
Content-Security-Policy: frame-ancestors 'self' http://localhost:8080;
```

## 🛠️ 高级测试

### 1. 自定义测试

修改配置文件中的策略：

```nginx
# 测试特定场景
add_header X-Frame-Options "ALLOW-FROM https://trusted-domain.com" always;
add_header Content-Security-Policy "frame-ancestors 'self' https://trusted-domain.com;" always;
```

### 2. 浏览器兼容性测试

在不同浏览器中测试：
- Chrome/Edge (Blink引擎)
- Firefox (Gecko引擎)  
- Safari (WebKit引擎)

### 3. 网络工具验证

使用curl检查响应头：
```bash
curl -I http://localhost:8080
curl -I http://localhost:8081  
curl -I http://localhost:8082
```

## 🔧 故障排除

### 常见问题

1. **nginx启动失败**
   - 检查配置文件语法: `nginx -t -c config_file`
   - 检查端口占用: `lsof -i :8080`

2. **iframe加载失败**
   - 检查X-Frame-Options设置
   - 查看CSP策略配置
   - 验证域名匹配

3. **PostMessage不工作**
   - 检查CORS配置
   - 验证消息格式和目标源

### 调试命令

```bash
# 检查nginx进程
ps aux | grep nginx

# 检查端口监听
netstat -tlnp | grep :808

# 重启nginx
nginx -s reload

# 停止nginx
nginx -s quit
```

## 📚 参考资料

- [MDN - X-Frame-Options](https://developer.mozilla.org/en-US/docs/Web/HTTP/Headers/X-Frame-Options)
- [MDN - CSP frame-ancestors](https://developer.mozilla.org/en-US/docs/Web/HTTP/Headers/Content-Security-Policy/frame-ancestors)
- [MDN - CORS](https://developer.mozilla.org/en-US/docs/Web/HTTP/CORS)
- [nginx配置文档](http://nginx.org/en/docs/)
