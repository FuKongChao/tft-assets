#!/bin/bash
# ============================================================
# 从 CommunityDragon 批量下载 TFT Set17 海克斯增强图标
# 用法：bash download-hex-augments.sh [输出目录]
# ============================================================

set -e

# 输出目录
OUT_DIR="${1:-.}"
AUGMENT_DIR="$OUT_DIR/hex_augments"

CDN_BASE="https://raw.communitydragon.org/pbe/game/assets"
DATA_URL="https://raw.communitydragon.org/pbe/cdragon/tft/en_us.json"
DATA_FILE="/tmp/tft_data_$$.json"

mkdir -p "$AUGMENT_DIR"

echo "=== 下载 TFT 数据 ==="
echo "从 $DATA_URL 获取数据..."
if ! curl -sfL -o "$DATA_FILE" "$DATA_URL"; then
  echo "✗ 下载数据失败"
  exit 1
fi
echo "✓ 数据已下载 ($(du -h "$DATA_FILE" | cut -f1))"

echo ""
echo "=== 解析 S17 海克斯增强 ==="

# 使用 Python 解析 JSON 并生成下载列表
DOWNLOAD_LIST=$(python3 << 'PYTHON_SCRIPT'
import json
import sys
import os

data_file = os.environ.get('DATA_FILE', '/tmp/tft_data.json')

with open(data_file) as f:
    data = json.load(f)

augments = []
seen_icons = set()

if 'items' in data:
    for item in data['items']:
        icon = item.get('icon', '')
        name = item.get('name', '')
        api_name = item.get('apiName', '')

        # 只处理 S17 相关的图标
        if 'TFT_Set17' not in icon and 'TFT_17_3' not in icon and 'TFT_Set17_PostLaunch' not in icon:
            continue

        # 生成文件名 (使用 apiName 或从 icon 路径提取)
        if api_name:
            filename = api_name.lower() + '.png'
        else:
            icon_file = icon.split('/')[-1].replace('.tex', '').lower()
            filename = icon_file + '.png'

        # 跳过已处理的图标
        if filename in seen_icons:
            continue
        seen_icons.add(filename)

        # 生成下载 URL
        icon_path = icon.replace('ASSETS/', '').replace('.tex', '.png').lower()
        download_url = f'https://raw.communitydragon.org/pbe/game/assets/{icon_path}'

        # 判断等级
        if '_III.' in icon:
            tier = 'prismatic'
        elif '_II.' in icon:
            tier = 'gold'
        elif '_I.' in icon:
            tier = 'silver'
        else:
            tier = 'other'

        augments.append({
            'name': name,
            'filename': filename,
            'url': download_url,
            'tier': tier
        })

# 输出下载列表 (url|filename|tier|name)
for a in augments:
    print(f"{a['url']}|{a['filename']}|{a['tier']}|{a['name']}")
PYTHON_SCRIPT
)

# 统计各等级数量
TOTAL=$(echo "$DOWNLOAD_LIST" | wc -l | tr -d ' ')
SILVER=$(echo "$DOWNLOAD_LIST" | grep "|silver|" | wc -l | tr -d ' ')
GOLD=$(echo "$DOWNLOAD_LIST" | grep "|gold|" | wc -l | tr -d ' ')
PRISMATIC=$(echo "$DOWNLOAD_LIST" | grep "|prismatic|" | wc -l | tr -d ' ')
OTHER=$(echo "$DOWNLOAD_LIST" | grep "|other|" | wc -l | tr -d ' ')

echo "找到 $TOTAL 个 S17 海克斯增强:"
echo "  Silver (白银): $SILVER"
echo "  Gold (黄金): $GOLD"
echo "  Prismatic (棱彩): $PRISMATIC"
echo "  Other: $OTHER"

echo ""
echo "=== 开始下载 ==="

count=0
failed=0
skipped=0

while IFS='|' read -r url filename tier name; do
    outfile="$AUGMENT_DIR/$filename"

    if [ -f "$outfile" ]; then
        echo "  [SKIP] $filename (已存在)"
        ((skipped++))
        ((count++))
        continue
    fi

    ((count++))
    echo -n "  [$count/$TOTAL] $tier: $name ... "

    if curl -sf -o "$outfile" "$url"; then
        echo "✓"
    else
        echo "✗ 下载失败"
        ((failed++))
        rm -f "$outfile" 2>/dev/null
    fi
done <<< "$DOWNLOAD_LIST"

# 清理临时文件
rm -f "$DATA_FILE"

echo ""
echo "=== 下载完成 ==="
echo "成功: $((count - failed - skipped))"
echo "跳过: $skipped"
echo "失败: $failed"
echo ""
echo "图标保存位置: $AUGMENT_DIR"
echo "文件数量: $(ls "$AUGMENT_DIR"/*.png 2>/dev/null | wc -l | tr -d ' ') 张"
