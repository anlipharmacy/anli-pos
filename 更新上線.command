#!/bin/bash
# 雙擊這個檔案：把資料夾裡的修改上傳到 GitHub，櫃檯電腦約 1～2 分鐘後會提示更新
cd "$(dirname "$0")" || exit 1
echo "=== 安麗藥師藥局 POS：更新上線 ==="
echo

if [ -z "$(git status --porcelain)" ]; then
  echo "沒有新的修改，不需要上傳。"
  echo; read -n 1 -s -r -p "按任意鍵關閉視窗"; exit 0
fi

VER=$(sed -n 's/.*"version":"\([^"]*\)".*/\1/p' version.json)
# 讓程式裡的版本號自動跟 version.json 一致，避免「立即更新」一直跳出來
sed -i '' "s/const VERSION='[^']*'/const VERSION='${VER}'/" index.html
NOTE=$(awk '/^### /{f=1;next} f&&/^- /{sub(/^- /,"");print;exit}' 更新紀錄.md)
MSG="${VER} ${NOTE}"

echo "這次要上傳的檔案："
git status --short
echo
echo "說明：$MSG"
echo

git add -A && git commit -q -m "$MSG" && git push -q origin main
if [ $? -eq 0 ]; then
  echo
  echo "✅ 上傳完成！約 1～2 分鐘後，櫃檯電腦會跳出「有新版本」，按「立即更新」即可。"
else
  echo
  echo "❌ 上傳失敗。請把這個視窗的畫面截圖給 Claude。"
fi
echo; read -n 1 -s -r -p "按任意鍵關閉視窗"
