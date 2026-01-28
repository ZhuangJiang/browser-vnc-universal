#!/bin/bash
set -e

# 重启限制机制（防止无限重启）
RESTART_COUNT_FILE="/tmp/.restart_count"
MAX_RESTARTS=5
RESTART_WINDOW=300  # 5分钟窗口

if [ -f "$RESTART_COUNT_FILE" ]; then
    RESTART_COUNT=$(cat "$RESTART_COUNT_FILE")
    RESTART_TIME=$(stat -c %Y "$RESTART_COUNT_FILE" 2>/dev/null || echo 0)
    CURRENT_TIME=$(date +%s)
    
    # 如果在时间窗口内重启次数过多，延迟启动
    if [ $((CURRENT_TIME - RESTART_TIME)) -lt $RESTART_WINDOW ] && [ "$RESTART_COUNT" -ge $MAX_RESTARTS ]; then
        echo "🚫 [重启限制] 检测到频繁重启，延迟60秒后启动..."
        sleep 60
        rm -f "$RESTART_COUNT_FILE"
    elif [ $((CURRENT_TIME - RESTART_TIME)) -gt $RESTART_WINDOW ]; then
        # 重置计数器（超过时间窗口）
        rm -f "$RESTART_COUNT_FILE"
    fi
fi

# 记录重启次数
echo $((RESTART_COUNT + 1)) > "$RESTART_COUNT_FILE"

