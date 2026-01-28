# Browser VNC Universal - 项目上下文文档

## 项目概述

这是一个基于 Docker 的通用浏览器 VNC 容器项目，旨在提供一个可通过 VNC 远程访问的 Google Chrome 浏览器环境，支持完整的 GPU 硬件加速功能。

**项目信息**：
- **Git 仓库**：https://gitlab.klcgis.com/zhuangjianglong/browser-vnc-universal.git
- **当前分支**：main
- **版本控制**：Git
- **当前版本标签**：v14
- **最新提交**：79302f484828e46d6760ba63596752de975f6404

**核心特性**：
- **通用 GPU 支持**：自动检测并适配 NVIDIA、AMD GPU 或纯软件渲染模式
- **NVIDIA 硬件加速**：支持完整的 OpenGL、WebGL 和 Vulkan 硬件加速
- **SwiftShader 混合模式**：NVIDIA GPU 下使用 SwiftShader 进行 2D 渲染，保留部分 GPU 加速
- **Xorg/Xvfb 双模式**：支持 Xorg（完整硬件加速）和 Xvfb（虚拟显示）两种模式
- **智能回退机制**：Xorg 启动失败时自动回退到 Xvfb 模式
- **VNC 远程访问**：通过 x11vnc 提供远程桌面访问能力
- **WebSocket 代理**：通过 websockify 提供浏览器端 VNC 客户端支持
- **VNC 性能优化**：支持动态性能调整（高性能/平衡/节能模式）
- **自动分辨率调整**：分辨率自动适应客户端窗口大小，无感同步（v13 新增）
- **文件传输服务**：WebSocket 文件传输服务（8761 端口），支持通过 WebSocket 上传和下载文件（v14 新增）
- **最小化窗口管理器**：使用 Openbox 替代完整桌面环境，资源占用极低
- **全屏显示模式**：浏览器以全屏模式启动，适合展示和演示场景
- **安全加固**：禁用危险快捷键和右键菜单，防止误操作退出
- **国内优化**：使用阿里云镜像源，加速构建过程
- **生产级容错**：多层兜底机制，确保服务稳定运行
- **跨平台支持**：Linux、Windows（Docker Desktop）、macOS 均可运行
- **性能监控**：提供 GPU 性能测试、VNC 性能测试、日志轮转等监控工具
- **WebGL 测试套件**：提供多个 WebGL 测试页面，验证 GPU 加速效果
- **自动日志管理**：日志轮转机制（100MB 限制）和定期清理任务

## 技术栈

- **基础镜像**：Ubuntu 22.04 (Jammy)
- **窗口管理器**：Openbox (最小化窗口管理器，替代完整桌面环境)
- **VNC 服务器**：x11vnc + tigervnc-tools (强制安装确保 vncpasswd 可用)
- **WebSocket 代理**：websockify (提供浏览器端 VNC 客户端支持)
- **虚拟显示**：Xorg (X Window System，默认) 或 Xvfb (X Virtual Framebuffer，回退模式)
- **浏览器**：Google Chrome (通过本地 deb 包安装，全屏模式)
- **GPU 支持**：Mesa (AMD/通用) + NVIDIA Runtime + SwiftShader
- **系统工具**：dbus-x11 (提供 dbus-launch 命令)

## 项目结构

```
browser-vnc-universal/
├── Dockerfile                                    # Docker 镜像构建文件
├── entrypoint.sh                                # 容器启动脚本（核心逻辑，含GPU检测）
├── docker-compose.yml                           # Docker Compose 多实例配置
├── openbox-rc.xml                               # Openbox 窗口管理器配置（禁用快捷键）
├── xfce4-panel.xml                              # XFCE 面板配置（历史遗留，Openbox 不使用）
├── README.md                                    # 快速运行命令参考
├── IFLOW.md                                     # 项目详细文档（本文件）
├── CHANGELOG.md                                 # 项目更新日志
├── google-chrome-stable_current_amd64.deb       # Google Chrome 安装包（约117MB）
│
├── gpu-diagnostics/                             # GPU 诊断脚本文件夹
│   ├── analyze-gpu-test.sh                      # GPU测试结果分析脚本
│   ├── crash-diagnosis.sh                       # 浏览器崩溃问题诊断脚本
│   ├── final-diagnosis.sh                       # 最终GPU问题诊断脚本
│   ├── setup-xorg.sh                            # Xorg配置文件生成脚本
│   ├── test-gpu.sh                              # GPU硬件加速验证测试脚本
│   └── verify-gpu.sh                            # GPU硬件加速深度验证脚本
│
├── performance-monitoring/                      # 性能监控脚本文件夹
│   ├── monitor-disk.sh                          # 容器磁盘使用监控脚本
│   └── test-vnc-performance.sh                  # VNC性能测试脚本
│
├── WebSocket 服务
├── ws_file_server.py                            # 文件传输 WebSocket 服务（v14新增）
│
├── webgl-tests/                                 # WebGL 测试页面文件夹
│   ├── comprehensive-gpu-test.html              # GPU综合性能测试
│   ├── gpu-benchmark.html                       # GPU性能基准测试
│   ├── gpu-stress.html                          # GPU压力测试
│   ├── simple-webgl-test.html                   # 简单WebGL测试
│   └── test-webgl.html                          # WebGL硬件加速测试
│
├── 结果/                                        # GPU测试结果截图目录
│   └── cb0fb7ec6a4f4bbba87fb3fce52c7e0f.png     # GPU测试结果截图
│
└── .git/                                        # Git 版本控制目录
```

## 构建和运行

### 1. 清理旧容器和镜像

```bash
# 一键清理命令（可选）
docker stop browser-vnc-universal; docker rm browser-vnc-universal; docker rmi browser-vnc-universal:v14

# 清理构建缓存
docker builder prune -f
```

### 2. 构建镜像

```bash
docker build -t browser-vnc-universal:v14 .
```

**构建特点**：
- 使用阿里云 Ubuntu 22.04 镜像源（避免官方源同步问题）
- 强制安装 tigervnc-common/tigervnc-tools 确保 vncpasswd 工具可用
- 安装 Openbox 最小化窗口管理器和 VNC 服务
- 通过本地 deb 包安装 Google Chrome 浏览器（约117MB，避免网络依赖）
- 安装 Chrome 依赖库和 GPU 驱动（AMD/通用）
- 创建 `vncuser` 用户（默认密码：vncpass123）并授予 sudo 权限
- 自动转换脚本文件 CRLF 为 LF 格式

### 3. 运行容器

#### 单实例运行

```bash
# NVIDIA GPU 单实例运行（Xorg 模式 - 完整硬件加速，默认）
docker run -d \
  --name browser-vnc-universal \
  --runtime=nvidia --gpus all \
  --privileged \
  --device /dev/dri:/dev/dri \
  -p 5901:5901 \
  -p 6091:6091 \
  -e VNC_PASSWORD=vncpass123 \
  -e WS_PORT=6091 \
  -e XSERVER_MODE=xorg \
  -e NVIDIA_DRIVER_CAPABILITIES=graphics,utility,compute,display \
  -e NVIDIA_VISIBLE_DEVICES=all \
  browser-vnc-universal:v14

# NVIDIA GPU 单实例运行（Xvfb 模式 - SwiftShader 混合模式）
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
  browser-vnc-universal:v14

# AMD GPU 单实例运行（无需 --runtime=nvidia）
docker run -d \
  --name browser-vnc-universal \
  --privileged \
  --device /dev/dri:/dev/dri \
  -p 5901:5901 \
  -p 6091:6091 \
  -p 8761:8761 \
  -e VNC_PASSWORD=vncpass123 \
  -e WS_PORT=6091 \
  browser-vnc-universal:v14
```

**运行参数说明**：
- `--runtime=nvidia --gpus all`：NVIDIA GPU 运行时（仅 NVIDIA GPU 需要）
- `--privileged`：允许容器访问 GPU 设备
- `--device /dev/dri:/dev/dri`：映射 AMD/Intel GPU 设备（DRI）
- `-p 5901:5901`：映射 VNC 端口
- `-p 6091:6091`：映射 WebSocket 端口
- `-e VNC_PASSWORD=vncpass123`：设置 VNC 连接密码（≥6位）
- `-e WS_PORT=6091`：设置 WebSocket 端口（默认 6091）
- `-e XSERVER_MODE=xorg`：X 服务器模式（xorg 或 xvfb，默认 xorg）
- `-e NVIDIA_DRIVER_CAPABILITIES=graphics,utility,compute,display`：NVIDIA 驱动功能
- `-e NVIDIA_VISIBLE_DEVICES=all`：可见的 NVIDIA 设备

