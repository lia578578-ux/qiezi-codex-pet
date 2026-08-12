#!/bin/zsh
set -euo pipefail

SCRIPT_DIR="${0:A:h}"
/usr/bin/ruby "$SCRIPT_DIR/scripts/restore-aladdin-factory-setting.rb"

echo
echo "恢复完成。请完全退出 Codex（Command+Q）后重新打开。"
echo
read -r "?按回车键关闭……"
