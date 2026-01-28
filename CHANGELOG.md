# 更新日志 (CHANGELOG)

本文档记录了 Browser VNC Universal 项目的所有重要变更。

格式基于 [Keep a Changelog](https://keepachangelog.com/zh-CN/1.0.0/)，
版本号遵循 [语义化版本](https://semver.org/lang/zh-CN/)。

## [Unreleased]

---

## [14.0.0] - 2026-01-27

### 新增 (Added)
- ✅ 新增文件传输 WebSocket 服务（ws_file_server.py），支持通过 WebSocket 上传和下载文件
- ✅ 新增 8761 端口用于文件传输 WebSocket 服务
- ✅ 新增 websockets Python 模块依赖，支持 WebSocket 文件传输
- ✅ 容器启动时自动启动文件传输 WebSocket 服务
- ✅ 文件传输服务日志输出到 `/home/vncuser/.vnc/ws_file_server.log`

### 优化 (Changed)
- ✅ 优化 Dockerfile 构建流程，移除无效的构建时启动命令
- ✅ 优化 entrypoint.sh 启动流程，集成文件传输服务启动逻辑
- ✅ 升级镜像版本到 v14
- ✅ 更新所有文档中的版本引用为 v14

### 修复 (Fixed)
- ✅ 修复 ws_file_server.py 文件编码问题（GBK -> UTF-8），解决 Python 语法错误
- ✅ 修复文件传输服务未在容器启动时自动启动的问题
- ✅ 修复 8761 端口连接失败的问题

### 文档 (Documentation)
- ✅ README.md：添加文件传输服务说明
- ✅ README.md：添加 8761 端口说明
- ✅ README.md：更新版本号到 v14
- ✅ CHANGELOG.md：添加 v14 版本记录

---

## [13.0.0] - 2026-01-27

### 新增 (Added)
- ✅ 新增自动分辨率调整服务（auto-resize.sh），支持动态适应客户端窗口大小
- ✅ 新增动态虚拟屏幕大小计算，基于 SCREEN_RESOLUTION 的 4 倍，保持长宽比一致
- ✅ 新增初始分辨率自动设置，确保初始分辨率与 SCREEN_RESOLUTION 一致
- ✅ 新增每 5 秒自动检测分辨率变化机制，实现无感同步
- ✅ 新增 noVNC 客户端配置支持（ClientRemote.vue），启用会话调整和拉伸填充模式
- ✅ 新增 xrandr 动态分辨率调整支持，支持运行时修改分辨率

### 优化 (Changed)
- ✅ 修改 x11vnc 启动参数，添加 -xrandr、-modtweak、-nowf、-nowcr 支持动态分辨率调整
- ✅ 修改 Xorg 配置，将虚拟屏幕大小从固定 8192x8192 改为动态计算
- ✅ 修改 auto-resize.sh，从环境变量 SCREEN_RESOLUTION 读取初始分辨率
- ✅ 修改 auto-resize.sh，实现持续监控机制（每 5 秒检测一次）
- ✅ 修改 entrypoint.sh，在 Xorg 启动后立即设置初始分辨率
- ✅ 优化 VNC 分辨率调整逻辑，确保长宽比与 SCREEN_RESOLUTION 一致
- ✅ 优化 noVNC 显示模式，使用拉伸填充完全适应浏览器窗口
- ✅ 升级镜像版本到 v13

### 修复 (Fixed)
- ✅ 修复 x11vnc "resize prohibited" 问题，移除冲突的 -threads 和 -noxdamage 参数
- ✅ 修复 auto-resize.sh 中 last_connections 变量未初始化导致的错误
- ✅ 修复 auto-resize.sh 双循环问题，主循环调用 monitor_and_adjust() 函数
- ✅ 修复 get_current_resolution() 函数无法正确获取当前分辨率的问题
- ✅ 修复虚拟屏幕大小固定为 8192x8192 导致长宽比不一致的问题
- ✅ 修复初次分辨率没有使用 SCREEN_RESOLUTION 参数的问题

### 文档 (Documentation)
- ✅ IFLOW.md：添加自动分辨率调整功能说明
- ✅ IFLOW.md：添加 noVNC 客户端配置说明
- ✅ IFLOW.md：添加动态虚拟屏幕大小计算说明
- ✅ CHANGELOG.md：添加 v13 版本记录

---

## [12.0.0] - 2026-01-26

### 新增 (Added)
- ✅ 新增 xrandr 工具支持，允许运行时动态修改分辨率
- ✅ 安装 x11-server-utils 包，提供完整的 X11 工具集
- ✅ 支持 Xorg 模式下容器运行后使用 xrandr 命令修改分辨率

### 优化 (Changed)
- ✅ 升级镜像版本到 v12
- ✅ 更新 Docker Compose 多实例配置使用 v12 镜像
- ✅ 更新所有文档中的版本引用为 v12

### 文档 (Documentation)
- ✅ IFLOW.md：添加运行时修改分辨率的使用说明
- ✅ IFLOW.md：更新版本号到 v12
- ✅ CHANGELOG.md：添加 v12 版本记录

---

## [11.0.0] - 2026-01-23

### 新增 (Added)
- ✅ 新增 SCREEN_RESOLUTION 环境变量，支持自定义桌面分辨率
- ✅ 支持多种分辨率格式：1920x1080（默认）、2560x1440、3840x2160 等
- ✅ 分辨率设置同时应用于 Xorg 和 Xvfb 两种模式
- ✅ 新增 ALLOW_EXIT_FULLSCREEN 环境变量，控制是否允许退出全屏
- ✅ 支持 Kiosk 模式（锁定全屏，无法退出）和普通全屏模式（可退出）
- ✅ 容器启动时显示当前分辨率和全屏模式信息

### 优化 (Changed)
- ✅ 优化 Xorg 配置文件生成，使用变量替换硬编码分辨率
- ✅ 更新文档，添加分辨率和全屏模式配置详细说明和使用示例
- ✅ 统一 Docker Compose 多实例版本为 v11
- ✅ 更新所有文档中的版本引用为 v11

### 文档 (Documentation)
- ✅ README.md：添加分辨率参数说明和使用示例
- ✅ README.md：添加全屏模式控制说明
- ✅ IFLOW.md：添加分辨率配置详细说明
- ✅ IFLOW.md：添加全屏模式控制详细说明

---

## [10.0.0] - 2026-01-14

### 新增 (Added)
- ✅ 添加 WebSocket 代理服务（websockify），支持浏览器端 VNC 客户端
- ✅ 新增 WS_PORT 环境变量，默认值为 6091
- ✅ WebSocket 服务监听所有网络接口（0.0.0.0），支持外部访问

### 修复 (Fixed)
- ✅ 移除 --disable-gpu-sandbox 参数，消除浏览器警告提示
- ✅ 修复浏览器顶部显示的"unsupported command-line flag"警告

### 优化 (Changed)
- ✅ 优化浏览器启动参数，移除重复的 GPU 沙箱配置
- ✅ 提升用户体验，移除不必要的警告信息
- ✅ 优化启动速度，启动时间约 15 秒（从 ~40 秒优化）
- ✅ 优化等待时间：进程清理 1 秒、Xorg 5 秒、Xvfb 3 秒、浏览器 2 秒
- ✅ 统一 Docker Compose 多实例版本为 v10
- ✅ 更新所有文档中的版本引用为 v10

---

## [9.0.0] - 2026-01-12

### 新增 (Added)
- ✅ 禁用浏览器顶部所有提示信息（信息栏、密码保存、翻译提示等）

### 优化 (Changed)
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

---

## [8.0.0] - 2025-12-31

### 新增 (Added)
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

### 新增 - GPU 诊断工具
- ✅ crash-diagnosis.sh：浏览器崩溃问题诊断脚本
- ✅ final-diagnosis.sh：最终 GPU 问题诊断脚本
- ✅ test-gpu.sh：GPU 硬件加速验证测试脚本
- ✅ verify-gpu.sh：GPU 硬件加速深度验证脚本
- ✅ analyze-gpu-test.sh：GPU 测试结果分析脚本
- ✅ setup-xorg.sh：Xorg 配置文件生成脚本

### 新增 - 性能监控工具
- ✅ log-rotation.sh：日志轮转和清理脚本
- ✅ monitor-disk.sh：容器磁盘使用监控脚本
- ✅ test-vnc-performance.sh：VNC 性能测试脚本

### 新增 - WebGL 测试页面
- ✅ simple-webgl-test.html：简单 WebGL 测试
- ✅ test-webgl.html：WebGL 硬件加速测试
- ✅ gpu-benchmark.html：GPU 性能基准测试
- ✅ gpu-stress.html：GPU 压力测试
- ✅ comprehensive-gpu-test.html：GPU 综合性能测试

### 优化 (Changed)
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

### 修复 (Fixed)
- ✅ 去除 GPU 产生的日志
- ✅ 修复浏览器异常信息日志等级

---

## [7.0.0] - 2025-12-24

### 优化 (Changed)
- ✅ 20251224 优化提交
- ✅ 删除多余的文件

---

## [6.0.0] - 2025-12-23

### 新增 (Added)
- ✅ 添加清理镜像/容器脚本

### 优化 (Changed)
- ✅ 优化 2：改进启动逻辑
- ✅ 修改 GPU 参数
- ✅ 升级基础镜像和依赖

---

## [5.0.0] - 2025-12-19

### 优化 (Changed)
- ✅ 优化 Chrome 安装流程

---

## [4.0.0] - 2025-12-18

### 新增 (Added)
- ✅ 使用独立 Chromium 替代 snap 版本
- ✅ 优化启动逻辑

### 优化 (Changed)
- ✅ 添加中文字体支持
- ✅ 优化 Chromium 启动参数

### 文档 (Documentation)
- ✅ 更新 Docker 运行命令示例

---

## [3.0.0] - 2025-12-18

### 新增 (Added)
- ✅ 初始化浏览器 VNC 容器项目
- ✅ 基于 Docker 的通用浏览器 VNC 容器
- ✅ 支持 Google Chrome 浏览器
- ✅ 支持 VNC 远程访问
- ✅ 支持 GPU 硬件加速

---

## 版本说明

### 版本命名规则
- **主版本号 (Major)**：不兼容的 API 修改或重大功能变更
- **次版本号 (Minor)**：向下兼容的功能性新增
- **修订号 (Patch)**：向下兼容的问题修正

### 变更类型
- **新增 (Added)**：新功能
- **修复 (Fixed)**：Bug 修复
- **优化 (Changed)**：对现有功能的变更
- **弃用 (Deprecated)**：即将移除的功能
- **移除 (Removed)**：已移除的功能
- **安全 (Security)**：安全相关的修复

---

## 链接

- **项目仓库**：https://gitlab.klcgis.com/zhuangjianglong/browser-vnc-universal.git
- **文档**：[IFLOW.md](./IFLOW.md)
- **快速开始**：[README.md](./README.md)