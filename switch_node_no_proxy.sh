#!/bin/bash

# 不通过代理的节点切换脚本
API_URL="http://127.0.0.1:9090"
SECRET="3269452374343ee790017ad0a21cd26579f158785f5744d4776774b534a4740d"

echo "🚀 Clash 节点切换 (直连模式)"
echo "================================"
echo "1. 🇭🇰 香港S02 | IEPL (推荐日常)"
echo "2. 🇯🇵 日本S02 | IEPL (推荐视频)"
echo "3. 🇭🇰 香港S03 | IEPL (推荐游戏)"
echo "4. 🇯🇵 日本S05 | 下载专用"
echo "5. 🇸🇬 新加坡S03 | IEPL"
echo "6. 🇨🇳 台湾S01 | IEPL"
echo "7. 🇺🇲 美国S01"
echo "8. 🇬🇧 英国S01"
echo "9. 直连 (DIRECT)"
echo "10. 切换为全局模式"
echo "11. 切换为规则模式"
echo "12. 切换为直连模式"
echo "================================"

read -p "请选择操作 (1-12): " choice

case $choice in
    1)
        node="🇭🇰 香港S02 | IEPL"
        ;;
    2)
        node="🇯🇵 日本S02 | IEPL"
        ;;
    3)
        node="🇭🇰 香港S03 | IEPL"
        ;;
    4)
        node="🇯🇵 日本S05 | 下载专用 | x0.01"
        ;;
    5)
        node="🇸🇬 新加坡S03 | IEPL | x2"
        ;;
    6)
        node="🇨🇳 台湾S01 | IEPL | x2"
        ;;
    7)
        node="🇺🇲 美国S01"
        ;;
    8)
        node="🇬🇧 英国S01"
        ;;
    9)
        node="DIRECT"
        ;;
    10)
        echo "🔄 正在切换到全局模式..."
        response=$(curl -s --noproxy "*" -X PATCH \
            -H "Authorization: Bearer $SECRET" \
            -H "Content-Type: application/json" \
            -d '{"mode":"global"}' \
            "$API_URL/configs")
        
        if [[ $response == "{}" ]] || [[ $response == *"success"* ]]; then
            echo "✅ 成功切换到全局模式"
        else
            echo "❌ 切换失败: $response"
        fi
        exit 0
        ;;
    11)
        echo "🔄 正在切换到规则模式..."
        response=$(curl -s --noproxy "*" -X PATCH \
            -H "Authorization: Bearer $SECRET" \
            -H "Content-Type: application/json" \
            -d '{"mode":"rule"}' \
            "$API_URL/configs")
        
        if [[ $response == "{}" ]] || [[ $response == *"success"* ]]; then
            echo "✅ 成功切换到规则模式"
        else
            echo "❌ 切换失败: $response"
        fi
        exit 0
        ;;
    12)
        echo "🔄 正在切换到直连模式..."
        response=$(curl -s --noproxy "*" -X PATCH \
            -H "Authorization: Bearer $SECRET" \
            -H "Content-Type: application/json" \
            -d '{"mode":"direct"}' \
            "$API_URL/configs")
        
        if [[ $response == "{}" ]] || [[ $response == *"success"* ]]; then
            echo "✅ 成功切换到直连模式"
        else
            echo "❌ 切换失败: $response"
        fi
        exit 0
        ;;
    *)
        echo "❌ 无效选择"
        exit 1
        ;;
esac

echo "🔄 正在切换到: $node"

# 临时取消代理设置
unset http_proxy https_proxy HTTP_PROXY HTTPS_PROXY

# 发送切换请求（不通过代理）
response=$(curl -s --noproxy "*" -X PUT \
    -H "Authorization: Bearer $SECRET" \
    -H "Content-Type: application/json" \
    -d "{\"name\":\"$node\"}" \
    "$API_URL/proxies/%F0%9F%94%B0%20%E9%80%89%E6%8B%A9%E8%8A%82%E7%82%B9")

if [[ $response == "{}" ]] || [[ $response == *"success"* ]]; then
    echo "✅ 成功切换到: $node"
    echo "🔄 测试连接中..."
    sleep 2
    
    # 重新设置代理进行测试
    export http_proxy=http://127.0.0.1:7890
    export https_proxy=http://127.0.0.1:7890
    export HTTP_PROXY=http://127.0.0.1:7890
    export HTTPS_PROXY=http://127.0.0.1:7890
    
    if curl -s -I google.com --max-time 10 > /dev/null 2>&1; then
        echo "✅ 连接正常"
    else
        echo "⚠️  连接测试失败，但节点可能已切换"
    fi
else
    echo "❌ 切换失败: $response"
fi