# ===================== 基础配置 & 容错前置 =====================
# 环境变量默认值
export DISPLAY=${DISPLAY:-:1}
export XAUTHORITY=${XAUTHORITY:-$HOME/.Xauthority}
export VNC_PASSWORD=${VNC_PASSWORD:-vncpass123}
export BROWSER_URL=${BROWSER_URL:-https://www.baidu.com}
export VNC_PORT=${VNC_PORT:-5901}
export WS_PORT=${WS_PORT:-6091}
export XSERVER_MODE=${XSERVER_MODE:-xorg}  # xorg 或 xvfb
export SCREEN_RESOLUTION=${SCREEN_RESOLUTION:-1920x1080}  # 屏幕分辨率，格式：宽x高
export ALLOW_EXIT_FULLSCREEN=${ALLOW_EXIT_FULLSCREEN:-false}  # 是否允许退出全屏（默认不允许）

# 强制创建必要目录（核心：解决日志/密码文件不存在问题）
mkdir -p "$HOME/.vnc" "$HOME/.cache/chromium"
chmod -R 700 "$HOME/.vnc" "$HOME/.cache/chromium"
chown -R $(whoami):$(whoami) "$HOME/.vnc" "$HOME/.cache/chromium"

# 解析屏幕分辨率
SCREEN_WIDTH=$(echo $SCREEN_RESOLUTION | cut -d'x' -f1)
SCREEN_HEIGHT=$(echo $SCREEN_RESOLUTION | cut -d'x' -f2)
SCREEN_DEPTH=24  # 颜色深度固定为24位

# 计算虚拟屏幕大小（SCREEN_RESOLUTION 的倍数，保持长宽比）
VIRTUAL_WIDTH=$((SCREEN_WIDTH * 4))
VIRTUAL_HEIGHT=$((SCREEN_HEIGHT * 4))

echo "📺 [分辨率] 设置桌面分辨率：${SCREEN_WIDTH}x${SCREEN_HEIGHT}x${SCREEN_DEPTH}"
echo "📺 [虚拟屏幕] 虚拟屏幕大小：${VIRTUAL_WIDTH}x${VIRTUAL_HEIGHT}"

# ===================== 第一步：鲁棒检测GPU类型 =====================
GPU_TYPE="software"  # 默认软件渲染
GPU_PARAMS=""        # Chromium参数
XVFB_EXTENSIONS=""   # Xvfb扩展参数

# 检查是否强制禁用GPU
if [ "${DISABLE_GPU}" = "1" ]; then
    echo "🔍 [GPU检测] 强制禁用GPU，启用软件渲染模式"
    GPU_PARAMS="--disable-gpu --disable-gpu-compositing --disable-vulkan --disable-egl --disable-software-rasterizer"
    XVFB_EXTENSIONS=""  # 软件渲染无需扩展
    GPU_TYPE="software"
else
    # 检测NVIDIA GPU（优先级1）
    if (command -v nvidia-smi &> /dev/null && nvidia-smi > /dev/null 2>&1) || [ -c /dev/nvidia0 ] || [ -c /dev/nvidia1 ]; then
        GPU_TYPE="nvidia"
        echo "🔍 [GPU检测] 发现NVIDIA GPU，启用硬件加速模式"
        
        # 根据X服务器模式选择不同的GPU参数
            if [ "$XSERVER_MODE" = "xorg" ]; then
                # Xorg模式：完整硬件加速
                        GPU_PARAMS="--enable-gpu \
                                    --enable-gpu-compositing \
                                    --enable-gpu-rasterization \
                                    --enable-oop-rasterization \
                                    --enable-webgl \
                                    --enable-webgl2 \
                                    --enable-webgl2-compute-context \
                                    --enable-accelerated-2d-canvas \
                                    --use-angle=gl \
                                    --disable-gpu-driver-bug-workarounds \
                                    --disable-software-rasterizer \
                                    --force-gpu-rasterization \
                                    --enable-accelerated-video-decode \
                                    --enable-accelerated-video-encode \
                                    --enable-vulkan \
                                    --enable-features=Vulkan \
                                    --disable-dev-shm-usage \
                                    --ignore-gpu-blacklist \
                                    --enable-zero-copy \
                                    --enable-native-gpu-memory-buffers \
                                    --disable-gpu-vsync \
                                    --gpu-rasterization-msaa-sample-count=4 \
                                    --enable-hardware-overlays"
    else
            # Xvfb模式：SwiftShader混合模式
            GPU_PARAMS="--enable-gpu \
                        --enable-gpu-compositing \
                        --enable-gpu-rasterization \
                        --enable-oop-rasterization \
                        --enable-webgl \
                        --enable-webgl2 \
                        --enable-webgl2-compute-context \
                        --enable-accelerated-2d-canvas \
                        --use-gl=swiftshader \
                        --use-angle=swiftshader \
                        --use-cmd-decoder=passthrough \
                        --disable-gpu-driver-bug-workarounds \
                        --disable-software-rasterizer \
                        --enable-features=SwiftShader \
                        --force-gpu-rasterization \
                        --disable-accelerated-video-decode \
                        --disable-accelerated-video-encode \
                        --disable-vulkan \
                        --disable-dev-shm-usage"
        fi
      
        XVFB_EXTENSIONS="+extension GLX +extension RANDR +extension RENDER +extension DOUBLE-BUFFER"  # GPU渲染扩展（启用GLX）
        # NVIDIA硬件渲染环境变量 - 优化性能
            export NVIDIA_DRIVER_CAPABILITIES=graphics,utility,compute,display
            export NVIDIA_VISIBLE_DEVICES=all
            export LD_LIBRARY_PATH=/usr/lib/x86_64-linux-gnu:/usr/lib/nvidia-580:/usr/lib/x86_64-linux-gnu/nvidia-580:$LD_LIBRARY_PATH
            export __NV_PRIME_RENDER_OFFLOAD=1
            export __GLX_VENDOR_LIBRARY_NAME=nvidia
            export __GLVND_ALLOWED_EXTENSIONS=GL,GLX,EGL
            export GBM_BACKEND=nvidia-drm
            export __EGL_VENDOR_LIBRARY_FILENAMES=/usr/share/glvnd/egl_vendor.d/10_nvidia.json
            # 强制使用NVIDIA硬件，禁用软件渲染
            export LIBGL_ALWAYS_SOFTWARE=0
            export LIBGL_ALWAYS_INDIRECT=0
            export __GL_ALLOW_SOFTWARE_ACCELERATION=0
            export __GL_THREADED_OPTIMIZATIONS=1
            export __GL_SHADER_DISK_CACHE=1
            export __GL_SHADER_DISK_CACHE_PATH=/tmp
            # 性能优化环境变量
            export __GL_MAX_FRAMES_PENDING=2
            export __GL_SYNC_TO_VBLANK=0
            export __GL_YIELD=USLEEP
            export CUDA_CACHE_DISABLE=0
            export CUDA_CACHE_PATH=/tmp
            export CUDA_CACHE_MAXSIZE=536870912
            export __CUDA_AUTO_BOOST=1
            export __CUDA_AUTO_BOOST_CONFIG=1,1,0
    # 检测AMD/Intel GPU（优先级2）
    elif [ -c /dev/dri/card0 ] || [ -c /dev/dri/card1 ] || [ -c /dev/dri/renderD128 ] || [ -c /dev/dri/renderD129 ]; then
        GPU_TYPE="amd"
        echo "🔍 [GPU检测] 发现AMD/Intel GPU，启用硬件加速模式"
        # AMD/Intel专属参数（优化版本）
        GPU_PARAMS="--enable-gpu \
                    --enable-gpu-compositing \
                    --enable-gpu-rasterization \
                    --enable-oop-rasterization \
                    --enable-webgl \
                    --enable-webgl2 \
                    --enable-accelerated-2d-canvas \
                    --use-gl=egl \
                    --use-angle=gl \
                    --enable-vulkan \
                    --ignore-gpu-blocklist \
                    --disable-gpu-driver-bug-workarounds \
                    --force-gpu-rasterization"
        XVFB_EXTENSIONS="+extension GLX +extension RANDR +extension RENDER +extension DOUBLE-BUFFER"  # GPU渲染扩展（启用GLX）
        # AMD/Intel环境变量
        export DRM_DEVICE=/dev/dri/card0
        export LIBVA_DRIVER_NAME=i965  # Intel GPU驱动

    # 无GPU：纯软件渲染（兜底）
    else
        echo "🔍 [GPU检测] 未发现硬件GPU，启用软件渲染模式（容器仍可正常运行）"
        GPU_PARAMS="--disable-gpu --disable-gpu-compositing --disable-vulkan --disable-egl --disable-software-rasterizer"
        XVFB_EXTENSIONS=""  # 软件渲染无需扩展
    fi
fi

# ===================== 第二步：清理残留资源（避免端口/进程占用） =====================
echo "🧹 [清理] 清理残留进程/文件..."
# 使用sudo清理X11锁文件，避免权限问题
sudo rm -f /tmp/.X1-lock /tmp/.X${DISPLAY#:}-lock /tmp/.X11-unix/X${DISPLAY#:}
pkill -f Xvfb || true
pkill -f Xorg || true
pkill -f x11vnc || true
pkill -f xfce4-session || true
pkill -f chromium || true
sleep 1  # 等待进程清理完成（优化：2秒→1秒）

# 修复 /tmp/.X11-unix 权限问题
sudo mkdir -p /tmp/.X11-unix 2>/dev/null || mkdir -p /tmp/.X11-unix
sudo chmod 1777 /tmp/.X11-unix 2>/dev/null || chmod 1777 /tmp/.X11-unix 2>/dev/null || true

# 设置XDG_RUNTIME_DIR（解决EGL错误）
export XDG_RUNTIME_DIR=/tmp/runtime-vncuser
mkdir -p $XDG_RUNTIME_DIR
chmod 700 $XDG_RUNTIME_DIR || true

# 启动DBus服务（解决Chrome依赖问题）
echo "🔧 [DBus] 启动DBus服务..."
if [ ! -f /var/run/dbus/pid ]; then
    sudo service dbus start 2>/dev/null || {
        sudo mkdir -p /var/run/dbus
        sudo dbus-daemon --system --fork
    }
fi

# 创建会话DBus目录
mkdir -p $HOME/.dbus/session-bus

# 启动会话DBus（使用正确的地址）
dbus-daemon --session --fork --address="unix:path=$HOME/.dbus/session-bus" 2>/dev/null || {
    # 备选方案：使用临时文件
    export DBUS_SESSION_BUS_ADDRESS="unix:abstract=$HOME/.dbus/session-bus"
    dbus-daemon --session --fork --address=$DBUS_SESSION_BUS_ADDRESS 2>/dev/null || true
}
export DBUS_SESSION_BUS_ADDRESS="unix:path=$HOME/.dbus/session-bus"
# DBus 启动很快，无需等待

# ===================== 第三步：启动X服务器（强制使用Xorg） =====================
echo "🖥️ [Xorg] 启动X服务器（$GPU_TYPE模式）..."

# 创建Xorg配置文件
if [ "$GPU_TYPE" = "nvidia" ]; then
    # NVIDIA GPU配置
    cat > /tmp/xorg.conf << EOF
Section "ServerFlags"
    Option "DontVTSwitch" "on"
    Option "AllowMouseOpenFail" "on"
    Option "AutoAddDevices" "off"
    Option "AutoAddGPU" "off"
EndSection

Section "Device"
    Identifier "NVIDIA GPU"
    Driver "nvidia"
    BusID "PCI:1:0:0"
    Option "UseDisplayDevice" "none"
    Option "ConnectedMonitor" "DFP"
    Option "AllowEmptyInitialConfiguration" "true"
    Option "UseEDID" "false"
    Option "ModeValidation" "NoVesaModes,NoXServerModes,NoEdidModes"
EndSection

Section "Screen"
    Identifier "Screen0"
    Device "NVIDIA GPU"
    DefaultDepth $SCREEN_DEPTH
    Option "AddARGBGLXVisuals" "true"
    Option "RenderAccel" "true"
    SubSection "Display"
        Depth $SCREEN_DEPTH
        Modes "${SCREEN_WIDTH}x${SCREEN_HEIGHT}"
        Virtual $VIRTUAL_WIDTH $VIRTUAL_HEIGHT
    EndSubSection
EndSection

Section "ServerLayout"
    Identifier "Layout0"
    Screen "Screen0"
EndSection
EOF
    # 使用特殊的Xorg参数避免tty权限问题
    XORG_CMD="Xorg $DISPLAY -config /tmp/xorg.conf -noreset -ac -sharevts -novtswitch"
    export __GLX_VENDOR_LIBRARY_NAME=nvidia
elif [ "$GPU_TYPE" = "amd" ]; then
    # AMD GPU配置
    cat > /tmp/xorg.conf << EOF
Section "ServerFlags"
    Option "DontVTSwitch" "on"
    Option "AllowMouseOpenFail" "on"
EndSection

Section "Device"
    Identifier "AMD GPU"
    Driver "amdgpu"
    BusID "PCI:1:0:0"
EndSection

Section "Screen"
    Identifier "Screen0"
    Device "AMD GPU"
    DefaultDepth $SCREEN_DEPTH
    SubSection "Display"
        Depth $SCREEN_DEPTH
        Modes "${SCREEN_WIDTH}x${SCREEN_HEIGHT}"
        Virtual $VIRTUAL_WIDTH $VIRTUAL_HEIGHT
    EndSubSection
EndSection

Section "ServerLayout"
    Identifier "Layout0"
    Screen "Screen0"
EndSection
EOF
    XORG_CMD="Xorg $DISPLAY -config /tmp/xorg.conf -noreset -ac -sharevts -novtswitch"
else
    # 软件渲染配置
    cat > /tmp/xorg.conf << EOF
Section "ServerFlags"
    Option "DontVTSwitch" "on"
    Option "AllowMouseOpenFail" "on"
EndSection

Section "Device"
    Identifier "Framebuffer"
    Driver "fbdev"
EndSection

Section "Screen"
    Identifier "Screen0"
    Device "Framebuffer"
    DefaultDepth $SCREEN_DEPTH
    SubSection "Display"
        Depth $SCREEN_DEPTH
        Modes "${SCREEN_WIDTH}x${SCREEN_HEIGHT}"
        Virtual $VIRTUAL_WIDTH $VIRTUAL_HEIGHT
    EndSubSection
EndSection

Section "ServerLayout"
    Identifier "Layout0"
    Screen "Screen0"
EndSection
EOF
    XORG_CMD="Xorg $DISPLAY -config /tmp/xorg.conf -noreset -ac -sharevts -novtswitch"
fi

# 启动Xorg（使用sudo以获得必要权限）
sudo $XORG_CMD > "$HOME/.vnc/xorg.log" 2>&1 &
XVFB_PID=$!
sleep 5  # 等待 Xorg 启动（优化：8秒→5秒）

# 设置初始分辨率为 SCREEN_RESOLUTION（确保长宽比一致）
echo "📺 [分辨率] 设置初始分辨率：${SCREEN_WIDTH}x${SCREEN_HEIGHT}"
xrandr -display $DISPLAY --fb "${SCREEN_WIDTH}x${SCREEN_HEIGHT}" 2>/dev/null || \
    echo "⚠️ [分辨率] 初始分辨率设置失败"

# 验证Xorg启动
if ! xset q -display $DISPLAY > /dev/null 2>&1; then
    echo "❌ [Xorg] 启动失败，日志："
    cat "$HOME/.vnc/xorg.log"
    echo "🔄 [回退] Xorg失败，自动切换到Xvfb模式..."
    
    # 终止Xorg进程
    sudo pkill -f "Xorg.*$DISPLAY" 2>/dev/null || true
    sleep 1  # 等待 Xorg 终止（优化：2秒→1秒）
    
    # 启动Xvfb作为备选方案
    echo "🖥️ [Xvfb] 启动虚拟显示服务器..."
    Xvfb $DISPLAY -screen 0 ${SCREEN_WIDTH}x${SCREEN_HEIGHT}x${SCREEN_DEPTH} -ac -nolisten tcp -noreset $XVFB_EXTENSIONS > "$HOME/.vnc/xvfb.log" 2>&1 &
    XVFB_PID=$!
    sleep 3  # 等待 Xvfb 启动（优化：5秒→3秒）
    
    # 验证Xvfb启动
    if ! xset q -display $DISPLAY > /dev/null 2>&1; then
        echo "❌ [Xvfb] 启动也失败，但继续尝试启动VNC服务..."
    else
        echo "✅ [Xvfb] 启动成功！"
    fi
else
    echo "✅ [Xorg] 启动成功！"
fi

# ===================== 第四步：验证GPU和GL支持（GPU模式下） =====================
if [ "$GPU_TYPE" != "software" ]; then
    echo "🔍 [GPU验证] 检查GPU硬件支持..."
    
    # 等待X服务器完全启动
    sleep 3
    
    # 检查OpenGL支持
    if command -v glxinfo &> /dev/null; then
        if glxinfo -display $DISPLAY 2>/dev/null | grep -q "direct rendering: Yes"; then
            echo "✅ [GPU验证] OpenGL直接渲染支持正常"
            GL_VERSION=$(glxinfo -display $DISPLAY 2>/dev/null | grep "OpenGL version" | head -1)
            echo "📋 [GPU验证] $GL_VERSION"
            
            # 检查OpenGL扩展
            if glxinfo -display $DISPLAY 2>/dev/null | grep -q "GL_EXT_texture_compression_s3tc"; then
                echo "✅ [GPU验证] S3TC纹理压缩支持正常"
            fi
            
            # 检查GLX版本
            GLX_VERSION=$(glxinfo -display $DISPLAY 2>/dev/null | grep "server glx version" | head -1)
            echo "📋 [GPU验证] $GLX_VERSION"
        else
            echo "⚠️ [GPU验证] OpenGL直接渲染检测失败"
        fi
    else
        echo "⚠️ [GPU验证] glxinfo工具不可用，跳过OpenGL检测"
    fi
    
    # 检查GPU设备
    if [ "$GPU_TYPE" = "nvidia" ] && [ -c /dev/nvidia0 ]; then
        echo "✅ [GPU验证] NVIDIA GPU设备可用: /dev/nvidia0"
        if command -v nvidia-smi &> /dev/null; then
            GPU_INFO=$(nvidia-smi --query-gpu=name,driver_version --format=csv,noheader 2>/dev/null | head -1)
            echo "📋 [GPU验证] GPU信息: $GPU_INFO"
        fi
    elif [ "$GPU_TYPE" = "amd" ] && [ -c /dev/dri/card0 ]; then
        echo "✅ [GPU验证] AMD/Intel GPU设备可用: /dev/dri/card0"
    fi
    
    # 设置GPU环境变量
    export LIBGL_ALWAYS_SOFTWARE=0
    export LIBGL_ALWAYS_INDIRECT=0
    export __GL_THREADED_OPTIMIZATIONS=1
    export __GL_SHADER_DISK_CACHE=1
    export __GL_SHADER_DISK_CACHE_PATH=/tmp
    
    # 测试WebGL环境
    echo "🔍 [WebGL验证] 测试WebGL环境..."
    export GALLIUM_DRIVER=nvidia
    export EGL_PLATFORM=x11
fi

# ===================== 第五步：配置X授权（避免权限错误） =====================
echo "🔑 [授权] 配置X服务器授权..."
xauth generate $DISPLAY . trusted 2>/dev/null || true
xauth add $DISPLAY . $(mcookie) 2>/dev/null || true
chmod 600 $XAUTHORITY 2>/dev/null || true

# ===================== 第五步：启动最小化窗口管理器 =====================
echo "🖨️ [桌面] 启动最小化窗口管理器..."
# 仅启动窗口管理器，不启动完整的桌面环境
dbus-launch openbox > "$HOME/.vnc/xfce.log" 2>&1 &
# Openbox 启动很快，无需等待

# ===================== 第六步：配置VNC密码（彻底绕开vncpasswd） =====================
echo "🔐 [VNC] 配置VNC密码..."
# 密码长度校验（强制≥6位）
if [ ${#VNC_PASSWORD} -lt 6 ]; then
    echo "⚠️ [VNC] 密码长度不足6位，自动重置为默认密码：vncpass123"
    VNC_PASSWORD="vncpass123"
fi

# 标记是否使用直接密码模式（绕开密码文件）
USE_DIRECT_PASSWD="true"

# 尝试生成密码文件（仅当vncpasswd存在时）
if command -v vncpasswd &> /dev/null; then
    echo -e "$VNC_PASSWORD\n$VNC_PASSWORD" | vncpasswd -f > "$HOME/.vnc/passwd"
    chmod 600 "$HOME/.vnc/passwd"
    USE_DIRECT_PASSWD="false"
    echo "✅ [VNC] 已生成密码文件"
elif command -v tightvncpasswd &> /dev/null; then
    echo -e "$VNC_PASSWORD\n$VNC_PASSWORD" | tightvncpasswd -f > "$HOME/.vnc/passwd"
    chmod 600 "$HOME/.vnc/passwd"
    USE_DIRECT_PASSWD="false"
    echo "✅ [VNC] 已生成密码文件"
else
    echo "⚠️ [VNC] 未找到vncpasswd工具，将直接传递密码（兼容模式）"
fi

# ===================== 第七步：启动x11vnc服务（优化帧率） =====================
echo "📡 [VNC] 启动VNC服务（端口：$VNC_PORT，帧率优化）..."

# VNC帧率优化参数
VNC_WAIT_MS=16        # 轮询间隔16ms，理论帧率62.5 FPS
VNC_DEFER_MS=10       # 延迟更新10ms，提升响应性
VNC_COMPRESS_LEVEL=6  # 压缩级别6，平衡性能与带宽

if [ "$USE_DIRECT_PASSWD" = "true" ]; then
    # 无密码文件时，直接用-passwd参数指定密码（无冲突）
    x11vnc -display $DISPLAY -auth $XAUTHORITY \
      -rfbport $VNC_PORT \
      -passwd "$VNC_PASSWORD" \
      -forever -shared \
      -xrandr \
      -modtweak \
      -nowf \
      -nowcr \
      -wait $VNC_WAIT_MS \
      -defer $VNC_DEFER_MS \
      -wait_ui 2.0 \
      -setdefer 1 \
      -noshm \
      > "$HOME/.vnc/x11vnc.log" 2>&1 &
else
    # 有密码文件时，仅用-rfbauth（移除-passwdfile，解决冲突）
    x11vnc -display $DISPLAY -auth $XAUTHORITY \
      -rfbport $VNC_PORT \
      -rfbauth "$HOME/.vnc/passwd" \
      -forever -shared \
      -xrandr \
      -modtweak \
      -nowf \
      -nowcr \
      -wait $VNC_WAIT_MS \
      -defer $VNC_DEFER_MS \
      -wait_ui 2.0 \
      -setdefer 1 \
      -noshm \
      > "$HOME/.vnc/x11vnc.log" 2>&1 &
fi

echo "⚡ [VNC] 帧率优化已启用：${VNC_WAIT_MS}ms轮询，${VNC_DEFER_MS}ms延迟，多线程模式"

# ===================== 第八步：启动websockify服务（WebSocket代理） =====================
echo "🌐 [WebSocket] 启动WebSocket代理服务（端口：$WS_PORT -> $VNC_PORT）..."

if command -v websockify &> /dev/null; then
    websockify \
        0.0.0.0:$WS_PORT \
        localhost:$VNC_PORT \
        > "$HOME/.vnc/websockify.log" 2>&1 &
# websockify 启动很快，无需等待

    if pgrep -f websockify > /dev/null; then
        echo "✅ [WebSocket] 服务运行正常，PID: $(pgrep -f websockify)"
        echo "📌 [WebSocket] 访问地址：ws://你的主机IP:$WS_PORT"
    else
        echo "⚠️ [WebSocket] 服务启动失败，检查日志: $HOME/.vnc/websockify.log"
    fi
else
    echo "⚠️ [WebSocket] websockify未安装，跳过WebSocket代理服务"
fi

# ===================== 启动文件传输WebSocket服务 =====================
echo "📁 [文件服务] 启动文件传输WebSocket服务（端口：8761）..."

if [ -f "$HOME/ws_file_server.py" ]; then
    # 检查 websockets 模块是否安装
    if python3 -c "import websockets" 2>/dev/null; then
        nohup python3 "$HOME/ws_file_server.py" > "$HOME/.vnc/ws_file_server.log" 2>&1 &
        sleep 2  # 等待服务启动

        if pgrep -f "ws_file_server.py" > /dev/null; then
            echo "✅ [文件服务] 服务运行正常，PID: $(pgrep -f ws_file_server.py)"
            echo "📌 [文件服务] 访问地址：ws://你的主机IP:8761"
        else
            echo "⚠️ [文件服务] 服务启动失败，检查日志: $HOME/.vnc/ws_file_server.log"
        fi
    else
        echo "⚠️ [文件服务] websockets 模块未安装，跳过文件传输服务"
    fi
else
    echo "⚠️ [文件服务] ws_file_server.py 不存在，跳过文件传输服务"
fi

# VNC性能监控函数
monitor_vnc_performance() {
    # VNC 服务已经启动，无需等待
    
    # 检查VNC进程状态
    if pgrep -f x11vnc > /dev/null; then
        echo "✅ [VNC] 服务运行正常，PID: $(pgrep -f x11vnc)"
        
        # 显示配置信息
        echo "📊 [VNC] 性能配置："
        echo "   - 理论帧率: $((1000 / VNC_WAIT_MS)) FPS"
        echo "   - 更新延迟: ${VNC_DEFER_MS}ms"
        echo "   - 压缩级别: ${VNC_COMPRESS_LEVEL}"
        echo "   - 多线程模式: 启用"
        echo "   - 智能更新: 启用 (wait_ui=2.0)"
        
        # 监控连接状态
        local connection_count=$(netstat -an 2>/dev/null | grep ":$VNC_PORT.*ESTABLISHED" | wc -l)
        echo "🌐 [VNC] 当前连接数: $connection_count"
        
        # 记录性能参数到日志
        echo "[$(date)] VNC性能配置: wait=${VNC_WAIT_MS}ms, defer=${VNC_DEFER_MS}ms, compress=${VNC_COMPRESS_LEVEL}" >> "$HOME/.vnc/vnc_performance.log"
    else
        echo "❌ [VNC] 服务启动失败，检查日志: $HOME/.vnc/x11vnc.log"
        if [ -f "$HOME/.vnc/x11vnc.log" ]; then
            echo "📋 [VNC] 错误详情："
            cat "$HOME/.vnc/x11vnc.log"
        fi
        
        # 尝试手动启动VNC服务进行诊断
        echo "🔧 [VNC] 尝试手动启动VNC服务进行诊断..."
        echo "📋 [VNC] 显示环境：DISPLAY=$DISPLAY, XAUTHORITY=$XAUTHORITY"
        echo "📋 [VNC] 检查X服务器：xset q -display $DISPLAY"
        if xset q -display $DISPLAY > /dev/null 2>&1; then
            echo "✅ [VNC] X服务器响应正常"
            echo "🔧 [VNC] 手动启动x11vnc："
            x11vnc -display $DISPLAY -auth $XAUTHORITY -rfbport $VNC_PORT -passwd "$VNC_PASSWORD" -forever -shared -o "$HOME/.vnc/x11vnc_manual.log" 2>&1 &
        else
            echo "❌ [VNC] X服务器无响应，这是VNC启动失败的根本原因"
        fi
    fi
}

# 启动性能监控（后台运行）
monitor_vnc_performance &
# 性能监控是后台任务，无需等待

# ===================== 第八步：启动自动分辨率调整服务 =====================
echo "🔄 [自动分辨率] 启动自动分辨率调整服务..."

# 检查 auto-resize.sh 是否存在
if [ -f "$HOME/auto-resize.sh" ]; then
    # 转换换行符格式（Windows兼容）
    sed -i 's/\r$//' "$HOME/auto-resize.sh"
    chmod +x "$HOME/auto-resize.sh"
    
    # 启动自动分辨率调整服务（后台运行）
    bash "$HOME/auto-resize.sh" > "$HOME/.vnc/auto-resize.log" 2>&1 &
    AUTO_RESIZE_PID=$!
    
    echo "✅ [自动分辨率] 服务运行正常，PID: $AUTO_RESIZE_PID"
    echo "📌 [自动分辨率] 日志文件: $HOME/.vnc/auto-resize.log"
    echo "📌 [自动分辨率] 功能：自动检测 VNC 连接并调整分辨率以适应客户端窗口大小"
else
    echo "⚠️ [自动分辨率] auto-resize.sh 不存在，跳过自动分辨率调整服务"
fi

# ===================== 第九步：启动浏览器（Kiosk全屏模式） =====================
echo "🌐 [浏览器] 启动浏览器（Kiosk模式）：$BROWSER_URL"

# 设置图形环境变量
export DISPLAY=$DISPLAY
export XAUTHORITY=$XAUTHORITY
export XDG_RUNTIME_DIR=/tmp/runtime-vncuser
export __GLX_VENDOR_LIBRARY_NAME=nvidia
export LIBGL_ALWAYS_SOFTWARE=0
export LIBGL_ALWAYS_INDIRECT=0
export EGL_PLATFORM=x11
export GBM_BACKEND=nvidia-drm
export __EGL_VENDOR_LIBRARY_FILENAMES=/usr/share/glvnd/egl_vendor.d/10_nvidia.json
export __GL_THREADED_OPTIMIZATIONS=1
export __GL_SHADER_DISK_CACHE=1
export __GL_SHADER_DISK_CACHE_PATH=/tmp

# Chrome缓存和日志大小限制（防止磁盘无限增长）
export CHROME_DISK_CACHE_SIZE="536870912"  # 限制缓存为512MB
export CHROME_MEDIA_CACHE_SIZE="104857600"  # 限制媒体缓存为100MB
export CHROME_LOG_LEVEL="ERROR"  # 只记录错误日志，减少日志量

# ===================== 日志轮转机制 =====================
echo "📝 [日志] 检查并轮转日志文件..."
VNC_LOG_DIR="$HOME/.vnc"
LOG_FILE="$VNC_LOG_DIR/browser.log"
MAX_LOG_SIZE=$((100 * 1024 * 1024))  # 100MB

# 清理所有带时间戳的旧日志文件（防止无限增长）
find "$VNC_LOG_DIR" -name "browser.log.*" -type f -mtime +1 -delete 2>/dev/null || true

# 如果日志文件存在且超过大小限制，进行轮转
if [ -f "$LOG_FILE" ] && [ $(stat -f%z "$LOG_FILE" 2>/dev/null || stat -c%s "$LOG_FILE" 2>/dev/null) -gt $MAX_LOG_SIZE ]; then
    echo "📝 [日志] 日志文件超过 100MB，执行轮转..."
    TIMESTAMP=$(date +%Y%m%d_%H%M%S)
    mv "$LOG_FILE" "$LOG_FILE.$TIMESTAMP"
    # 保留最近 5 个日志文件
    ls -t "$LOG_FILE".* 2>/dev/null | tail -n +6 | xargs rm -f 2>/dev/null || true
    echo "📝 [日志] 日志轮转完成"
fi

# 启动浏览器
if command -v google-chrome &> /dev/null; then
    echo "使用 Google Chrome 启动..."
    
    # 根据环境变量决定全屏模式
    if [ "${ALLOW_EXIT_FULLSCREEN}" = "true" ] || [ "${ALLOW_EXIT_FULLSCREEN}" = "1" ]; then
        echo "🖥️ [浏览器] 启动模式：允许退出全屏（--start-fullscreen）"
        FULLSCREEN_MODE="--start-fullscreen"
    else
        echo "🖥️ [浏览器] 启动模式：锁定全屏（--kiosk，无法退出）"
        FULLSCREEN_MODE="--kiosk"
    fi
    
    google-chrome \
        $FULLSCREEN_MODE \
        --no-sandbox \
        --noerrdialogs \
        --disable-dev-shm-usage \
        --disable-software-rasterizer \
        --disable-background-timer-throttling \
        --disable-backgrounding-occluded-windows \
        --disable-renderer-backgrounding \
        --disable-breakpad \
        --disable-features=TranslateUI,BlinkGenPropertyTrees,VizDisplayCompositor,CommandLineOnNonOwnedDesktop,OutOfBlinkCors \
        --disable-ipc-flooding-protection \
        --site-per-process \
        --disable-features=IsolateOrigins,site-per-process \
        --disk-cache-size=536870912 \
        --media-cache-size=104857600 \
        --max-untiled-layer-size=33554432 \
        --log-level=FATAL \
        --disable-logging \
        --enable-logging=stderr \
        --v=0 \
        --enable-accelerated-jpeg-decoding \
        --enable-accelerated-mjpeg-decode \
        --enable-accelerated-video-decode \
        --enable-gpu-rasterization \
        --enable-accelerated-2d-canvas \
        --enable-accelerated-video \
        --enable-oop-rasterization \
        --enable-gpu-compositing \
        --enable-zero-copy \
        --enable-native-gpu-memory-buffers \
        --disable-gpu-process-crash-limit \
        --disable-gpu-driver-bug-workarounds \
        --disable-gpu-process-crash-limit \
        --disable-gpu-vsync \
        --force-gpu-rasterization \
        --disable-software-rasterizer \
        --use-gl=angle \
        --use-angle=gl \
        --use-cmd-decoder=passthrough \
        $GPU_PARAMS \
        --no-first-run \
        --no-default-browser-check \
        --disable-infobars \
        --disable-session-crashed-bubble \
        --disable-save-password-bubble \
        --disable-translate \
        --disable-popup-blocking \
        --disable-component-update \
        --disable-background-networking \
        --disable-client-side-phishing-detection \
        --disable-sync \
        --disable-default-apps \
        --metrics-recording-only \
        --no-report-upload \
        "$BROWSER_URL" > "$HOME/.vnc/browser.log" 2>&1 &
else
    echo "⚠️ [浏览器] 未找到可用的浏览器"
    echo "未找到可用的浏览器（firefox/chromium）" > "$HOME/.vnc/browser.log"
fi

# 等待浏览器启动
sleep 2  # 等待浏览器启动（优化：3秒→2秒）

# ===================== GPU使用情况验证 =====================
if [ "$GPU_TYPE" != "software" ]; then
    echo "🔍 [GPU监控] 浏览器GPU使用情况验证..."
    # pgrep 不需要等待，浏览器已经启动
    
    # 检查浏览器进程是否在使用GPU
    if pgrep -f "google-chrome\|chromium" > /dev/null; then
        echo "✅ [GPU监控] 浏览器进程运行正常"
        
        # NVIDIA GPU使用情况
        if [ "$GPU_TYPE" = "nvidia" ] && command -v nvidia-smi &> /dev/null; then
            echo "📊 [GPU监控] NVIDIA GPU内存使用情况："
            nvidia-smi --query-gpu=memory.used,memory.total --format=csv,noheader 2>/dev/null || echo "⚠️ 无法获取GPU内存信息"
        fi
    else
        echo "⚠️ [GPU监控] 浏览器进程未检测到"
    fi
fi

 # 动态VNC性能调整函数
adjust_vnc_performance() {
    local mode="$1"
    local x11vnc_pid=$(pgrep -f x11vnc)
    
    if [ -z "$x11vnc_pid" ]; then
        echo "❌ [VNC] 未找到运行中的VNC服务"
        return 1
    fi
    
    case "$mode" in
        "high")
            echo "🚀 [VNC] 切换到高性能模式 (100 FPS理论)"
            x11vnc -R wait:10 -R defer:5 -R setdefer:-2
            ;;
        "balanced")
            echo "⚖️ [VNC] 切换到平衡模式 (62.5 FPS理论)"
            x11vnc -R wait:16 -R defer:10 -R setdefer:1
            ;;
        "eco")
            echo "🍃 [VNC] 切换到节能模式 (30 FPS理论)"
            x11vnc -R wait:33 -R defer:20 -R setdefer:0
            ;;
        *)
            echo "❌ [VNC] 未知模式: $mode，可用模式: high, balanced, eco"
            return 1
            ;;
    esac
    
    echo "✅ [VNC] 性能调整完成，模式: $mode"
    echo "[$(date)] VNC性能调整: mode=$mode" >> "$HOME/.vnc/vnc_performance.log"
}

