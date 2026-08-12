#!/bin/zsh
set -euo pipefail

SCRIPT_DIR="${0:A:h}"
SOURCE_DIR="$SCRIPT_DIR/qiezi"
TARGET_ROOT="${CODEX_PET_INSTALL_ROOT:-$HOME/.codex/pets}"
TARGET_DIR="$TARGET_ROOT/qiezi"
EXPECTED_SPRITE_SHA256="8e02322390b59345fa3010e1a450f63c4624b2c66af4ef27cc06cc614f1fa8fb"

if [[ ! -f "$SOURCE_DIR/pet.json" ]]; then
  echo "安装失败：文件内容不完整，请重新下载并完整解压。"
  read -r "?按回车键关闭……"
  exit 1
fi

mkdir -p "$TARGET_ROOT"
TEMP_DIR=$(mktemp -d "$TARGET_ROOT/.qiezi-install.XXXXXX")
cp "$SOURCE_DIR/pet.json" "$TEMP_DIR/pet.json"

SPRITE_PARTS=("$SOURCE_DIR"/parts/spritesheet.webp.part-*(N))
if [[ -f "$SOURCE_DIR/spritesheet.webp" ]]; then
  cp "$SOURCE_DIR/spritesheet.webp" "$TEMP_DIR/spritesheet.webp"
elif (( ${#SPRITE_PARTS[@]} > 0 )); then
  cat "${SPRITE_PARTS[@]}" > "$TEMP_DIR/spritesheet.webp"
else
  echo "安装失败：没有找到完整图集或图集分片。"
  exit 1
fi

ACTUAL_SPRITE_SHA256=$(shasum -a 256 "$TEMP_DIR/spritesheet.webp" | awk '{print $1}')
if [[ "$ACTUAL_SPRITE_SHA256" != "$EXPECTED_SPRITE_SHA256" ]]; then
  echo "安装失败：图集校验不通过，请重新下载。"
  exit 1
fi

if [[ -e "$TARGET_DIR" ]]; then
  BACKUP_DIR="$TARGET_ROOT/qiezi.backup.$(date +%Y%m%d-%H%M%S)"
  mv "$TARGET_DIR" "$BACKUP_DIR"
  echo "已备份原有茄子桌宠到：$BACKUP_DIR"
fi

mv "$TEMP_DIR" "$TARGET_DIR"

echo
echo "茄子桌宠安装完成。"
echo "请完全退出 Codex（Command+Q），重新打开后在桌宠列表中选择“茄子”。"
echo
if [[ "${QIEZI_NONINTERACTIVE:-0}" != "1" ]]; then
  read -r "?按回车键关闭……"
fi
