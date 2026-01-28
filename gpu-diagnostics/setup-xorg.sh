#!/bin/bash

# 创建一个简单的Xorg配置文件用于GPU硬件加速
cat > /tmp/xorg-nvidia.conf << 'EOF'
Section "Device"
    Identifier "NVIDIA GPU"
    Driver "nvidia"
    BusID "PCI:1:0:0"
    Option "UseDisplayDevice" "none"
    Option "ConnectedMonitor" "DFP"
EndSection

Section "Screen"
    Identifier "Screen0"
    Device "NVIDIA GPU"
    DefaultDepth 24
    SubSection "Display"
        Depth 24
        Modes "1920x1080"
    EndSubSection
EndSection

Section "ServerLayout"
    Identifier "Layout0"
    Screen "Screen0"
EndSection
EOF

echo "Xorg配置已创建: /tmp/xorg-nvidia.conf"