# Browser VNC Universal - GPU 优化版

一个基于 Docker 的通用浏览器 VNC 容器，支持完整的 GPU 硬件加速功能。

## 🚀 快速开始

### 1. 清理旧容器和镜像
```bash
# 停止并删除现有容器
docker stop browser-vnc-universal 2>/dev/null || true
docker rm browser-vnc-universal 2>/dev/null || true

# 清理构建缓存
docker builder prune -f
```

### 2. 构建镜像
```bash
docker build -t browser-vnc-universal:v14 .
```

### 3. 运行容器

#### NVIDIA GPU 运行（Xorg 模式 - 完整硬件加速）
```bash
docker run -d \
  --name browser-vnc-universal \
  --runtime=nvidia --gpus all \
  --privileged \
  --device /dev/dri:/dev/dri \
  -p 5901:5901 \
  -p 6091:6091 \
  -p 8761:8761 \
  -e VNC_PASSWORD=vncpass123 \
  -e XSERVER_MODE=xorg \
  -e NVIDIA_DRIVER_CAPABILITIES=graphics,utility,compute,display \
  -e NVIDIA_VISIBLE_DEVICES=all \
  -e SCREEN_RESOLUTION=2560x1440 \
  -e BROWSER_URL=http://192.168.2.106:8090 \
  browser-vnc-universal:v14
```

#### NVIDIA GPU 运行（Xvfb 模式 - SwiftShader 混合模式）
```bash
docker run -d \
  --name browser-vnc-universal \
  --runtime=nvidia --gpus all \
  --privileged \
  --device /dev/dri:/dev/dri \
  -p 5901:5901 \
  -p 6091:6091 \
  -p 8761:8761 \
  -e VNC_PASSWORD=vncpass123 \
  -e WS_PORT=6091 \
  -e XSERVER_MODE=xvfb \
  -e NVIDIA_DRIVER_CAPABILITIES=graphics,utility,compute,display \
  -e NVIDIA_VISIBLE_DEVICES=all \
  -e BROWSER_URL=http://192.168.2.106:8090 \
  browser-vnc-universal:v14
```

#### AMD GPU 运行
```bash
docker run -d \
  --name browser-vnc-universal \
  --privileged \
  --device /dev/dri:/dev/dri \
  -p 5901:5901 \
  -p 6091:6091 \
  -p 8761:8761 \
  -e VNC_PASSWORD=vncpass123 \
  -e WS_PORT=6091 \
  -e SCREEN_RESOLUTION=2560x1440 \
  browser-vnc-universal:v14
```

#### 自定义分辨率运行
```bash
docker run -d \
  --name browser-vnc-universal \
  --runtime=nvidia --gpus all \
  --privileged \
  --device /dev/dri:/dev/dri \
  -p 5901:5901 \
  -p 6091:6091 \
  -p 8761:8761 \
  -e VNC_PASSWORD=vncpass123 \
  -e WS_PORT=6091 \
  -e SCREEN_RESOLUTION=2560x1440 \
  browser-vnc-universal:v14
```

#### 允许退出全屏运行
```bash
docker run -d \
  --name browser-vnc-universal \
  --runtime=nvidia --gpus all \
  --privileged \
  --device /dev/dri:/dev/dri \
  -p 5901:5901 \
  -p 6091:6091 \
  -p 8761:8761 \
  -e VNC_PASSWORD=vncpass123 \
  -e WS_PORT=6091 \
  -e ALLOW_EXIT_FULLSCREEN=true \
  browser-vnc-universal:v14

#### NVIDIA GPU 运行（Xvfb 模式 - SwiftShader 混合模式）
```bash
docker run -d \
  --name browser-vnc-universal \
  --runtime=nvidia --gpus all \
  --privileged \
  --device /dev/dri:/dev/dri \
  -p 5901:5901 \
  -p 6091:6091 \
  -e VNC_PASSWORD=vncpass123 \
  -e WS_PORT=6091 \
  -e XSERVER_MODE=xvfb \
  -e NVIDIA_DRIVER_CAPABILITIES=graphics,utility,compute,display \
  -e NVIDIA_VISIBLE_DEVICES=all \
  -e BROWSER_URL=http://192.168.2.106:8090 \
  browser-vnc-universal:v13
```

#### AMD GPU 运行
```bash
docker run -d \
  --name browser-vnc-universal \
  --privileged \
  --device /dev/dri:/dev/dri \
  -p 5901:5901 \
  -p 6091:6091 \
  -e VNC_PASSWORD=vncpass123 \
  -e WS_PORT=6091 \
  -e SCREEN_RESOLUTION=2560x1440 \
  browser-vnc-universal:v13
