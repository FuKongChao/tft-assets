#!/bin/bash
# ============================================================
# 从 CommunityDragon 批量下载 TFT Set17 棋子参考图
# 用途：截图识别的棋子对比素材（Vision API reference images）
# 运行：bash download-champion-ref.sh
# ============================================================

set -e

# 输出目录（tft-assets 仓库）
OUT_DIR="${1:-.}"
CHAMP_DIR="$OUT_DIR/champions_ref"
SPLASH_DIR="$OUT_DIR/champions_splash"
GOD_DIR="$OUT_DIR/god_splash"

CDN="https://raw.communitydragon.org/latest/game/assets"

mkdir -p "$CHAMP_DIR" "$SPLASH_DIR" "$GOD_DIR"

echo "=== 下载 Set17 棋子方形头像（用于识别对比）==="

# ---- 可玩棋子列表（apiName → 文件名）----
# 格式: "TFT17_Akali|TFT17_Akali_Square.TFT_Set17.png|tft17_akali"
CHAMPIONS=(
  "tft17_akali|TFT17_Akali_Square.TFT_Set17.png"
  "tft17_aatrox|TFT17_Aatrox_Square.TFT_Set17.png"
  "tft17_aurora|TFT17_Aurora_Square.TFT_Set17.png"
  "tft17_aurora_sol|TFT17_AurelionSol_Square.TFT_Set17.png"
  "tft17_bard|TFT17_Bard_Square.TFT_Set17.png"
  "tft17_belveth|TFT17_Belveth_Square.TFT_Set17.png"
  "tft17_blitzcrank|TFT17_Blitzcrank_Square.TFT_Set17.png"
  "tft17_briar|TFT17_Briar_Square.TFT_Set17.png"
  "tft17_caitlyn|TFT17_Caitlyn_Square.TFT_Set17.png"
  "tft17_chogath|TFT17_Chogath_Square.TFT_Set17.png"
  "tft17_corki|TFT17_Corki_Square.TFT_Set17.png"
  "tft17_diana|TFT17_DianaCrop.TFT_Set17.png"
  "tft17_ezreal|TFT17_Ezreal_Square.TFT_Set17.png"
  "tft17_fiora|TFT17_Fiora_Square.TFT_Set17.png"
  "tft17_fizz|TFT17_Fizz_Square.TFT_Set17.png"
  "tft17_galio|TFT17_Galio_Square.TFT_Set17.png"
  "tft17_gnar|TFT17_Gnar_Square.TFT_Set17.png"
  "tft17_gragas|TFT17_Gragas_Square.TFT_Set17.png"
  "tft17_graves|TFT17_Graves_Square.TFT_Set17.png"
  "tft17_gwen|TFT17_Gwen_Square.TFT_Set17.png"
  "tft17_illaoi|TFT17_Illaoi_Square.TFT_Set17.png"
  "tft17_jax|TFT17_Jax_Square.TFT_Set17.png"
  "tft17_jhin|TFT17_Jhin_Square.TFT_Set17.png"
  "tft17_jinx|TFT17_Jinx_Square.TFT_Set17.png"
  "tft17_kaisa|TFT17_Kaisa_Square.TFT_Set17.png"
  "tft17_karma|TFT17_Karma_Square.TFT_Set17.png"
  "tft17_kindred|TFT17_Kindred_Square.TFT_Set17.png"
  "tft17_leblanc|TFT17_Leblanc_Square.TFT_Set17.png"
  "tft17_leona|TFT17_Leona_Square.TFT_Set17.png"
  "tft17_lissandra|TFT17_Lissandra_Square.TFT_Set17.png"
  "tft17_lulu|TFT17_Lulu_Square.TFT_Set17.png"
  "tft17_maokai|TFT17_Maokai_Square.TFT_Set17.png"
  "tft17_milio|TFT17_Milio_Square.TFT_Set17.png"
  "tft17_miss_fortune|TFT17_MissFortune_Square.TFT_Set17.png"
  "tft17_mordekaiser|TFT17_Mordekaiser_Square.TFT_Set17.png"
  "tft17_morgana|TFT17_Morgana_Square.TFT_Set17.png"
  "tft17_nami|TFT17_Nami_Square.TFT_Set17.png"
  "tft17_nasus|TFT17_Nasus_Square.TFT_Set17.png"
  "tft17_nunu|TFT17_Nunu_Square.TFT_Set17.png"
  "tft17_ornn|TFT17_Ornn_Square.TFT_Set17.png"
  "tft17_pantheon|TFT17_Pantheon_Square.TFT_Set17.png"
  "tft17_poppy|TFT17_Poppy_Square.TFT_Set17.png"
  "tft17_pyke|TFT17_Pyke_Square.TFT_Set17.png"
  "tft17_rammus|TFT17_Rammus_Square.TFT_Set17.png"
  "tft17_reksai|TFT17_RekSai_Square.TFT_Set17.png"
  "tft17_rhaast|TFT17_Kayn_Slay_Square.TFT_Set17.png"
  "tft17_riven|TFT17_Riven_Square.TFT_Set17.png"
  "tft17_samira|TFT17_Samira_Square.TFT_Set17.png"
  "tft17_shen|TFT17_Shen_Square.TFT_Set17.png"
  "tft17_sona|TFT17_Sona_Square.TFT_Set17.png"
  "tft17_summon|TFT17_Summon_Square.TFT_Set17.png"
  "tft17_tahm_kench|TFT17_TahmKench_Square.TFT_Set17.png"
  "tft17_talon|TFT17_Talon_Square.TFT_Set17.png"
  "tft17_teemo|TFT17_Teemo_Square.TFT_Set17.png"
  "tft17_twisted_fate|TFT17_TwistedFate_Square.TFT_Set17.png"
  "tft17_urgot|TFT17_Urgot_Square.TFT_Set17.png"
  "tft17_veigar|TFT17_Veigar_Square.TFT_Set17.png"
  "tft17_vex|TFT17_Vex_Square.TFT_Set17.png"
  "tft17_viktor|TFT17_Viktor_Square.TFT_Set17.png"
  "tft17_xayah|TFT17_Xayah_Square.TFT_Set17.png"
  "tft17_zed|TFT17_Zed_Square.TFT_Set17.png"
  "tft17_zoe|TFT17_Zoe_Square.TFT_Set17.png"
)

