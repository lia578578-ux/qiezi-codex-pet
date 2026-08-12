#!/bin/zsh
set -euo pipefail

SCRIPT_DIR="${0:A:h}"

echo "茄子完整出厂设置将执行两件事："
echo "1. 安装茄子桌宠；"
echo "2. 修改 Codex 26.803.61601 的 app.asar，使阿拉丁动画播放 3 秒并停留到第 8 秒。"
echo
echo "注意：这会使应用代码签名校验失败，且 Codex 更新可能覆盖修改。"
echo "脚本会先自动备份；版本或代码特征不匹配时不会修改。"
echo
read -r "?确认继续请输入 YES：" CONFIRM
if [[ "$CONFIRM" != "YES" ]]; then
  echo "已取消，没有修改 Codex 应用。"
  read -r "?按回车键关闭……"
  exit 0
fi

QIEZI_NONINTERACTIVE=1 "$SCRIPT_DIR/安装茄子桌宠.command"
/usr/bin/ruby "$SCRIPT_DIR/scripts/apply-aladdin-factory-setting.rb"

echo
echo "完整出厂设置安装完成。请完全退出 Codex（Command+Q）后重新打开。"
echo
read -r "?按回车键关闭……"