```

#### 自定义分辨率运行
```bash
docker run -d \
  --name browser-vnc-universal \
  --runtime=nvidia --gpus all \
  --privileged \
  --device /dev/dri:/dev/dri \
  -p 5901:5901 \
  -p 6091:6091 \
  -e VNC_PASSWORD=vncpass123 \
  -e WS_PORT=6091 \
  -e SCREEN_RESOLUTION=2560x1440 \
  browser-vnc-universal:v13
```

#### 允许退出全屏运行
```bash
docker run -d \
  --name browser-vnc-universal \
  --runtime=nvidia --gpus all \
  --privileged \
  --device /dev/dri:/dev/dri \
  -p 5901:5901 \
  -p 6091:6091 \
  -e VNC_PASSWORD=vncpass123 \
  -e WS_PORT=6091 \
  -e ALLOW_EXIT_FULLSCREEN=true \
  browser-vnc-universal:v13
```

#### Docker Compose 多实例运行
```bash
docker-compose up -d
```

### 4. 连接服务

#### VNC 连接
- **地址**: `localhost:5901`
- **密码**: `vncpass123`

#### WebSocket 连接
- **VNC 代理地址**: `ws://localhost:6091`
- **说明**: WebSocket 代理服务，用于浏览器端 VNC 客户端（如 noVNC）

#### 文件传输服务
- **地址**: `ws://localhost:8761`
- **说明**: 文件传输 WebSocket 服务，支持通过 WebSocket 上传和下载文件

## 📊 性能特性

### GPU 优化配置
- **理论帧率**: 62.5 FPS (16ms 轮询)
- **响应延迟**: 10ms
- **多线程模式**: 已启用
- **客户端缓存**: 已启用

### 支持的 GPU 类型
- ✅ **NVIDIA GPU**: 完整硬件加速（Xorg 模式）或 SwiftShader 混合模式（Xvfb 模式）
- ✅ **AMD GPU**: OpenGL/Vulkan 支持
- ✅ **软件渲染**: SwiftShader 兜底

### 自动分辨率调整（v13 新特性）
- ✅ **无感同步**: 分辨率自动适应客户端窗口大小
- ✅ **持续监控**: 每 5 秒自动检测分辨率变化
- ✅ **初始分辨率**: 使用 SCREEN_RESOLUTION 环境变量作为初始分辨率
- ✅ **长宽比保持**: 虚拟屏幕大小为 SCREEN_RESOLUTION 的 4 倍，保持长宽比一致
- ✅ **noVNC 拉伸填充**: 完全填充浏览器窗口，无空白区域
- ✅ **动态调整**: 支持运行时动态调整分辨率

#### 自动分辨率调整工作原理

1. 容器启动时，X 服务器的虚拟屏幕大小设置为 SCREEN_RESOLUTION 的 4 倍
2. `auto-resize.sh` 脚本从 `SCREEN_RESOLUTION` 环境变量读取初始分辨率
3. 初次连接时，使用初始分辨率（SCREEN_RESOLUTION）
4. `auto-resize.sh` 脚本每 5 秒检查一次：
   - 检测新 VNC 连接
   - 检测客户端的分辨率调整请求
   - 自动调整服务器端分辨率
5. noVNC 客户端的 `scalingMode = 'stretch'` 会拉伸填充显示内容
6. 浏览器保持 kiosk 模式全屏锁定

#### noVNC 客户端配置

如果您使用 noVNC 客户端，请确保配置以下参数：

```javascript
// 设置显示选项
rfb.scaleViewport = true;
rfb.resizeSession = true;  // 启用会话调整
rfb.scalingMode = 'stretch';  // 拉伸填充，完全适应浏览器窗口
```

#### 查看自动分辨率调整日志

```bash
# 进入容器
docker exec -it browser-vnc-universal bash

# 查看自动分辨率调整日志
tail -f ~/.vnc/auto-resize.log
```

## 🔧 环境变量

