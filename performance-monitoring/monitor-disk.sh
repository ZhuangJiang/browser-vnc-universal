#!/bin/bash
# 容器磁盘使用监控脚本

CONTAINER_NAME="browser-vnc"
WARNING_THRESHOLD="1073741824"  # 1GB警告阈值
CRITICAL_THRESHOLD="2147483648"  # 2GB严重阈值

check_container_size() {
    local container_id="$1"
    local container_name="$2"
    
    # 获取容器写入层大小
    local size=$(docker container inspect "$container_id" --format='{{.SizeRw}}' 2>/dev/null || echo 0)
    
    if [ "$size" -gt "$CRITICAL_THRESHOLD" ]; then
        echo "🚨 [严重] 容器 $container_name 磁盘使用过大: $(($size / 1024 / 1024))MB"
        # 执行紧急清理
        docker exec "$container_name" bash -c "if [ -f ~/log-rotation.sh ]; then bash ~/log-rotation.sh; fi"
    elif [ "$size" -gt "$WARNING_THRESHOLD" ]; then
        echo "⚠️  [警告] 容器 $container_name 磁盘使用较大: $(($size / 1024 / 1024))MB"
    else
        echo "✅ [正常] 容器 $container_name 磁盘使用: $(($size / 1024 / 1024))MB"
    fi
}

# 监控所有browser-vnc容器
echo "🔍 [监控] 检查容器磁盘使用情况..."
for container in $(docker ps -q --filter "name=browser-vnc"); do
    name=$(docker inspect "$container" --format='{{.Name}}' | sed 's/\///')
    check_container_size "$container" "$name"
done

# 检查Docker系统整体使用
echo ""
echo "📊 [系统] Docker整体磁盘使用:"
docker system df --format "table {{.Type}}\t{{.TotalCount}}\t{{.Size}}"