#### Docker Compose 多实例运行

```bash
# 启动多个实例
docker-compose up -d

# 查看运行状态
docker-compose ps

# 查看日志
docker-compose logs -f

# 停止所有实例
docker-compose down
```

**多实例配置特点**：
- **实例分离**：每个容器独立运行，互不干扰
- **端口映射**：实例1使用5901/6091/8761端口，实例2使用5902/6092/8762端口，实例3使用5903/6093/8763端口，实例4使用5904/6094/8764端口
- **GPU共享**：所有实例共享GPU资源（需要合理分配GPU内存）
- **统一管理**：通过docker-compose统一管理生命周期
- **镜像版本**：所有实例统一使用 `browser-vnc-universal:v14` 标签
- **日志限制**：每个容器日志最大10MB，保留3个文件
- **默认URL**：所有实例默认访问 `http://192.168.2.106:8090`（可在 docker-compose.yml 中修改）

### 4. 可选环境变量

```bash
-e DISPLAY=:1                          # X 显示编号（默认 :1）
-e VNC_PORT=5901                       # VNC 端口（默认 5901）
-e WS_PORT=6091                        # WebSocket 端口（默认 6091）
-e VNC_PASSWORD=your_password          # VNC 密码（默认 vncpass123）
-e BROWSER_URL=https://example.com     # 浏览器启动 URL（默认百度）
-e SCREEN_RESOLUTION=2560x1440         # 屏幕分辨率（默认 1920x1080，格式：宽x高）
-e ALLOW_EXIT_FULLSCREEN=true          # 是否允许退出全屏（默认 false，锁定全屏）
-e XSERVER_MODE=xorg                   # X 服务器模式（xorg 或 xvfb，默认 xorg）
-e NVIDIA_DRIVER_CAPABILITIES=graphics,utility,compute,display  # NVIDIA驱动功能
-e NVIDIA_VISIBLE_DEVICES=all          # 可见的NVIDIA设备
-e DISABLE_GPU=1                       # 强制禁用GPU，使用软件渲染
```

**支持的分辨率示例**：
- `1920x1080`（默认，1080p）
- `2560x1440`（2K QHD）
- `3840x2160`（4K UHD）
- `1280x720`（720p）
- `1600x900`（HD+）

**全屏模式说明**：
- `ALLOW_EXIT_FULLSCREEN=false`（默认）：Kiosk 模式，锁定全屏，无法通过 F11 或其他方式退出
- `ALLOW_EXIT_FULLSCREEN=true`：普通全屏模式，可以通过 F11 键退出全屏

### 5. 连接 VNC

使用任意 VNC 客户端连接：
- **VNC 地址**：`你的主机IP:5901`
- **WebSocket 地址**：`ws://你的主机IP:6091`
- **密码**：环境变量 `VNC_PASSWORD` 设置的值

## 核心启动流程（entrypoint.sh）

### 阶段 1：GPU 检测和配置
自动检测 GPU 类型并配置相应参数：

1. **NVIDIA GPU**（优先级 1）
   - 检测条件：`nvidia-smi` 可用 且返回成功 或 `/dev/nvidia0` 存在
   - **Xorg 模式**（完整硬件加速，默认）：
     ```bash
     --enable-gpu --enable-gpu-compositing --enable-gpu-rasterization --enable-oop-rasterization
     --enable-webgl --enable-webgl2 --enable-webgl2-compute-context --enable-accelerated-2d-canvas
     --use-angle=gl --disable-gpu-driver-bug-workarounds --disable-software-rasterizer
     --force-gpu-rasterization --enable-accelerated-video-decode --enable-accelerated-video-encode
     --enable-vulkan --enable-features=Vulkan --disable-dev-shm-usage --ignore-gpu-blacklist
     --enable-zero-copy --enable-native-gpu-memory-buffers --disable-gpu-vsync
     --gpu-rasterization-msaa-sample-count=4 --enable-hardware-overlays
     ```
   - **Xvfb 模式**（SwiftShader 混合模式）：
     ```bash
     --enable-gpu --enable-gpu-compositing --enable-gpu-rasterization --enable-oop-rasterization
     --enable-webgl --enable-webgl2 --enable-webgl2-compute-context --enable-accelerated-2d-canvas
     --use-gl=swiftshader --use-angle=swiftshader --use-cmd-decoder=passthrough
     --disable-gpu-driver-bug-workarounds --disable-software-rasterizer
     --enable-features=SwiftShader --force-gpu-rasterization --disable-accelerated-video-decode
     --disable-accelerated-video-encode --disable-vulkan --disable-dev-shm-usage
     ```
   - Xvfb 扩展：`+extension GLX +extension RANDR +extension RENDER +extension DOUBLE-BUFFER`
   - 环境变量：
     ```bash
     NVIDIA_DRIVER_CAPABILITIES=graphics,utility,compute,display
     NVIDIA_VISIBLE_DEVICES=all
     LD_LIBRARY_PATH=/usr/lib/x86_64-linux-gnu:/usr/lib/nvidia-580:$LD_LIBRARY_PATH
     __NV_PRIME_RENDER_OFFLOAD=1
     __GLX_VENDOR_LIBRARY_NAME=nvidia
     LIBGL_ALWAYS_SOFTWARE=0
     __GL_THREADED_OPTIMIZATIONS=1
     __GL_SHADER_DISK_CACHE=1
     __GL_SHADER_DISK_CACHE_PATH=/tmp
     __GL_MAX_FRAMES_PENDING=2
     __GL_SYNC_TO_VBLANK=0
     __GL_YIELD=USLEEP
     GBM_BACKEND=nvidia-drm
     __EGL_VENDOR_LIBRARY_FILENAMES=/usr/share/glvnd/egl_vendor.d/10_nvidia.json
     ```

2. **AMD GPU**（优先级 2）
   - 检测条件：`/dev/dri/card0` 或 `/dev/dri/renderD128` 存在
   - Chromium 参数：
     ```bash
     --enable-gpu --enable-gpu-compositing --enable-gpu-rasterization --enable-oop-rasterization
     --enable-webgl --enable-webgl2 --enable-accelerated-2d-canvas
     --use-gl=egl --use-angle=gl --enable-vulkan --ignore-gpu-blocklist
     --disable-gpu-driver-bug-workarounds --force-gpu-rasterization
     ```
   - Xvfb 扩展：`+extension GLX +extension RANDR +extension RENDER +extension DOUBLE-BUFFER`
   - 环境变量：`DRM_DEVICE=/dev/dri/card0`, `LIBVA_DRIVER_NAME=i965`

3. **软件渲染**（兜底模式）
   - 无 GPU 时自动启用
   - Chromium 参数：`--disable-gpu --disable-gpu-compositing --disable-vulkan --disable-egl --disable-software-rasterizer`
   - Xvfb 扩展：无（软件渲染无需 GPU 扩展）

### 阶段 2：服务启动顺序

1. **重启限制机制**
   - 检测频繁重启（5分钟内超过5次）
   - 超过限制时延迟60秒启动
   - 防止无限重启循环

2. **清理残留资源**
   - 删除 X11 锁文件：`/tmp/.X1-lock`, `/tmp/.X${DISPLAY#:}-lock`, `/tmp/.X11-unix/X${DISPLAY#:}`
   - 终止残留进程：Xvfb、x11vnc、xfce4-session、chromium
   - 等待 1 秒确保进程清理完成（优化：2秒→1秒）

3. **启动 DBus 服务**
   - 启动系统 DBus：`sudo service dbus start`
   - 启动会话 DBus：`dbus-daemon --session --fork`
   - 设置 `DBUS_SESSION_BUS_ADDRESS` 环境变量