| 变量名 | 默认值 | 说明 |
|--------|--------|------|
| `VNC_PASSWORD` | vncpass123 | VNC 连接密码 (≥6位) |
| `VNC_PORT` | 5901 | VNC 端口 |
| `WS_PORT` | 6091 | WebSocket 端口（VNC 代理） |
| `FILE_SERVER_PORT` | 8761 | 文件传输 WebSocket 端口 |
| `DISPLAY` | :1 | X 显示编号 |
| `BROWSER_URL` | https://www.baidu.com | 浏览器启动 URL |
| `SCREEN_RESOLUTION` | 1920x1080 | 屏幕分辨率（格式：宽x高，支持如 2560x1440、3840x2160 等） |
| `ALLOW_EXIT_FULLSCREEN` | false | 是否允许退出全屏（true=允许通过F11退出，false=锁定全屏） |
| `XSERVER_MODE` | xorg | X 服务器模式（xorg 或 xvfb） |
| `NVIDIA_DRIVER_CAPABILITIES` | graphics,utility,compute,display | NVIDIA 驱动功能 |
| `NVIDIA_VISIBLE_DEVICES` | all | 可见的 NVIDIA 设备 |
| `DISABLE_GPU` | (未设置) | 强制禁用 GPU，使用软件渲染（设置为 1） |

## 🛠️ GPU 诊断工具

项目包含完整的 GPU 诊断工具：

```bash
# 进入容器
docker exec -it browser-vnc-universal bash

# 基础 GPU 测试
./gpu-diagnostics/test-gpu.sh

# 深度 GPU 验证
./gpu-diagnostics/verify-gpu.sh

# 浏览器崩溃诊断
./gpu-diagnostics/crash-diagnosis.sh

# 最终 GPU 问题诊断
./gpu-diagnostics/final-diagnosis.sh

# GPU 测试结果分析
./gpu-diagnostics/analyze-gpu-test.sh

# Xorg 配置生成
./gpu-diagnostics/setup-xorg.sh
```

## 📈 性能监控工具

项目包含完整的性能监控工具：

```bash
# 进入容器
docker exec -it browser-vnc-universal bash

# 日志轮转和清理
./log-rotation.sh

# 容器磁盘使用监控
./performance-monitoring/monitor-disk.sh

# VNC 性能测试
./performance-monitoring/test-vnc-performance.sh
```

## 🎮 WebGL 测试套件

项目包含 5 个 WebGL 测试页面，用于验证 GPU 加速效果：

| 测试页面 | 功能描述 |
|----------|----------|
| `webgl-tests/simple-webgl-test.html` | 简单 WebGL 测试（基础三角形、动画、性能） |
| `webgl-tests/test-webgl.html` | WebGL 硬件加速测试（自动检测渲染器类型） |
| `webgl-tests/gpu-benchmark.html` | GPU 性能基准测试（基础/中等/高负载/压力测试） |
| `webgl-tests/gpu-stress.html` | GPU 压力测试（全屏复杂着色器） |
| `webgl-tests/comprehensive-gpu-test.html` | GPU 综合性能测试（完整性能指标和报告） |

### 使用 WebGL 测试页面

```bash
# 复制测试文件到容器
docker cp webgl-tests/simple-webgl-test.html browser-vnc-universal:/home/vncuser/

# 通过 VNC 连接并在浏览器中打开
# file:///home/vncuser/simple-webgl-test.html
```

## 🔍 故障排查

### 查看服务日志
```bash
# 进入容器
docker exec -it browser-vnc-universal bash

# VNC 服务日志
cat ~/.vnc/x11vnc.log

# 浏览器日志
cat ~/.vnc/browser.log

# Xvfb/Xorg 日志
cat ~/.vnc/xvfb.log

# 容器启动日志
docker logs browser-vnc-universal
```

### 常见问题

1. **VNC 无法连接**
   - 检查端口映射：`docker port browser-vnc-universal`
   - 验证密码长度：≥6位
   - 查看 x11vnc 日志

2. **浏览器黑屏**
   - 检查 GPU 检测结果
   - 查看浏览器日志
   - 尝试禁用 GPU：`-e DISABLE_GPU=1`
   - 尝试切换 X 服务器模式：`-e XSERVER_MODE=xorg`

3. **GPU 加速不工作**
   - 运行 GPU 诊断工具
   - 检查 `chrome://gpu/`
   - 验证 GPU 设备权限
   - 使用 WebGL 测试页面验证

4. **容器磁盘空间不足**
   - 运行日志轮转：`./log-rotation.sh`
   - 查看磁盘使用：`./performance-monitoring/monitor-disk.sh`

5. **VNC 性能差**
   - 运行 VNC 性能测试：`./performance-monitoring/test-vnc-performance.sh`
   - 检查网络连接质量

6. **容器频繁重启**
   - 查看容器日志：`docker logs browser-vnc-universal`
   - 检查重启限制：`cat /tmp/.restart_count`

