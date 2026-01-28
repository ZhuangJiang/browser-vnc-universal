#!/bin/bash
# 日志轮转和清理脚本 - 防止容器磁盘空间无限增长

LOG_DIR="$HOME/.vnc"
CACHE_DIR="$HOME/.cache"
CONFIG_DIR="$HOME/.config"
MAX_LOG_SIZE="10485760"  # 10MB
MAX_CACHE_SIZE="536870912"  # 512MB

echo "🧹 [清理] 开始日志轮转和缓存清理..."

# 0. 清理所有带时间戳的旧日志文件（防止无限增长）
echo "🗑️  [日志] 清理带时间戳的旧日志文件..."
find "$LOG_DIR" -name "browser.log.*" -type f -mtime +1 -delete 2>/dev/null
find "$LOG_DIR" -name "*.log.*" -type f -mtime +7 -delete 2>/dev/null

# 1. 轮转VNC日志
if [ -f "$LOG_DIR/browser.log" ]; then
    CURRENT_SIZE=$(stat -f%z "$LOG_DIR/browser.log" 2>/dev/null || stat -c%s "$LOG_DIR/browser.log" 2>/dev/null || echo 0)
    if [ "$CURRENT_SIZE" -gt "$MAX_LOG_SIZE" ]; then
        echo "🔄 [日志] 轮转browser.log (${CURRENT_SIZE} bytes > ${MAX_LOG_SIZE} bytes)"
        mv "$LOG_DIR/browser.log" "$LOG_DIR/browser.log.$(date +%Y%m%d_%H%M%S)"
        # 只保留最近3个日志文件
        ls -t "$LOG_DIR/browser.log."* 2>/dev/null | tail -n +4 | xargs rm -f
    fi
fi

# 2. 轮转x11vnc日志
if [ -f "$LOG_DIR/x11vnc.log" ]; then
    CURRENT_SIZE=$(stat -f%z "$LOG_DIR/x11vnc.log" 2>/dev/null || stat -c%s "$LOG_DIR/x11vnc.log" 2>/dev/null || echo 0)
    if [ "$CURRENT_SIZE" -gt "$MAX_LOG_SIZE" ]; then
        echo "🔄 [日志] 轮转x11vnc.log"
        > "$LOG_DIR/x11vnc.log"  # 清空文件
    fi
fi

# 3. 清理Chrome缓存（如果超过限制）
if [ -d "$CACHE_DIR/google-chrome" ]; then
    CACHE_SIZE=$(du -sb "$CACHE_DIR/google-chrome" 2>/dev/null | cut -f1 || echo 0)
    if [ "$CACHE_SIZE" -gt "$MAX_CACHE_SIZE" ]; then
        echo "🗑️  [缓存] 清理Chrome缓存 (${CACHE_SIZE} bytes > ${MAX_CACHE_SIZE} bytes)"
        # 删除最大的缓存文件
        find "$CACHE_DIR/google-chrome" -name "*" -type f -size +1M -delete 2>/dev/null
        # 清理Cache目录
        rm -rf "$CACHE_DIR/google-chrome/Default/Cache/"* 2>/dev/null
        rm -rf "$CACHE_DIR/google-chrome/Default/Code Cache/"* 2>/dev/null
    fi
fi

# 4. 清理临时文件
find /tmp -name "chrome_*" -mtime +1 -delete 2>/dev/null
find /tmp -name "*.tmp" -mtime +1 -delete 2>/dev/null

# 5. 清理旧的崩溃报告
find "$CONFIG_DIR/google-chrome/Crash Reports" -name "*.dmp" -mtime +7 -delete 2>/dev/null

# 6. 显示当前使用情况
echo "📊 [状态] 当前磁盘使用情况："
echo "   - VNC日志: $(du -sh "$LOG_DIR" 2>/dev/null | cut -f1)"
echo "   - 缓存目录: $(du -sh "$CACHE_DIR" 2>/dev/null | cut -f1)"
echo "   - 配置目录: $(du -sh "$CONFIG_DIR" 2>/dev/null | cut -f1)"

echo "✅ [清理] 日志轮转和缓存清理完成"