4. **启动 X 服务器**（Xorg 优先，失败回退到 Xvfb）
   - **Xorg 模式**（默认）：
     - 根据不同 GPU 类型生成对应的 Xorg 配置文件
     - NVIDIA GPU：使用 nvidia 驱动，配置 BusID 和显示设备
     - AMD GPU：使用 amdgpu 驱动
     - 软件渲染：使用 fbdev 驱动
     - 使用 `sudo Xorg $DISPLAY -config /tmp/xorg.conf -noreset -ac -sharevts -novtswitch` 启动
     - 日志路径：`~/.vnc/xorg.log`
     - 等待 5 秒初始化（优化：8秒→5秒）
     - **验证机制**：使用 `xset q -display $DISPLAY` 验证启动状态
     - **智能回退**：Xorg 启动失败时自动切换到 Xvfb 模式
   - **Xvfb 模式**（回退模式）：
     - 虚拟显示：1920x1080x24
     - 参数：`-ac -nolisten tcp -noreset` + GPU 特定扩展
     - 日志路径：`~/.vnc/xvfb.log`
     - 等待 3 秒初始化（优化：5秒→3秒）

5. **验证 GPU 和 GL 支持**
   - 检查 OpenGL 直接渲染支持
   - 验证 GPU 设备可用性
   - 设置 GPU 环境变量

6. **配置 X 授权**
   - 生成 `.Xauthority` 文件
   - 添加 X 服务器 cookie：`xauth generate $DISPLAY . trusted` 或 `xauth add $DISPLAY . $(mcookie)`
   - 设置权限：`chmod 600 $XAUTHORITY`

7. **启动 Openbox 窗口管理器**
   - 使用 `dbus-launch openbox` 启动
   - 日志路径：`~/.vnc/xfce.log`（复用日志文件名）
   - 等待 2 秒初始化

8. **配置 VNC 密码**
   - **密码长度校验**：强制 ≥6 位，不足自动重置为 `vncpass123`
   - **密码生成策略**：
     - 优先使用 `vncpasswd` 生成密码文件
     - 兜底使用 `tightvncpasswd`
     - 最终兜底：直接使用 `-passwd` 参数（兼容模式）
   - 标记使用模式：密码文件模式 vs 直接密码模式

9. **启动 x11vnc**（性能优化版本）
   - **密码文件模式**：使用 `-rfbauth "$HOME/.vnc/passwd"` 参数
   - **直接密码模式**：使用 `-passwd "$VNC_PASSWORD"` 参数
   - **VNC 性能优化参数**：
     - `-wait 16`：轮询间隔 16ms，理论帧率 62.5 FPS
     - `-defer 10`：延迟更新 10ms，提升响应性
     - `-threads`：启用多线程模式
     - `-wait_ui 2.0`：智能更新
     - `-setdefer 1`：优化更新策略
     - `-noxdamage`：禁用 XDamage 扩展
     - `-noshm`：禁用共享内存
   - 监听端口：5901（可配置）
   - 日志路径：`~/.vnc/x11vnc.log`

10. **启动 WebSocket 代理服务**
    - 检查 websockify 命令是否可用
    - 启动 websockify 服务，监听 `0.0.0.0:$WS_PORT`（默认 6091）
    - 代理目标：`localhost:$VNC_PORT`（默认 5901）
    - 日志路径：`~/.vnc/websockify.log`
    - 支持浏览器端 VNC 客户端（如 noVNC）

11. **VNC 性能监控**
    - VNC 服务已启动，无需等待
    - 检查 VNC 进程状态
    - 显示性能配置信息（理论帧率、更新延迟、压缩级别、多线程模式）
    - 监控连接状态
    - 记录性能参数到日志文件

12. **启动浏览器（全屏模式）**
    - **优先级 1**：使用 Google Chrome（`google-chrome`）
    - **浏览器参数**：
      - `--start-fullscreen`：全屏模式
      - `--no-sandbox`：禁用沙盒（Google Chrome 特有）
      - `--ignore-gpu-blacklist`：忽略 GPU 黑名单
      - `--use-gl=angle`：使用 ANGLE 后端
      - `--use-angle=gl`：使用 OpenGL 后端
      - `--use-cmd-decoder=passthrough`：使用直通命令解码器
      - `--disable-gpu-vsync`：禁用 GPU 垂直同步
      - `--enable-gpu-rasterization`：启用 GPU 光栅化
      - `--enable-accelerated-2d-canvas`：启用加速 2D Canvas
      - `--enable-accelerated-video`：启用加速视频
      - `--enable-oop-rasterization`：启用进程外光栅化
      - `--enable-gpu-compositing`：启用 GPU 合成
      - `--enable-zero-copy`：启用零拷贝
      - `--enable-native-gpu-memory-buffers`：启用原生 GPU 内存缓冲区
      - `--disable-gpu-process-crash-limit`：禁用 GPU 进程崩溃限制
      - `--disable-gpu-driver-bug-workarounds`：禁用 GPU 驱动程序变通方法
      - `--enable-accelerated-jpeg-decoding`：启用加速 JPEG 解码
      - `--enable-accelerated-mjpeg-decode`：启用加速 MJPEG 解码
      - `--enable-accelerated-video-decode`：启用加速视频解码
      - `--max-untiled-layer-size=33554432`：最大非平铺层大小
      - `--disk-cache-size=536870912`：磁盘缓存大小 512MB
      - `--media-cache-size=104857600`：媒体缓存大小 100MB
      - `--log-level=FATAL`：只记录致命错误
      - `--disable-logging`：禁用日志
      - `--enable-logging=stderr`：启用标准错误日志
      - `--v=0`：详细程度 0
      - `--no-first-run`：跳过首次运行
      - `--no-default-browser-check`：不检查默认浏览器
    - **GPU 参数**：根据检测结果自动应用（NVIDIA/AMD/软件渲染）
    - 日志路径：`~/.vnc/browser.log`
    - 默认打开 URL：`BROWSER_URL` 环境变量（默认 https://www.baidu.com）
    - **兜底方案**：如果所有浏览器都不可用，记录错误信息到日志文件
    - 等待 2 秒确保浏览器启动（优化：3秒→2秒）

13. **GPU 使用情况验证**
    - 检查浏览器进程是否在使用 GPU
    - NVIDIA GPU 内存使用情况监控
    - 显示 GPU 监控信息

14. **动态 VNC 性能调整**
    - 创建性能调整函数 `adjust_vnc_performance`
    - 支持 3 种性能模式：
      - **高性能模式**（vnc-high）：100 FPS 理论帧率
      - **平衡模式**（vnc-balanced）：62.5 FPS 理论帧率（默认）
      - **节能模式**（vnc-eco）：30 FPS 理论帧率
    - 添加快捷命令到 `.bashrc`

15. **日志轮转机制**
    - 检查日志文件大小（100MB 限制）
    - 超过限制时自动轮转（添加时间戳）
    - 保留最近 5 个日志文件
    - 清理带时间戳的旧日志文件（超过 1 天）

16. **定期清理任务**
    - 启动后台清理任务
    - 每小时运行一次 `log-rotation.sh`
    - 防止磁盘空间无限增长

17. **保持容器运行**
    - 使用 `wait $XVFB_PID` 保持容器前台运行
    - 显示启动成功信息和连接详情

## VNC 性能优化

### 性能参数

| 参数 | 默认值 | 说明 |
|------|--------|------|
| 轮询间隔 | 16ms | 理论帧率 62.5 FPS |
| 更新延迟 | 10ms | 提升响应性 |
| 多线程模式 | 启用 | 提升并发性能 |
| 智能更新 | 启用 | 优化更新策略 |
| 共享内存 | 禁用 | 避免兼容性问题 |
| XDamage 扩展 | 禁用 | 避免兼容性问题 |

### 动态性能调整

容器运行时可以动态调整 VNC 性能模式：

```bash
# 进入容器
docker exec -it browser-vnc-universal bash

# 切换到高性能模式（100 FPS 理论）
vnc-high

# 切换到平衡模式（62.5 FPS 理论，默认）
vnc-balanced

# 切换到节能模式（30 FPS 理论）
vnc-eco
```

### 性能监控

VNC 服务启动后会自动监控：
- VNC 进程状态
- 性能配置信息
- 当前连接数
- 性能参数记录到日志文件

## 自动分辨率调整（v13 新增）

### 功能概述

自动分辨率调整功能允许 VNC 服务器的分辨率自动适应客户端窗口大小，实现无感同步。该功能通过 `auto-resize.sh` 脚本实现，每 5 秒检测一次分辨率变化。

### 工作原理

1. **虚拟屏幕大小设置**：容器启动时，X 服务器的虚拟屏幕大小设置为 SCREEN_RESOLUTION 的 4 倍，保持长宽比一致
2. **初始分辨率设置**：从 `SCREEN_RESOLUTION` 环境变量读取初始分辨率，在 Xorg 启动后立即设置
3. **持续监控**：`auto-resize.sh` 脚本每 5 秒检查一次：
   - 检测新 VNC 连接
   - 检测客户端的分辨率调整请求
   - 自动调整服务器端分辨率
