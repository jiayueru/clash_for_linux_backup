#!/bin/bash

# 通过修改配置文件切换代理模式
CONFIG_FILE="/media/jiayueru/Downloads/clash-for-linux-backup/conf/config.yaml"
BACKUP_FILE="/media/jiayueru/Downloads/clash-for-linux-backup/conf/config.yaml.backup"

echo "🚀 Clash 代理模式切换"
echo "======================"
echo "1. 规则模式 (Rule) - 根据规则选择代理"
echo "2. 全局模式 (Global) - 所有流量都走代理"
echo "3. 直连模式 (Direct) - 所有流量直连"
echo "4. 查看当前模式"
echo "======================"

read -p "请选择操作 (1-4): " choice

# 备份原配置文件
if [ ! -f "$BACKUP_FILE" ]; then
    cp "$CONFIG_FILE" "$BACKUP_FILE"
    echo "📋 已备份原配置文件"
fi

case $choice in
    1)
        mode="rule"
        mode_name="规则模式"
        ;;
    2)
        mode="global"
        mode_name="全局模式"
        ;;
    3)
        mode="direct"
        mode_name="直连模式"
        ;;
    4)
        current_mode=$(grep "^mode:" "$CONFIG_FILE" | awk '{print $2}')
        echo "📊 当前模式: $current_mode"
        exit 0
        ;;
    *)
        echo "❌ 无效选择"
        exit 1
        ;;
esac

echo "🔄 正在切换到: $mode_name"

# 创建临时配置文件
temp_config=$(mktemp)

# 修改模式
sed "s/^mode:.*/mode: $mode/" "$CONFIG_FILE" > "$temp_config"

# 替换原配置文件
mv "$temp_config" "$CONFIG_FILE"

echo "✅ 配置文件已更新"
echo "🔄 正在重启 Clash..."

# 重启 Clash
pkill -f "clash-linux-amd64" 2>/dev/null
sleep 2

# 启动 Clash
nohup /media/jiayueru/Downloads/clash-for-linux-backup/bin/clash-linux-amd64 -d /media/jiayueru/Downloads/clash-for-linux-backup/conf > /dev/null 2>&1 &

echo "✅ Clash 已重启"
echo "🔄 等待服务启动..."
sleep 5

# 设置代理环境变量
export http_proxy=http://127.0.0.1:7890
export https_proxy=http://127.0.0.1:7890
export HTTP_PROXY=http://127.0.0.1:7890
export HTTPS_PROXY=http://127.0.0.1:7890

# 测试连接
echo "🔄 测试连接中..."
if curl -s -I google.com --max-time 10 > /dev/null 2>&1; then
    echo "✅ 连接正常，模式切换成功！"
else
    echo "⚠️  连接测试失败，请检查配置"
fi

echo ""
echo "💡 模式说明："
echo "   - 规则模式: 根据规则文件决定是否使用代理"
echo "   - 全局模式: 所有流量都通过代理"
echo "   - 直连模式: 所有流量都不使用代理"
echo ""
echo "📁 文件信息："
echo "   - 配置文件: $CONFIG_FILE"
echo "   - 备份文件: $BACKUP_FILE"
echo "   - 如需恢复，请运行: cp $BACKUP_FILE $CONFIG_FILE"
