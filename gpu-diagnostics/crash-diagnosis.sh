#!/bin/bash

echo "=== 浏览器崩溃问题诊断报告 ==="
echo "时间: $(date)"
echo ""

echo "🔍 崩溃根本原因:"
echo "1. Vulkan扩展不支持: VK_KHR_xcb_surface"
echo "2. EGL初始化失败: EGL_NOT_INITIALIZED" 
echo "3. ANGLE Display初始化错误: Internal Vulkan error (-7)"
echo "4. GPU进程反复崩溃重启"
echo ""

echo "📊 当前状态:"
docker exec browser-vnc-stable bash -c "ps aux | grep chrome | grep -v grep | wc -l && echo '个Chrome进程运行中'"
docker exec browser-vnc-stable bash -c "ps aux | grep 'gpu-process' | grep -v grep | wc -l && echo '个GPU进程运行中'"
echo ""

echo "💡 解决方案:"
echo "方案1: 禁用所有硬件加速（最稳定）"
echo "方案2: 仅使用SwiftShader 2D加速"
echo "方案3: 完全软件渲染（最兼容）"
echo ""

echo "🚀 推荐操作:"
echo "1. 立即测试当前VNC连接: localhost:5901"
echo "2. 如果浏览器崩溃，将启用完全软件渲染模式"
echo "3. 软件渲染模式虽然性能较低，但绝对稳定"
echo ""

echo "🎯 预期结果:"
echo "- 浏览器不再崩溃"
echo "- 可以正常访问网页"
echo "- WebGL可能不可用，但大部分功能正常"
echo "- 视频播放正常（软件解码）"