4. **noVNC 拉伸填充**：noVNC 客户端的 `scalingMode = 'stretch'` 会拉伸填充显示内容，完全填充浏览器窗口
5. **浏览器全屏锁定**：浏览器保持 kiosk 模式全屏锁定，用户无法退出

### 虚拟屏幕大小计算

虚拟屏幕大小根据 SCREEN_RESOLUTION 动态计算，保持相同的长宽比：

```bash
# 解析屏幕分辨率
SCREEN_WIDTH=$(echo $SCREEN_RESOLUTION | cut -d'x' -f1)
SCREEN_HEIGHT=$(echo $SCREEN_RESOLUTION | cut -d'x' -f2)

# 计算虚拟屏幕大小（SCREEN_RESOLUTION 的倍数，保持长宽比）
VIRTUAL_WIDTH=$((SCREEN_WIDTH * 4))
VIRTUAL_HEIGHT=$((SCREEN_HEIGHT * 4))
```

**示例**：
- **SCREEN_RESOLUTION**：2560x1440（长宽比 16:9）
- **虚拟屏幕大小**：10240x5760（长宽比 16:9，4倍放大）
- **初始分辨率**：2560x1440（长宽比 16:9）

### noVNC 客户端配置

如果您使用 noVNC 客户端，请确保配置以下参数：

```javascript
// 设置显示选项
rfb.scaleViewport = true;
rfb.resizeSession = true;  // 启用会话调整
rfb.scalingMode = 'stretch';  // 拉伸填充，完全适应浏览器窗口
```

### x11vnc 参数配置

x11vnc 启动参数已优化，支持动态分辨率调整：

```bash
x11vnc -display $DISPLAY -auth $XAUTHORITY \
  -rfbport $VNC_PORT \
  -rfbauth "$HOME/.vnc/passwd" \
  -forever -shared \
  -xrandr \           # 启用 X RandR 扩展
  -modtweak \         # 优化键盘映射
  -nowf \             # 禁用窗口闪烁
  -nowcr \            # 禁用光标重绘
  -wait $VNC_WAIT_MS \
  -defer $VNC_DEFER_MS \
  -wait_ui 2.0 \
  -setdefer 1 \
  -noshm \
  > "$HOME/.vnc/x11vnc.log" 2>&1 &
```

### 查看自动分辨率调整日志

```bash
# 进入容器
docker exec -it browser-vnc-universal bash

# 查看自动分辨率调整日志
tail -f ~/.vnc/auto-resize.log
```

**日志示例**：
```
[2026-01-26 10:54:06] 自动分辨率调整服务启动
[2026-01-26 10:54:06] 显示: :1
[2026-01-26 10:54:06] 检查间隔: 5秒
[2026-01-26 10:54:06] 最小分辨率: 800x600
[2026-01-26 10:54:06] 初始分辨率: 2560x1440
[2026-01-26 10:54:11] 检测到新 VNC 连接 (当前连接数: 1)
[2026-01-26 10:54:11] 检测到新 VNC 连接，使用初始分辨率: 2560x1440
[2026-01-26 10:54:11] 调整分辨率: 8192x8192, -> 2560x1440
[2026-01-26 10:54:11] 分辨率调整成功: 2560x1440
```

### 常见问题

1. **分辨率没有自动调整**
   - 检查自动分辨率调整服务日志：`tail -f ~/.vnc/auto-resize.log`
   - 验证 noVNC 客户端配置：`rfb.resizeSession = true`
   - 检查 x11vnc 日志中是否有分辨率调整请求
   - 确认 SCREEN_RESOLUTION 环境变量设置正确

2. **初始分辨率不正确**
   - 检查 SCREEN_RESOLUTION 环境变量设置
   - 查看 entrypoint.sh 中的初始分辨率设置日志
   - 验证 xrandr 命令是否成功执行

3. **长宽比不一致**
   - 检查虚拟屏幕大小计算是否正确
   - 验证 SCREEN_RESOLUTION 的格式是否正确（宽x高）
   - 查看 xrandr 输出中的虚拟屏幕大小

## 日志管理

### 日志轮转机制

- **日志大小限制**：
  - `entrypoint.sh` 中：100MB（浏览器日志）
  - `log-rotation.sh` 中：10MB（VNC 日志轮转）
- **保留文件数**：最近 3-5 个
- **轮转策略**：添加时间戳后缀（YYYYMMDD_HHMMSS）
- **自动清理**：
  - 带时间戳的浏览器日志：超过 1 天自动删除
  - 其他日志：超过 7 天自动删除

### 日志文件位置

```bash
~/.vnc/xorg.log              # Xorg 服务器日志
~/.vnc/xvfb.log              # Xvfb 虚拟显示日志
~/.vnc/xfce.log              # Openbox 窗口管理器日志
~/.vnc/x11vnc.log            # VNC 服务日志
~/.vnc/websockify.log        # WebSocket 代理服务日志
~/.vnc/browser.log           # Chrome 浏览器日志
~/.vnc/vnc_performance.log   # VNC 性能监控日志
```

### 定期清理任务

- **清理频率**：每小时一次
- **清理内容**：
  - 轮转日志文件
  - 清理 Chrome 缓存
  - 清理临时文件
  - 清理崩溃报告
  - 清理 WebSocket 代理日志

## GPU 诊断工具

### 1. crash-diagnosis.sh
浏览器崩溃问题诊断脚本，用于分析：
- Vulkan 扩展支持问题
- EGL 初始化失败原因
- ANGLE Display 初始化错误
- GPU 进程崩溃情况

### 2. final-diagnosis.sh
最终 GPU 问题诊断脚本，提供：
- GPU 进程参数验证
- Vulkan ICD 文件缺失检测
- 解决方案选项和建议
- 关键发现和限制说明

### 3. test-gpu.sh
GPU 硬件加速验证测试脚本，包含：
- 容器 GPU 检测状态
- GPU 进程状态验证
- 浏览器 GPU 参数检查
- 宿主机 GPU 内存使用监控
- OpenGL 支持验证
- 测试建议和操作指南

### 4. verify-gpu.sh
GPU 硬件加速深度验证脚本，提供：
- NVIDIA 设备权限检查
- GPU 进程参数详细验证
- Chrome GPU 状态确认
- OpenGL 渲染器信息
- WebGL 强制测试
- Chrome 版本信息
- 软件渲染解决方案说明

### 5. analyze-gpu-test.sh
GPU 测试结果分析脚本，提供：
- 当前 GPU 状态实时监控
- 容器内 GPU 进程分析
- WebGL 支持检查
- 性能评估和建议
- 容器 vs 宿主机对比

### 6. setup-xorg.sh
Xorg 配置文件生成脚本，创建：
- NVIDIA GPU 配置文件
- 设备标识符和驱动配置
- 屏幕分辨率设置
- 服务器布局配置

## 性能监控工具

### 1. log-rotation.sh
日志轮转和清理脚本，防止容器磁盘空间无限增长：
- 轮转浏览器日志（超过 10MB 自动轮转）
- 轮转 VNC 日志（超过 10MB 自动清空）
- 清理带时间戳的旧日志文件（浏览器日志 1 天，其他日志 7 天）
- 清理 Chrome 缓存（超过 512MB 自动清理）
- 清理临时文件和崩溃报告
- 显示当前磁盘使用情况

### 2. monitor-disk.sh
容器磁盘使用监控脚本：
- 监控所有 browser-vnc 容器的磁盘使用
- 警告阈值：1GB
- 严重阈值：2GB（自动触发紧急清理）
- 显示 Docker 系统整体使用情况

### 3. test-vnc-performance.sh
VNC 性能测试脚本，提供：
- VNC 服务状态检查
- 网络连接状态监控
- 性能参数验证（理论帧率、更新延迟）
- 资源使用情况（CPU、内存、物理内存）
- 帧缓冲性能分析
- 优化建议

## WebGL 测试套件

### 1. simple-webgl-test.html
简单 WebGL 测试页面，包含：
- **基础测试**：彩色三角形渲染
- **动画测试**：旋转的立方体（3D 变换）
- **性能测试**：1000 个动态三角形
- 实时 FPS 显示
- GPU 信息检测
- 着色器编译错误处理

