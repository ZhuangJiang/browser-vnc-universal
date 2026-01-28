#!/bin/bash

# VNC性能测试脚本
echo "🚀 VNC性能测试开始..."
echo "=================================="

# 检查VNC服务状态
echo "📊 1. VNC服务状态检查"
if pgrep -f x11vnc > /dev/null; then
    VNC_PID=$(pgrep -f x11vnc)
    echo "   ✅ VNC服务运行正常，PID: $VNC_PID"
    
    # 获取进程详细信息
    VNC_CMDLINE=$(ps -p $VNC_PID -o args=)
    echo "   📋 启动参数: $VNC_CMDLINE"
    
    # 检查优化参数
    if echo "$VNC_CMDLINE" | grep -q "wait 16"; then
        echo "   ⚡ 优化参数: wait=16ms (理论62.5 FPS)"
    else
        echo "   ⚠️  未检测到优化参数"
    fi
    
    if echo "$VNC_CMDLINE" | grep -q "threads"; then
        echo "   🧵 多线程模式: 已启用"
    fi
    
    if echo "$VNC_CMDLINE" | grep -q "defer 10"; then
        echo "   ⏱️  延迟优化: defer=10ms"
    fi
else
    echo "   ❌ VNC服务未运行"
    exit 1
fi

echo ""

# 检查网络连接
echo "🌐 2. 网络连接状态"
CONNECTIONS=$(netstat -an 2>/dev/null | grep ":5901.*ESTABLISHED" | wc -l)
echo "   📱 当前连接数: $CONNECTIONS"

if [ $CONNECTIONS -gt 0 ]; then
    echo "   🔗 活跃连接:"
    netstat -an 2>/dev/null | grep ":5901.*ESTABLISHED" | while read line; do
        echo "      $line"
    done
else
    echo "   💭 等待客户端连接..."
fi

echo ""

# 性能参数验证
echo "⚙️  3. 性能参数验证"
echo "   📈 理论帧率计算:"
if echo "$VNC_CMDLINE" | grep -q "wait 16"; then
    echo "      轮询间隔: 16ms = 62.5 FPS"
elif echo "$VNC_CMDLINE" | grep -q "wait 10"; then
    echo "      轮询间隔: 10ms = 100 FPS (高性能)"
elif echo "$VNC_CMDLINE" | grep -q "wait 33"; then
    echo "      轮询间隔: 33ms = 30 FPS (节能)"
else
    echo "      默认间隔: 20ms = 50 FPS"
fi

if echo "$VNC_CMDLINE" | grep -q "defer 10"; then
    echo "      更新延迟: 10ms (快速响应)"
elif echo "$VNC_CMDLINE" | grep -q "defer 5"; then
    echo "      更新延迟: 5ms (极速响应)"
elif echo "$VNC_CMDLINE" | grep -q "defer 20"; then
    echo "      更新延迟: 20ms (标准响应)"
fi

echo ""

# 资源使用情况
echo "💻 4. 资源使用情况"
VNC_CPU=$(ps -p $VNC_PID -o %cpu=)
VNC_MEM=$(ps -p $VNC_PID -o %mem=)
VNC_RSS=$(ps -p $VNC_PID -o rss=)

echo "   🔥 CPU使用率: ${VNC_CPU}%"
echo "   💾 内存使用率: ${VNC_MEM}%"
echo "   📊 物理内存: $((VNC_RSS / 1024))MB"

echo ""

# 帧缓冲性能
echo "🖼️  5. 帧缓冲性能"
if [ -f "$HOME/.vnc/x11vnc.log" ]; then
    FB_RATE=$(grep "fb read rate" "$HOME/.vnc/x11vnc.log" | tail -1)
    if [ -n "$FB_RATE" ]; then
        echo "   📊 $FB_RATE"
    else
        echo "   ⚠️  帧缓冲速率信息未找到"
    fi
else
    echo "   ❌ VNC日志文件不存在"
fi

echo ""

# 测试建议
echo "💡 6. 优化建议"
if [ $CONNECTIONS -eq 0 ]; then
    echo "   🔗 建议连接VNC客户端进行实际测试"
    echo "   📱 连接地址: $(hostname -I | awk '{print $1}'):5901"
fi

if [ "${VNC_CPU%.*}" -lt 5 ]; then
    echo "   ⚡ CPU使用率较低，可考虑更激进的优化参数"
elif [ "${VNC_CPU%.*}" -gt 20 ]; then
    echo "   🌡️  CPU使用率较高，建议降低优化级别"
fi

echo "=================================="
echo "✅ VNC性能测试完成"

# 记录测试结果
echo "[$(date)] VNC性能测试: CPU=${VNC_CPU}%, MEM=${VNC_MEM}%, CONN=${CONNECTIONS}" >> "$HOME/.vnc/vnc_performance_test.log"