count=0
total=${#CHAMPIONS[@]}
for entry in "${CHAMPIONS[@]}"; do
  IFS='|' read -r slug filename <<< "$entry"
  # 构建 CommunityDragon URL（路径全小写）
  folder=$(echo "$slug" | tr '[:upper:]' '[:lower:]')
  fname=$(echo "$filename" | tr '[:upper:]' '[:lower:]')
  url="$CDN/characters/$folder/hud/$fname"
  outfile="$CHAMP_DIR/${slug}.png"

  if [ -f "$outfile" ]; then
    echo "  [SKIP] $slug (已存在)"
    ((count++))
    continue
  fi

  echo "  [$((count+1))/$total] $slug ..."
  if curl -sf -o "$outfile" "$url"; then
    ((count++))
  else
    echo "    ✗ 下载失败: $url"
  fi
done

echo ""
echo "=== 下载星神立绘（God Splash）==="
GODS=(ahri aurelionsol ekko evelynn kayle soraka thresh varus yasuo)
MOODS=(happy neutral sad)
for god in "${GODS[@]}"; do
  for mood in "${MOODS[@]}"; do
    url="$CDN/ux/tft/championsplashes/god_splash/tft17_god_${god}_${mood}_splash.png"
    outfile="$GOD_DIR/god_${god}_${mood}.png"
    if [ -f "$outfile" ]; then
      echo "  [SKIP] god_${god}_${mood}"
      continue
    fi
    echo "  god_${god}_${mood} ..."
    curl -sf -o "$outfile" "$url" || echo "    ✗ 失败"
  done
done

echo ""
echo "=== 下载完成 ==="
echo "棋子头像: $CHAMP_DIR ($(ls "$CHAMP_DIR"/*.png 2>/dev/null | wc -l | tr -d ' ') 张)"
echo "星神立绘: $GOD_DIR ($(ls "$GOD_DIR"/*.png 2>/dev/null | wc -l | tr -d ' ') 张)"
echo ""
echo "下一步："
echo "  1. 将 champions_ref/ 推送到 tft-assets 仓库"
echo "  2. 在 Vision API 识别时作为参考图传入"