### 2. test-webgl.html
WebGL 硬件加速测试页面，提供：
- WebGL 初始化检测
- 渲染器类型识别（硬件/软件）
- 实时动画测试（渐变色彩三角形）
- 详细的 GPU 信息显示
- 自动化测试报告

### 3. gpu-benchmark.html
GPU 性能基准测试页面，包含：
- **基础模式**：简单的波浪动画
- **中等负载**：复杂的波浪和旋转
- **高负载测试**：3D 投影模拟
- **压力测试**：大量数学运算
- 实时性能指标（FPS、Draw Calls、Triangles、GPU Time）
- 多种着色器模式切换
- 进度条显示

### 4. gpu-stress.html
GPU 压力测试页面，提供：
- 全屏复杂着色器渲染
- 多层噪声和颜色混合
- HDR 效果和亮度脉动
- 100 个重叠四边形渲染
- 实时 FPS 和 Draw Calls 监控
- 强制高刷新率

### 5. comprehensive-gpu-test.html
GPU 综合性能测试页面，提供：
- 完整性能监控器（FPS、Draw Calls、Triangles、Vertices、Pixels、Frame Time）
- 4 种测试模式（基础、中等、高负载、压力）
- WebGL 上下文丢失和恢复处理
- 错误边界和错误处理器
- 软件渲染器自动检测和优化
- Canvas 2D 兜底渲染方案
- 测试报告生成和导出

### 使用 WebGL 测试工具

```bash
# 进入容器
docker exec -it browser-vnc-universal bash

# 复制测试文件到浏览器可访问位置
cp /path/to/test-webgl.html /home/vncuser/

# 在浏览器中打开测试页面
# http://localhost:5901 (通过 VNC 客户端访问)
# 然后在浏览器中打开 file:///home/vncuser/test-webgl.html
```

## 安全配置详解

### 快捷键禁用（openbox-rc.xml）
通过 Openbox 配置文件禁用所有可能导致浏览器退出或干扰的快捷键：
- **Alt+F4**：禁用关闭窗口（`<action name="None"/>`）
- **Ctrl+Alt+Del**：禁用任务管理器
- **Alt+Tab**：禁用窗口切换
- **Ctrl+Esc**：禁用开始菜单
- **F1**：禁用帮助
- **F12**：禁用开发者工具（浏览器内仍可能通过菜单访问）
- **鼠标右键**：完全禁用桌面和窗口右键菜单（`<mousebind button="Right" action="Press">`）

**实现方式**：所有快捷键和鼠标操作均设置为 `<action name="None"/>`，确保不触发任何窗口管理器操作

**注意**：xfce4-panel.xml 文件为历史遗留文件，Openbox 窗口管理器不使用此配置

### VNC 安全
- **密码强制**：密码长度不足 6 位时自动重置
- **权限控制**：VNC 目录权限设置为 700
- **密码文件保护**：密码文件权限设置为 600

## 开发约定

### 1. 容错设计原则
- **多层兜底**：GPU 检测失败自动降级到软件渲染
- **智能回退**：Xorg 启动失败时自动回退到 Xvfb
- **重试机制**：Xvfb 启动失败时自动重试一次
- **日志完整**：所有服务输出重定向到 `~/.vnc/*.log`
- **进程清理**：启动前强制清理残留进程和锁文件
- **继续策略**：关键服务失败时仍尝试启动其他服务
- **重启限制**：防止无限重启循环（5分钟内超过5次延迟启动）

### 2. 兼容性处理
- **浏览器备选方案**：优先使用 Google Chrome（`google-chrome`）
- **密码工具兼容**：支持 `vncpasswd`、`tightvncpasswd` 或直接传递密码
- **源文件容错**：启动脚本强制转换 CRLF 为 LF（`sed -i 's/\r$//'`）
- **GPU 设备检测**：支持多种 GPU 设备路径和检测方法
- **权限处理**：修复 /tmp/.X11-unix 权限问题，避免 Xvfb 警告

### 3. 目录和权限管理
- **强制创建目录**：`~/.vnc` 和 `~/.cache/chromium`
- **权限设置**：VNC 目录 700，缓存目录 700
- **用户权限**：确保所有文件归 vncuser 所有

### 4. 性能优化
- **日志轮转**：自动清理旧日志，防止磁盘空间无限增长
- **缓存管理**：自动清理 Chrome 缓存，控制磁盘使用
- **GPU 监控**：实时监控 GPU 使用情况和性能指标
- **VNC 优化**：支持多种 VNC 性能优化参数
- **动态调整**：支持运行时动态调整 VNC 性能模式

## 故障排查

### 查看服务日志

```bash
# 进入容器
docker exec -it browser-vnc-universal bash

# 查看各服务日志
cat ~/.vnc/xorg.log       # Xorg 服务器日志
cat ~/.vnc/xvfb.log       # Xvfb 虚拟显示日志
cat ~/.vnc/xfce.log       # XFCE 桌面日志
cat ~/.vnc/x11vnc.log     # VNC 服务日志
cat ~/.vnc/websockify.log # WebSocket 代理服务日志
cat ~/.vnc/browser.log    # Chrome 浏览器日志（如果存在）
cat ~/.vnc/vnc_performance.log  # VNC 性能监控日志
```

### GPU 诊断工具使用

```bash
# 运行诊断脚本
./gpu-diagnostics/crash-diagnosis.sh     # 浏览器崩溃问题诊断
./gpu-diagnostics/final-diagnosis.sh     # 最终 GPU 问题诊断
./gpu-diagnostics/test-gpu.sh            # GPU 硬件加速验证测试
./gpu-diagnostics/verify-gpu.sh          # GPU 硬件加速深度验证
./gpu-diagnostics/analyze-gpu-test.sh    # GPU 测试结果分析
```

### 性能监控工具使用

```bash
# 运行性能监控脚本
./log-rotation.sh                           # 日志轮转和清理
./performance-monitoring/monitor-disk.sh  # 容器磁盘使用监控
./performance-monitoring/test-vnc-performance.sh  # VNC 性能测试
```

### 常见问题

1. **VNC 无法连接**
   - 检查端口映射：`docker port browser-vnc-universal`
   - 验证密码长度：≥6 位
   - 查看 x11vnc 日志：`~/.vnc/x11vnc.log`
   - 检查容器启动日志中的 GPU 检测结果

2. **浏览器黑屏**
   - 检查 GPU 检测结果：容器启动日志中的 `[GPU检测]` 部分
   - 查看浏览器日志：`~/.vnc/browser.log`
   - 尝试禁用 GPU：添加环境变量 `-e DISABLE_GPU=1`
   - 检查 Xorg/Xvfb 日志：`~/.vnc/xorg.log` 或 `~/.vnc/xvfb.log`

3. **桌面无响应**
   - 检查 Xorg/Xvfb 状态：`ps aux | grep -E "Xorg|Xvfb"`
   - 验证 Openbox 进程：`ps aux | grep openbox`
   - 检查浏览器进程：`ps aux | grep chromium`
   - 重启容器：`docker restart browser-vnc-universal`
   - 查看 Xorg 回退日志

4. **GPU 硬件加速不工作**
   - 运行 `./gpu-diagnostics/test-gpu.sh` 进行基础验证
   - 运行 `./gpu-diagnostics/verify-gpu.sh` 进行深度验证
   - 检查 `Graphics Feature Status.txt` 文件
   - 访问 `chrome://gpu/` 查看详细状态
   - 运行 `./gpu-diagnostics/crash-diagnosis.sh` 分析崩溃原因
   - 尝试使用 WebGL 测试页面验证
   - 尝试切换 X 服务器模式（xorg/xvfb）
5. **密码问题**
   - 检查密码长度：必须 ≥6 位
   - 查看密码生成日志：容器启动时的 `[VNC]` 部分
   - 验证密码文件：`ls -la ~/.vnc/passwd`

6. **容器磁盘空间不足**
   - 运行 `./log-rotation.sh` 清理日志和缓存
   - 运行 `./performance-monitoring/monitor-disk.sh` 检查磁盘使用情况
   - 手动清理：`rm -rf ~/.vnc/*.log.*`
   - 清理 Chrome 缓存：`rm -rf ~/.cache/chromium/Default/Cache/*`