7. **分辨率没有自动调整**
   - 检查自动分辨率调整服务日志：`tail -f ~/.vnc/auto-resize.log`
   - 验证 noVNC 客户端配置：`rfb.resizeSession = true`
   - 检查 x11vnc 日志中是否有分辨率调整请求
   - 确认 SCREEN_RESOLUTION 环境变量设置正确

## 🏗️ 项目结构

```
browser-vnc-universal/
├── Dockerfile                                    # Docker 镜像构建文件
├── entrypoint.sh                                # 容器启动脚本（核心逻辑）
├── docker-compose.yml                           # Docker Compose 多实例配置
├── openbox-rc.xml                               # Openbox 窗口管理器配置
├── xfce4-panel.xml                              # XFCE 面板配置（历史遗留）
├── google-chrome-stable_current_amd64.deb       # Google Chrome 安装包
│
├── gpu-diagnostics/                             # GPU 诊断脚本文件夹
│   ├── analyze-gpu-test.sh                      # GPU 测试结果分析脚本
│   ├── crash-diagnosis.sh                       # 浏览器崩溃问题诊断脚本
│   ├── final-diagnosis.sh                       # 最终 GPU 问题诊断脚本
│   ├── setup-xorg.sh                            # Xorg 配置文件生成脚本
│   ├── test-gpu.sh                              # GPU 硬件加速验证测试脚本
│   └── verify-gpu.sh                            # GPU 硬件加速深度验证脚本
│
├── performance-monitoring/                      # 性能监控脚本文件夹
│   ├── monitor-disk.sh                          # 容器磁盘使用监控脚本
│   └── test-vnc-performance.sh                  # VNC 性能测试脚本
│
├── webgl-tests/                                 # WebGL 测试页面文件夹
│   ├── comprehensive-gpu-test.html              # GPU 综合性能测试
│   ├── gpu-benchmark.html                       # GPU 性能基准测试
│   ├── gpu-stress.html                          # GPU 压力测试
│   ├── simple-webgl-test.html                   # 简单 WebGL 测试
│   └── test-webgl.html                          # WebGL 硬件加速测试
│
├── 结果/                                        # GPU 测试结果截图目录
│
├── IFLOW.md                                     # 项目详细文档
└── README.md                                    # 本文件
```

## 🎯 核心特性

- ✅ **真正的通用性**: 无 GPU、AMD GPU、NVIDIA GPU 均可运行
- ✅ **跨平台支持**: Linux、Windows(Docker Desktop)、macOS
- ✅ **零配置启动**: 一条命令即可运行
- ✅ **全屏显示模式**: 浏览器自动全屏启动
- ✅ **自动分辨率调整**: 分辨率自动适应客户端窗口大小，无感同步（v13 新增）
- ✅ **最小化资源占用**: 使用 Openbox 替代完整桌面环境
- ✅ **Google Chrome 优先**: 本地 deb 包安装，避免网络依赖
- ✅ **SwiftShader 混合模式**: NVIDIA GPU 下智能使用 SwiftShader
- ✅ **Xorg/Xvfb 双模式**: 支持完整硬件加速和虚拟显示两种模式
- ✅ **国内优化**: 使用阿里云镜像源
- ✅ **生产级容错**: 多层兜底机制，确保服务稳定运行
- ✅ **安全加固**: 禁用危险快捷键和右键菜单
- ✅ **智能密码处理**: 多种密码生成方式兜底
- ✅ **WebSocket 支持**: 提供 WebSocket 代理服务，支持浏览器端 VNC 客户端
- ✅ **完整诊断工具**: 6 个专业 GPU 诊断脚本
- ✅ **性能监控套件**: 4 个性能监控脚本（包括自动分辨率调整）
- ✅ **WebGL 测试套件**: 5 个 WebGL 测试页面
- ✅ **GPU 状态实时监控**: 启动时自动验证 GPU 状态
- ✅ **日志轮转机制**: 自动清理旧日志，防止磁盘空间无限增长
- ✅ **磁盘监控**: 实时监控容器磁盘使用情况
- ✅ **重启限制**: 防止无限重启循环
- ✅ **启动速度优化**: 优化启动流程，启动时间约 28 秒
- ✅ **文件传输服务**: 新增 WebSocket 文件传输服务（8761 端口），支持通过 WebSocket 上传和下载文件（v14 新增）

## 📚 详细文档

更多详细信息请查看 [IFLOW.md](./IFLOW.md)

## 📄 许可证

本项目配置文件和脚本为开源项目，使用的第三方软件遵循各自的许可证。

---

**注意**: 首次构建可能需要较长时间下载 Chrome 安装包（约 117MB）。