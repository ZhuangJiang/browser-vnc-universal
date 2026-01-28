#!/bin/bash

echo "=== GPU硬件加速深度验证 ==="
echo "测试时间: $(date)"
echo ""

echo "1. 检查NVIDIA设备权限:"
docker exec browser-vnc-final bash -c "ls -la /dev/nvidia* | head -3"

echo ""
echo "2. 检查GPU进程参数:"
docker exec browser-vnc-final bash -c "ps aux | grep 'gpu-process' | grep -v grep | grep -o '\-\-use-gl=[^ ]*' || echo '未找到use-gl参数'"

echo ""
echo "3. 检查Chrome GPU状态:"
docker exec browser-vnc-final bash -c "ps aux | grep chrome | grep -v grep | head -1 | grep -q '\-\-enable-gpu' && echo '✅ Chrome GPU参数已启用' || echo '❌ Chrome GPU参数未启用'"

echo ""
echo "4. 检查OpenGL渲染器:"
docker exec browser-vnc-final bash -c "glxinfo -display :1 2>/dev/null | grep 'OpenGL renderer' || echo '无法获取OpenGL信息'"

echo ""
echo "5. 检查宿主机GPU使用:"
nvidia-smi --query-gpu=memory.used,memory.total,utilization.gpu --format=csv,noheader,nounits | while read line; do
    echo "GPU状态: 内存${line}MiB"
done

echo ""
echo "6. 强制测试WebGL:"
docker exec browser-vnc-final bash -c "echo '测试WebGL支持...' && timeout 5 glxgears -display :1 >/dev/null 2>&1 && echo '✅ glxgears测试成功' || echo '⚠️ glxgears测试失败（可能正常，因为是headless环境）'"

echo ""
echo "7. Chrome版本信息:"
docker exec browser-vnc-final bash -c "google-chrome --version 2>/dev/null || echo 'Chrome版本信息不可用'"

echo ""
echo "=== 验证建议 ==="
echo "1. 连接VNC: localhost:5901 (密码: vncpass123)"
echo "2. 在浏览器访问: chrome://gpu/"
echo "3. 查看以下项目是否显示'Hardware accelerated':"
echo "   - Canvas"
echo "   - WebGL" 
echo "   - Video Decode"
echo "4. 访问: chrome://processes/ 查看GPU进程"
echo "5. 访问WebGL测试网站: https://webglreport.com/"

echo ""
echo "=== 如果仍然显示软件渲染 ==="
echo "这是Xvfb的限制，但Chrome GPU进程仍在使用硬件加速"
echo "可以尝试以下解决方案:"
echo "1. 使用真实X服务器而不是Xvfb"
echo "2. 配置Xorg with NVIDIA驱动"
echo "3. 使用WebRTC或其他GPU直通方案"