7. **VNC 性能差**
   - 运行 `./performance-monitoring/test-vnc-performance.sh` 进行性能测试
   - 检查网络延迟和带宽
   - 检查 CPU 和内存使用情况
   - 尝试动态调整性能模式：`vnc-high`、`vnc-balanced`、`vnc-eco`

8. **WebGL 不工作**
   - 使用 WebGL 测试页面验证：`webgl-tests/simple-webgl-test.html`
   - 检查浏览器 GPU 参数：`chrome://gpu/`
   - 运行 GPU 诊断脚本
   - 尝试切换 X 服务器模式（xorg/xvfb）

9. **Windows 平台特定问题**
   - **端口被占用**：检查 Windows 防火墙或其他程序是否占用 5901 端口
   - **GPU 设备不可用**：WSL2 环境下可能需要安装 WSL2 GPU 驱动
   - **容器无法启动**：确保 Docker Desktop 的 WSL2 后端已启用
   - **脚本执行错误**：检查 `entrypoint.sh` 是否为 LF 换行符（已自动转换）

10. **容器频繁重启**
    - 检查重启限制日志：`/tmp/.restart_count`
    - 查看容器日志：`docker logs browser-vnc-universal`
    - 检查 GPU 检测结果
    - 验证 X 服务器启动状态
    - 检查 VNC 服务状态

## 扩展和定制

### 修改浏览器启动 URL

```bash
docker run -e BROWSER_URL=https://your-url.com ...
```

### 浏览器全屏模式配置

浏览器默认以全屏模式启动（使用 `--start-fullscreen`），如需自定义浏览器参数，可修改 `entrypoint.sh` 中的浏览器启动命令：

```bash
# 示例 1：使用 Kiosk 模式（替代全屏模式）
google-chrome \
  --kiosk \
  --no-first-run \
  --no-sandbox \
  $GPU_PARAMS \
  "$BROWSER_URL"

# 示例 2：启用开发者工具（调试模式）
google-chrome \
  --start-fullscreen \
  --auto-open-devtools-for-tabs \
  --no-sandbox \
  $GPU_PARAMS \
  "$BROWSER_URL"

# 示例 3：允许扩展和插件
google-chrome \
  --start-fullscreen \
  # --disable-extensions \  # 注释掉以启用扩展
  # --disable-plugins-discovery \  # 注释掉以启用插件
  --no-sandbox \
  $GPU_PARAMS \
  "$BROWSER_URL"
```

### 切换 X 服务器模式

```bash
# Xorg 模式（完整硬件加速，默认）
docker run -e XSERVER_MODE=xorg ...

# Xvfb 模式（SwiftShader 混合模式）
docker run -e XSERVER_MODE=xvfb ...
```

### 添加 NVIDIA GPU 支持

```bash
docker run --gpus all \
  -e NVIDIA_DRIVER_CAPABILITIES=graphics,utility,compute,display \
  -e NVIDIA_VISIBLE_DEVICES=all \
  ...
```

### 修改分辨率

**方法 1：通过环境变量设置（推荐）**

```bash
docker run -d \
  --name browser-vnc-universal \
  --runtime=nvidia --gpus all \
  --privileged \
  --device /dev/dri:/dev/dri \
  -p 5901:5901 \
  -p 6091:6091 \
  -e VNC_PASSWORD=vncpass123 \
  -e SCREEN_RESOLUTION=2560x1440 \
  browser-vnc-universal:v14
```

**方法 2：修改 entrypoint.sh 中的默认值**

编辑 `entrypoint.sh` 中的环境变量默认值：
```bash
export SCREEN_RESOLUTION=${SCREEN_RESOLUTION:-2560x1440}  # 修改默认分辨率
```

**支持的分辨率格式**：
- 格式：`宽x高`（如 `1920x1080`）
- 颜色深度固定为 24 位
- 常用分辨率：
  - `1920x1080`（1080p，默认）
  - `2560x1440`（2K QHD）
  - `3840x2160`（4K UHD）
  - `1280x720`（720p）
  - `1600x900`（HD+）
  - `3440x1440`（超宽屏）

**注意事项**：
- 分辨率修改会影响 Xorg 和 Xvfb 两种模式
- 较高的分辨率需要更多的 GPU 内存和 CPU 资源
- 4K 分辨率（3840x2160）建议至少 8GB GPU 内存
- VNC 性能会随着分辨率增加而下降

### 持久化浏览器数据

```bash
docker run -v /path/to/data:/home/vncuser/.cache/chromium ...
```

### 自定义 VNC 端口

```bash
docker run -p 5902:5902 -e VNC_PORT=5902 ...
```

### 使用 Xorg 替代 Xvfb（高级配置）

```bash
# 运行 Xorg 配置生成脚本
./setup-xorg.sh

# 修改 entrypoint.sh 中的 Xorg 配置
# 根据不同 GPU 类型生成对应的配置文件
```

### 添加自定义 WebGL 测试页面

```bash
# 复制测试文件到容器
docker cp webgl-tests/your-test.html browser-vnc-universal:/home/vncuser/

# 在浏览器中打开
# file:///home/vncuser/your-test.html
```

### 自定义 VNC 性能参数

编辑 `entrypoint.sh` 中的 VNC 启动参数：
```bash
VNC_WAIT_MS=10        # 轮询间隔10ms，理论帧率100 FPS
VNC_DEFER_MS=5        # 延迟更新5ms，提升响应性
```

### 控制全屏模式

**方法 1：通过环境变量设置（推荐）**

```bash
# 锁定全屏模式（默认，无法退出）
docker run -d \
  --name browser-vnc-universal \
  --runtime=nvidia --gpus all \
  --privileged \
  --device /dev/dri:/dev/dri \
  -p 5901:5901 \
  -p 6091:6091 \
  -e VNC_PASSWORD=vncpass123 \
  -e ALLOW_EXIT_FULLSCREEN=false \
  browser-vnc-universal:v14

# 允许退出全屏模式（可通过 F11 退出）
docker run -d \
  --name browser-vnc-universal \
  --runtime=nvidia --gpus all \
  --privileged \
  --device /dev/dri:/dev/dri \
  -p 5901:5901 \
  -p 6091:6091 \
  -p 8761:8761 \
  -e VNC_PASSWORD=vncpass123 \
  -e ALLOW_EXIT_FULLSCREEN=true \
  browser-vnc-universal:v14
```

**方法 2：修改 entrypoint.sh 中的默认值**

编辑 `entrypoint.sh` 中的环境变量默认值：
```bash
export ALLOW_EXIT_FULLSCREEN=${ALLOW_EXIT_FULLSCREEN:-true}  # 修改默认值
```

**全屏模式说明**：
- **Kiosk 模式**（`ALLOW_EXIT_FULLSCREEN=false`）：使用 `--kiosk` 参数启动，浏览器完全锁定在全屏模式
  - 无法通过 F11 键退出全屏
  - 无法通过鼠标或键盘操作退出
  - 适合展示和演示场景
  - 防止用户误操作
  
- **普通全屏模式**（`ALLOW_EXIT_FULLSCREEN=true`）：使用 `--start-fullscreen` 参数启动，浏览器以全屏模式启动
  - 可以通过 F11 键退出全屏
  - 可以通过鼠标或键盘操作退出
  - 适合需要灵活操作的场景

## 维护建议

1. **定期更新基础镜像**
   ```bash
   docker pull ubuntu:22.04
   docker build --no-cache -t browser-vnc-universal:v14 .
   ```

2. **监控容器资源**
   ```bash
   docker stats browser-vnc-universal
   nvidia-smi  # 监控 GPU 使用情况
   ```

3. **定期清理日志和缓存**
   ```bash
   # 进入容器
   docker exec -it browser-vnc-universal bash
   
   # 运行日志轮转脚本
   ./log-rotation.sh
   
   # 查看磁盘使用情况
   ./monitor-disk.sh
   ```

4. **备份配置文件**
   - 定期备份 `Dockerfile`、`entrypoint.sh` 和配置文件
   - 使用版本控制（Git）管理配置变更
   - 当前项目已使用 Git 管理（`.git/` 目录）

5. **GPU 状态监控**
   - 定期运行 `./test-gpu.sh` 和 `./verify-gpu.sh`
   - 检查 `Graphics Feature Status.txt` 文件
   - 监控 GPU 内存使用情况
   - 使用 WebGL 测试页面验证 GPU 功能

