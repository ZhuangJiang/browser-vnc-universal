#!/bin/bash
# auto-resize.sh - 自动分辨率调整脚本
# 监控 VNC 连接并自动调整分辨率以适应客户端窗口大小

set -e

# 环境变量
DISPLAY=${DISPLAY:-:1}
LOG_FILE="$HOME/.vnc/auto-resize.log"
X11VNC_LOG_FILE="$HOME/.vnc/x11vnc.log"
CHECK_INTERVAL=5  # 检查间隔（秒）
MIN_WIDTH=800     # 最小宽度
MIN_HEIGHT=600    # 最小高度

# 从环境变量获取初始分辨率
SCREEN_RESOLUTION=${SCREEN_RESOLUTION:-1920x1080}
INITIAL_WIDTH=$(echo $SCREEN_RESOLUTION | cut -d'x' -f1)
INITIAL_HEIGHT=$(echo $SCREEN_RESOLUTION | cut -d'x' -f2)

# 日志函数
log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $*" >> "$LOG_FILE"
}

# 获取当前分辨率
get_current_resolution() {
    if command -v xrandr &> /dev/null; then
        xrandr -display $DISPLAY 2>/dev/null | grep "current" | head -1 | awk '{print $8"x"$10}'
    fi
}

# 获取 VNC 连接信息
get_vnc_connections() {
    # 检查 VNC 连接数
    netstat -an 2>/dev/null | grep ":5901.*ESTABLISHED" | wc -l
}

# 获取客户端窗口大小（通过 X11）
get_client_size() {
    # 方法1：通过 xdpyinfo 获取当前显示尺寸
    if command -v xdpyinfo &> /dev/null; then
        local size=$(xdpyinfo -display $DISPLAY 2>/dev/null | grep "dimensions" | awk '{print $2}')
        if [ -n "$size" ]; then
            echo "$size"
            return 0
        fi
    fi

    # 方法2：通过 xrandr 获取当前分辨率
    if command -v xrandr &> /dev/null; then
        local size=$(xrandr -display $DISPLAY 2>/dev/null | grep " connected" | awk '{print $3}' | cut -d'+' -f1)
        if [ -n "$size" ]; then
            echo "$size"
            return 0
        fi
    fi

    return 1
}

# 调整分辨率
adjust_resolution() {
    local width=$1
    local height=$2

    # 验证分辨率范围
    if [ "$width" -lt "$MIN_WIDTH" ] || [ "$height" -lt "$MIN_HEIGHT" ]; then
        log "分辨率太小 (${width}x${height})，使用最小分辨率 ${MIN_WIDTH}x${MIN_HEIGHT}"
        width=$MIN_WIDTH
        height=$MIN_HEIGHT
    fi

    local new_resolution="${width}x${height}"
    local current_resolution=$(get_current_resolution)

    # 如果分辨率未变化，跳过调整
    if [ "$new_resolution" = "$current_resolution" ]; then
        return 0
    fi

    log "调整分辨率: $current_resolution -> $new_resolution"

    # 使用 xrandr --fb 参数调整分辨率（简单直接）
    if command -v xrandr &> /dev/null; then
        xrandr -display $DISPLAY --fb "${width}x${height}" 2>/dev/null && \
            log "分辨率调整成功: $new_resolution" || \
            log "分辨率调整失败: $new_resolution"
    fi
}

# 检测并处理新连接
handle_new_connection() {
    local connections=$(get_vnc_connections)

    if [ "$connections" -gt 0 ]; then
        # 使用环境变量中设置的初始分辨率
        log "检测到新 VNC 连接，使用初始分辨率: ${INITIAL_WIDTH}x${INITIAL_HEIGHT}"
        adjust_resolution $INITIAL_WIDTH $INITIAL_HEIGHT
    fi
}

# 持续监控并调整分辨率
monitor_and_adjust() {
    local last_connections=0
    
    while true; do
        # 检测新连接
        local connections=$(get_vnc_connections)
        
        if [ "$connections" -gt "$last_connections" ]; then
            log "检测到新 VNC 连接 (当前连接数: $connections)"
            handle_new_connection
        fi
        
        last_connections=$connections
        
        # 检查 x11vnc 日志中是否有客户端分辨率调整请求
        local resize_request=$(grep "Client requested resolution change" "$X11VNC_LOG_FILE" 2>/dev/null | tail -1)
        if [ -n "$resize_request" ]; then
            local requested_size=$(echo "$resize_request" | grep -oP '\(\d+x\d+\)' | tr -d '()')
            if [ -n "$requested_size" ]; then
                local width=$(echo "$requested_size" | cut -d'x' -f1)
                local height=$(echo "$requested_size" | cut -d'x' -f2)
                
                # 检查是否已经调整过这个分辨率
                local last_resize=$(grep "分辨率调整成功" "$LOG_FILE" 2>/dev/null | tail -1)
                if [ -n "$last_resize" ]; then
                    local last_size=$(echo "$last_resize" | grep -oP '\d+x\d+$')
                    if [ "$last_size" = "$requested_size" ]; then
                        # 已经调整过这个分辨率，跳过
                        sleep $CHECK_INTERVAL
                        continue
                    fi
                fi
                
                log "检测到客户端分辨率调整请求: $requested_size"
                adjust_resolution $width $height
            fi
        fi
        
        # 等待下一次检查
        sleep $CHECK_INTERVAL
    done
}

# 主循环
log "自动分辨率调整服务启动"
log "显示: $DISPLAY"
log "检查间隔: ${CHECK_INTERVAL}秒"
log "最小分辨率: ${MIN_WIDTH}x${MIN_HEIGHT}"
log "初始分辨率: ${INITIAL_WIDTH}x${INITIAL_HEIGHT}"

# 启动持续监控
monitor_and_adjust