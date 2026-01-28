#!/bin/bash

echo "=== GPU硬件加速验证测试 ==="
echo "测试时间: $(date)"
echo ""

echo "1. 容器GPU检测状态:"
docker exec browser-vnc-test bash -c "echo 'GPU模式检测结果:' && if [ -c /dev/nvidia0 ]; then echo '✅ NVIDIA GPU设备可用'; else echo '❌ NVIDIA GPU设备不可用'; fi"

echo ""
echo "2. GPU进程状态:"
docker exec browser-vnc-test bash -c "ps aux | grep '\-\-type=gpu-process' | grep -v grep || echo '❌ 未找到GPU进程'"

echo ""
echo "3. 浏览器GPU参数验证:"
docker exec browser-vnc-test bash -c "ps aux | grep 'google-chrome' | head -1 | grep -o '\-\-enable-gpu' && echo '✅ GPU参数已启用' || echo '❌ GPU参数未启用'"

echo ""
echo "4. 宿主机GPU内存使用:"
nvidia-smi --query-gpu=memory.used,memory.total,utilization.gpu --format=csv,noheader,nounits | while read line; do
    echo "GPU内存使用: $line MiB"
done

echo ""
echo "5. OpenGL支持验证:"
docker exec browser-vnc-test bash -c "if command -v glxinfo >/dev/null 2>&1; then glxinfo -display :1 2>/dev/null | grep 'direct rendering' || echo '无法获取OpenGL信息'; else echo 'glxinfo工具不可用'; fi"

echo ""
echo "6. 测试建议:"
echo "   - 连接VNC: localhost:5901 (密码: vncpass123)"
echo "   - 在浏览器中访问: chrome://gpu/"
echo "   - 查看Canvas和WebGL是否显示'Hardware accelerated'"
echo "   - 访问: chrome://processes/ 检查GPU进程"

echo ""
echo "=== 验证完成 ==="