6. **VNC 性能监控**
   - 定期运行 `./test-vnc-performance.sh`
   - 检查网络连接质量
   - 监控 CPU 和内存使用情况
   - 根据网络条件动态调整性能模式

7. **Windows 平台注意事项**
   - 确保 Docker Desktop 已启动并运行
   - 脚本文件（`entrypoint.sh`）已自动处理 CRLF 转换（`sed -i 's/\r$//'`）
   - 如需编辑脚本，建议使用支持 LF 换行符的编辑器（如 VS Code）
   - GPU 设备映射在 Windows WSL2 环境下可能需要额外配置

8. **日志管理**
   - 定期检查日志文件大小
   - 配置日志轮转策略（100MB 限制）
   - 保留必要的日志用于故障排查
   - 清理过期的日志文件
   - 定期清理任务会自动运行（每小时一次）

## 项目特色

- ✅ **真正的通用性**：无 GPU、AMD GPU、NVIDIA GPU 均可运行
- ✅ **跨平台支持**：支持 Linux、Windows（Docker Desktop）、macOS 等平台
- ✅ **零配置启动**：一条命令即可运行，无需手动配置
- ✅ **全屏显示模式**：浏览器自动全屏启动，适合展示和演示场景
- ✅ **自动分辨率调整**：分辨率自动适应客户端窗口大小，无感同步（v13 新增）
- ✅ **最小化资源占用**：使用 Openbox 替代完整桌面环境，内存占用更低
- ✅ **Google Chrome 优先**：使用本地 deb 包安装 Google Chrome，避免网络依赖，性能更优
- ✅ **SwiftShader 混合模式**：NVIDIA GPU 下智能使用 SwiftShader，平衡性能和稳定性
- ✅ **Xorg/Xvfb 双模式**：支持完整硬件加速和虚拟显示两种模式
- ✅ **智能回退机制**：Xorg 启动失败时自动回退到 Xvfb 模式
- ✅ **国内优化**：使用阿里云镜像源，构建速度快
- ✅ **生产级容错**：多层兜底机制，确保服务稳定运行
- ✅ **安全加固**：禁用危险快捷键和右键菜单，防止误操作退出
- ✅ **智能密码处理**：多种密码生成方式（vncpasswd/tightvncpasswd/直接传递），确保 VNC 连接可靠性
- ✅ **WebSocket 支持**：提供 WebSocket 代理服务，支持浏览器端 VNC 客户端（如 noVNC）
- ✅ **文件传输服务**：提供 WebSocket 文件传输服务（8761 端口），支持通过 WebSocket 上传和下载文件（v14 新增）
- ✅ **完整诊断工具**：提供 6 个专业 GPU 诊断脚本，快速定位和解决 GPU 问题
- ✅ **性能监控套件**：提供 3 个性能监控脚本（包括自动分辨率调整），实时监控容器和 VNC 性能
- ✅ **WebGL 测试套件**：提供 5 个 WebGL 测试页面，全面验证 GPU 加速效果
- ✅ **文件传输服务**：提供 WebSocket 文件传输服务（端口 8761），支持大文件上传下载
- ✅ **完整日志系统**：所有服务均有详细日志，便于问题排查
- ✅ **性能优化**：禁用浏览器后台服务、扩展和不必要功能，提升响应速度
- ✅ **权限修复**：自动修复 X11 权限问题，避免启动警告
- ✅ **GPU 状态实时监控**：启动时自动验证 GPU 状态和使用情况
- ✅ **日志轮转机制**：自动清理旧日志，防止磁盘空间无限增长（100MB 限制）
- ✅ **磁盘监控**：实时监控容器磁盘使用情况，自动触发清理
- ✅ **重启限制**：防止无限重启循环，提高系统稳定性
- ✅ **VNC 性能优化**：支持多种 VNC 性能优化参数
- ✅ **动态性能调整**：支持运行时动态调整 VNC 性能模式（高性能/平衡/节能）
- ✅ **定期清理任务**：每小时自动运行日志轮转和清理任务
- ✅ **智能 Xorg 配置**：根据不同 GPU 类型自动生成对应的 Xorg 配置文件
- ✅ **启动速度优化**：优化启动流程，启动时间约 15 秒（从 ~40 秒优化）

## 开发环境

### 推荐工具
- **Docker Desktop**：Windows/macOS 用户推荐使用
- **Git**：版本控制工具
- **VS Code**：推荐使用的代码编辑器（支持 Docker 扩展）
- **VNC Viewer**：测试 VNC 连接（推荐 RealVNC Viewer 或 TigerVNC）
- **NVIDIA Docker**：NVIDIA GPU 支持的 Docker 运行时
- **Chrome DevTools**：浏览器开发者工具

### 开发工作流
1. **克隆仓库**
   ```bash
   git clone https://gitlab.klcgis.com/zhuangjianglong/browser-vnc-universal.git
   cd browser-vnc-universal
   ```

2. **创建功能分支**
   ```bash
   git checkout -b feature/your-feature-name
   ```

3. **修改代码并测试**
   ```bash
   # 构建镜像
   docker build -t browser-vnc-universal:dev .
   
   # 运行测试
   docker run -d --name test-vnc -p 5901:5901 browser-vnc-universal:dev
   
   # 查看日志
   docker logs -f test-vnc
   
   # 运行 GPU 诊断
   ./test-gpu.sh
   ./verify-gpu.sh
   ./analyze-gpu-test.sh
   
   # 运行性能监控
   ./log-rotation.sh
   ./monitor-disk.sh
   ./test-vnc-performance.sh
   ```

4. **测试 WebGL 功能**
   ```bash
   # 复制测试文件到容器
   docker cp simple-webgl-test.html test-vnc:/home/vncuser/
   
   # 通过 VNC 连接并在浏览器中打开测试页面
   # file:///home/vncuser/simple-webgl-test.html
   ```

5. **测试 VNC 性能调整**
   ```bash
   # 进入容器
   docker exec -it test-vnc bash
   
   # 测试动态性能调整
   vnc-high
   vnc-balanced
   vnc-eco
   ```

6. **提交更改**
   ```bash
   git add .
   git commit -m "feat: 添加新功能描述"
   git push origin feature/your-feature-name
   ```

### 代码规范
- **脚本文件**：使用 LF 换行符（Unix 格式）
- **配置文件**：保持 XML/YAML 格式规范
- **注释**：关键逻辑添加中文注释说明
- **日志输出**：使用 emoji 前缀增强可读性（如 `✅`、`⚠️`、`❌`）
- **HTML 文件**：使用语义化标签，遵循 Web 标准

### 测试检查清单
- [ ] 软件渲染模式测试（无 GPU）
- [ ] AMD GPU 模式测试（如有硬件）
- [ ] NVIDIA GPU 模式测试（如有硬件）
- [ ] Xorg 模式测试（完整硬件加速）
- [ ] Xvfb 模式测试（SwiftShader 混合模式）
- [ ] Xorg 回退到 Xvfb 测试
- [ ] VNC 连接测试
- [ ] 浏览器全屏模式测试
- [ ] 快捷键禁用测试
- [ ] 日志输出完整性检查
- [ ] GPU 诊断工具测试
- [ ] SwiftShader 混合模式验证
- [ ] Chrome GPU 状态页面检查
- [ ] WebGL 测试页面验证
- [ ] 性能监控脚本测试
- [ ] 日志轮转功能测试（浏览器日志 100MB，VNC 日志 10MB）
- [ ] 磁盘监控功能测试
- [ ] VNC 性能测试
- [ ] 动态性能调整测试
- [ ] 重启限制机制测试
- [ ] 定期清理任务测试
- [ ] 文件传输服务测试（WebSocket 8761 端口）
- [ ] 文件传输服务测试（v14 新增）
- [ ] 8761 端口连接测试（v14 新增）

## 贡献指南

欢迎提交 Issue 和 Pull Request！

### 提交 Issue
- 描述问题现象和复现步骤
- 提供容器日志（`docker logs` 输出）
- 说明运行环境（操作系统、Docker 版本、GPU 类型）
- 包含 GPU 诊断脚本输出（如适用）
- 包含性能监控脚本输出（如适用）
- 包含 WebGL 测试页面截图（如适用）
- 包含 VNC 性能测试结果（如适用）