# 创建VNC性能调整快捷命令
echo "alias vnc-high='docker exec \$(docker ps -q --filter \"name=browser\") /bin/bash -c \"source /home/vncuser/.bashrc && adjust_vnc_performance high\"'" >> /home/vncuser/.bashrc
echo "alias vnc-balanced='docker exec \$(docker ps -q --filter \"name=browser\") /bin/bash -c \"source /home/vncuser/.bashrc && adjust_vnc_performance balanced\"'" >> /home/vncuser/.bashrc
echo "alias vnc-eco='docker exec \$(docker ps -q --filter \"name=browser\") /bin/bash -c \"source /home/vncuser/.bashrc && adjust_vnc_performance eco\"'" >> /home/vncuser/.bashrc

# 导出函数供后续使用
export -f adjust_vnc_performance

# ===================== 最终提示 & 保持容器运行 =====================
echo -e "\n=================================================="
echo "✅ 容器启动成功！"
echo "📌 GPU模式：$GPU_TYPE"
echo "📌 屏幕分辨率：${SCREEN_WIDTH}x${SCREEN_HEIGHT}x${SCREEN_DEPTH}"
if [ "${ALLOW_EXIT_FULLSCREEN}" = "true" ] || [ "${ALLOW_EXIT_FULLSCREEN}" = "1" ]; then
    echo "📌 全屏模式：允许退出（可通过 F11 退出全屏）"
else
    echo "📌 全屏模式：锁定全屏（Kiosk 模式，无法退出）"
fi
echo "📌 浏览器地址：$BROWSER_URL"
echo "📌 VNC连接信息："
echo "  地址：你的主机IP:$VNC_PORT"
echo "  密码：$VNC_PASSWORD"
echo "⚡ [VNC] 性能调整命令：vnc-high, vnc-balanced, vnc-eco"
echo "   - 性能日志: $HOME/.vnc/vnc_performance.log"
echo ""
echo "🔧 GPU验证方法："
echo "1. 在浏览器中访问: chrome://gpu/"
echo "2. 查看Canvas和WebGL是否显示'Hardware accelerated'"
echo "3. 访问: chrome://processes/ 检查GPU进程"
echo "4. 查看日志: tail -f ~/.vnc/browser.log"
echo "=================================================="

# 启动定期清理任务（后台运行）
cleanup_task() {
    while true; do
        sleep 3600  # 每小时清理一次
        if [ -f "$HOME/log-rotation.sh" ]; then
            bash "$HOME/log-rotation.sh"
        fi
    done
}

cleanup_task &

# 保持容器前台运行（核心：防止容器退出）
wait $XVFB_PID