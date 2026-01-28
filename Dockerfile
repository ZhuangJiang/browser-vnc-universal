# 基础镜像：Ubuntu 22.04（jammy，兼容性最稳定）
FROM ubuntu:22.04

# 第一步：替换国内阿里云22.04源（避开官方源同步问题）
RUN sed -i.bak 's/archive.ubuntu.com/mirrors.aliyun.com/g' /etc/apt/sources.list && \
    sed -i 's/security.ubuntu.com/mirrors.aliyun.com/g' /etc/apt/sources.list && \
    # 强制使用阿里云22.04源（jammy是22.04代号）
    echo "deb [trusted=yes] http://mirrors.aliyun.com/ubuntu/ jammy main restricted universe multiverse" > /etc/apt/sources.list && \
    echo "deb [trusted=yes] http://mirrors.aliyun.com/ubuntu/ jammy-updates main restricted universe multiverse" >> /etc/apt/sources.list && \
    echo "deb [trusted=yes] http://mirrors.aliyun.com/ubuntu/ jammy-backports main restricted universe multiverse" >> /etc/apt/sources.list && \
    echo "deb [trusted=yes] http://mirrors.aliyun.com/ubuntu/ jammy-security main restricted universe multiverse" >> /etc/apt/sources.list

# 第二步：更新源+修复依赖（国内源，无同步问题）
RUN apt update -o Acquire::CompressionTypes::Order::=gz && \
    apt upgrade -y --fix-missing && \
    apt install -y --fix-missing apt-utils

# 第三步：安装通用依赖（22.04原生包名，无兼容问题）
RUN apt update -o Acquire::CompressionTypes::Order::=gz && \
    apt install -y --no-install-recommends \
    # 桌面+VNC核心（强制安装tigervnc-common/tigervnc-tools，确保vncpasswd存在）
    xorg x11vnc tigervnc-common tigervnc-tools xvfb \
    # Xorg服务器核心
    xserver-xorg-core xserver-xorg-video-fbdev \
    # 最小化窗口管理器
    openbox \
    # 系统工具（添加dbus-x11以提供dbus-launch命令，x11-xserver-utils提供xrandr用于运行时修改分辨率）
    procps xauth net-tools sudo curl wget dbus dbus-x11 pciutils x11-xserver-utils \
    # Python和websockify（WebSocket代理）
    python3 python3-pip \
    # 22.04原生Mesa GPU依赖（AMD通用）
    mesa-utils libgl1-mesa-glx libgl1-mesa-dri libegl1-mesa \
    # AMD GPU依赖（22.04兼容）
    libdrm-amdgpu1 libdrm2 mesa-vulkan-drivers \
    # 额外的OpenGL和GPU支持库（依赖Docker GPU运行时）
    libglu1-mesa libglx-mesa0 libgles2-mesa libvulkan1 \
    # Xorg相关库
    libx11-6 libxext6 libxrandr2 libxrender1 libxtst6 libxi6 \
    # SwiftShader和软渲染支持
    libosmesa6 libosmesa6-dev \
    # 中文字体支持
    fonts-wqy-zenhei fonts-wqy-microhei fonts-noto-cjk fonts-noto-cjk-extra \
    # 安装websockify
    && pip3 install websockify \
    # 清理缓存
    && apt autoremove -y && apt clean && rm -rf /var/lib/apt/lists/*

# 第四步：下载并安装独立Chromium（避免snap依赖）
RUN apt update && apt install -y --no-install-recommends \
    wget unzip libglib2.0-0 libnss3 libatk1.0-0 libatk-bridge2.0-0 \
    libcups2 libdrm2 libxkbcommon0 libxcomposite1 libxdamage1 \
    libxfixes3 libxrandr2 libgbm1 libasound2 

ADD ./google-chrome-stable_current_amd64.deb .

RUN apt install -y ./google-chrome-stable_current_amd64.deb \
    && rm google-chrome-stable_current_amd64.deb \
    && apt autoremove -y && apt clean && rm -rf /var/lib/apt/lists/*

# 创建vncuser并授权（添加sudo权限用于修复X11权限）
RUN useradd -m -s /bin/bash vncuser && \
    echo "vncuser:vncpass123" | chpasswd && \
    usermod -aG sudo vncuser && \
    echo "vncuser ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers && \
    echo "openbox" > /home/vncuser/.xsession && \
    chown -R vncuser:vncuser /home/vncuser

# 复制启动脚本（核心：自动检测GPU+软件渲染兜底）
COPY entrypoint.sh /home/vncuser/entrypoint.sh
COPY log-rotation.sh /home/vncuser/log-rotation.sh
COPY auto-resize.sh /home/vncuser/auto-resize.sh
COPY ws_file_server.py /home/vncuser/ws_file_server.py
RUN chmod +x /home/vncuser/entrypoint.sh /home/vncuser/log-rotation.sh /home/vncuser/auto-resize.sh /home/vncuser/ws_file_server.py && \
    sed -i 's/\r$//' /home/vncuser/entrypoint.sh && \
    sed -i 's/\r$//' /home/vncuser/log-rotation.sh && \
    sed -i 's/\r$//' /home/vncuser/auto-resize.sh && \
    sed -i 's/\r$//' /home/vncuser/ws_file_server.py && \
    iconv -f GBK -t UTF-8 -c /home/vncuser/ws_file_server.py -o /home/vncuser/ws_file_server_utf8.py 2>/dev/null || cp /home/vncuser/ws_file_server.py /home/vncuser/ws_file_server_utf8.py && \
    mv /home/vncuser/ws_file_server_utf8.py /home/vncuser/ws_file_server.py && \
    pip3 install websockets aiofiles

# 切换用户+暴露端口
USER vncuser
WORKDIR /home/vncuser
EXPOSE 5901 6091 8761

# 通用ENTRYPOINT
ENTRYPOINT ["/home/vncuser/entrypoint.sh"]