### 提交 Pull Request
- 遵循现有代码风格
- 添加必要的注释和文档
- 确保所有测试通过
- 更新 IFLOW.md 文档（如有架构变更）
- 测试 GPU 诊断工具功能
- 测试性能监控脚本功能
- 测试 WebGL 测试页面功能
- 测试 VNC 性能调整功能
- 测试日志轮转功能
- 测试定期清理任务
- 测试文件传输服务功能
- 测试文件传输服务功能（v14 新增）
- 测试 8761 端口连接性（v14 新增）

## 许可证

本项目配置文件和脚本为开源项目，使用的第三方软件遵循各自的许可证。

## 更新日志

### 最新版本特性 (v14)
- ✅ 新增文件传输 WebSocket 服务（ws_file_server.py），支持通过 WebSocket 上传和下载文件
- ✅ 新增 8761 端口用于文件传输 WebSocket 服务
- ✅ 新增 websockets Python 模块依赖，支持 WebSocket 文件传输
- ✅ 容器启动时自动启动文件传输 WebSocket 服务
- ✅ 文件传输服务日志输出到 `/home/vncuser/.vnc/ws_file_server.log`
- ✅ 优化 Dockerfile 构建流程，移除无效的构建时启动命令
- ✅ 优化 entrypoint.sh 启动流程，集成文件传输服务启动逻辑
- ✅ 修复 ws_file_server.py 文件编码问题（GBK -> UTF-8），解决 Python 语法错误
- ✅ 修复文件传输服务未在容器启动时自动启动的问题
- ✅ 修复 8761 端口连接失败的问题
- ✅ 升级镜像版本到 v14
- ✅ 更新所有文档中的版本引用为 v14

### v13 版本特性
- ✅ 新增自动分辨率调整服务（auto-resize.sh），支持动态适应客户端窗口大小
- ✅ 新增动态虚拟屏幕大小计算，基于 SCREEN_RESOLUTION 的 4 倍，保持长宽比一致
- ✅ 新增初始分辨率自动设置，确保初始分辨率与 SCREEN_RESOLUTION 一致
- ✅ 新增每 5 秒自动检测分辨率变化机制，实现无感同步
- ✅ 新增 noVNC 客户端配置支持（ClientRemote.vue），启用会话调整和拉伸填充模式
- ✅ 优化 x11vnc 启动参数，添加 -xrandr、-modtweak、-nowf、-nowcr 支持动态分辨率调整
- ✅ 修改 Xorg 配置，将虚拟屏幕大小从固定 8192x8192 改为动态计算
- ✅ 修复 x11vnc "resize prohibited" 问题，移除冲突的 -threads 和 -noxdamage 参数
- ✅ 修复 auto-resize.sh 中 last_connections 变量未初始化导致的错误
- ✅ 修复 auto-resize.sh 双循环问题，主循环调用 monitor_and_adjust() 函数
- ✅ 修复虚拟屏幕大小固定为 8192x8192 导致长宽比不一致的问题
- ✅ 修复初次分辨率没有使用 SCREEN_RESOLUTION 参数的问题
- ✅ 升级镜像版本到 v13
- ✅ 更新所有文档中的版本引用为 v13

### v12 版本特性
- ✅ 新增 xrandr 工具支持，允许运行时动态修改分辨率
- ✅ 安装 x11-server-utils 包，提供完整的 X11 工具集
- ✅ 支持 Xorg 模式下容器运行后使用 xrandr 命令修改分辨率
- ✅ 升级镜像版本到 v12
- ✅ 更新 Docker Compose 多实例配置使用 v12 镜像
- ✅ 更新所有文档中的版本引用为 v12

### v11 版本特性
- ✅ 新增 SCREEN_RESOLUTION 环境变量，支持自定义桌面分辨率
- ✅ 支持多种分辨率格式：1920x1080（默认）、2560x1440、3840x2160 等
- ✅ 分辨率设置同时应用于 Xorg 和 Xvfb 两种模式
- ✅ 新增 ALLOW_EXIT_FULLSCREEN 环境变量，控制是否允许退出全屏
- ✅ 支持 Kiosk 模式（锁定全屏，无法退出）和普通全屏模式（可退出）
- ✅ 容器启动时显示当前分辨率和全屏模式信息
- ✅ 优化 Xorg 配置文件生成，使用变量替换硬编码分辨率
- ✅ 更新文档，添加分辨率和全屏模式配置详细说明和使用示例
- ✅ 统一 Docker Compose 多实例版本为 v11
- ✅ 更新所有文档中的版本引用为 v11

### v10 版本特性
- ✅ 添加 WebSocket 代理服务（websockify），支持浏览器端 VNC 客户端
- ✅ 新增 WS_PORT 环境变量，默认值为 6091
- ✅ WebSocket 服务监听所有网络接口（0.0.0.0），支持外部访问
- ✅ 移除 --disable-gpu-sandbox 参数，消除浏览器警告提示
- ✅ 修复浏览器顶部显示的"unsupported command-line flag"警告
- ✅ 优化浏览器启动参数，移除重复的 GPU 沙箱配置
- ✅ 提升用户体验，移除不必要的警告信息
- ✅ 优化启动速度，启动时间约 15 秒（从 ~40 秒优化）
- ✅ 优化等待时间：进程清理 1 秒、Xorg 5 秒、Xvfb 3 秒、浏览器 2 秒
- ✅ 统一 Docker Compose 多实例版本为 v10
- ✅ 更新所有文档中的版本引用为 v10

### v9 版本特性
- ✅ 禁用浏览器顶部所有提示信息（信息栏、密码保存、翻译提示等）
- ✅ 添加 --disable-infobars 参数禁用信息栏
- ✅ 添加 --disable-session-crashed-bubble 参数禁用会话崩溃提示
- ✅ 添加 --disable-save-password-bubble 参数禁用密码保存提示
- ✅ 添加 --disable-translate 参数禁用翻译提示
- ✅ 添加 --disable-popup-blocking 参数禁用弹窗阻止提示
- ✅ 添加 --disable-component-update 参数禁用组件更新提示
- ✅ 添加 --disable-background-networking 参数禁用后台网络活动
- ✅ 添加 --disable-client-side-phishing-detection 参数禁用钓鱼检测提示
- ✅ 添加 --disable-sync 参数禁用同步提示
- ✅ 添加 --disable-default-apps 参数禁用默认应用提示
- ✅ 添加 --metrics-recording-only 参数仅记录指标
- ✅ 添加 --no-report-upload 参数禁止上传报告
- ✅ 统一 Docker Compose 多实例版本为 v9
- ✅ 更新所有文档中的版本引用为 v9

### v8 版本特性
- ✅ Google Chrome 浏览器集成（本地 deb 包安装）
- ✅ 完整的全屏模式参数配置（Chrome 优化版本）
- ✅ SwiftShader 混合模式实现（NVIDIA GPU）
- ✅ 智能 GPU 检测和自动降级
- ✅ 多种 VNC 密码生成方式兜底
- ✅ Openbox 窗口管理器替代完整桌面
- ✅ 禁用浏览器后台服务优化性能
- ✅ 完善的日志系统和错误处理
- ✅ X11 权限自动修复机制
- ✅ Windows/Linux/macOS 跨平台支持
- ✅ 用户 sudo 权限配置，提升系统兼容性
- ✅ 6 个专业 GPU 诊断脚本
- ✅ 3 个性能监控脚本
- ✅ 5 个 WebGL 测试页面
- ✅ GPU 状态实时监控和验证
- ✅ DBus 服务自动启动
- ✅ Docker Compose 多实例支持（4 个实例）
- ✅ GPU 功能状态报告生成
- ✅ 日志轮转和清理机制（100MB 限制）
- ✅ 磁盘监控和自动清理
- ✅ VNC 性能测试和优化
- ✅ WebGL 上下文丢失和恢复处理
- ✅ 软件渲染器自动检测和优化
- ✅ Canvas 2D 兜底渲染方案
- ✅ 日志大小限制和文件数量配置
- ✅ Xorg 优先模式（默认使用 Xorg）
- ✅ Xorg 启动失败智能回退到 Xvfb
- ✅ 智能生成 Xorg 配置文件（根据 GPU 类型）
- ✅ VNC 性能优化（16ms 轮询，62.5 FPS 理论帧率）
- ✅ 动态 VNC 性能调整（高性能/平衡/节能模式）
- ✅ VNC 性能监控和日志记录
- ✅ 定期清理任务（每小时自动运行）
- ✅ 完善的浏览器 GPU 参数配置
- ✅ GPU 环境变量优化（NVIDIA/AMD）