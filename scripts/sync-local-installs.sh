#!/bin/sh
# 预览不会写入客户端。平铺安装和插件市场分别按授权更新。
set -u
here=$(cd "$(dirname "$0")" && pwd) || exit 1
case "${1-}" in
  ''|--preview|--dry-run) exec node "$here/sync-flat-skills.mjs" ;;
  --apply)
    [ "$#" -eq 3 ] || { echo "用法：$0 --apply codex|dsh <预览摘要>" >&2; exit 2; }
    exec node "$here/sync-flat-skills.mjs" "$2" "$3" ;;
  --plugins) [ "$#" -eq 1 ] || exit 2 ;;
  *) echo "用法：$0 [--preview | --apply codex|dsh <预览摘要> | --plugins]" >&2; exit 2 ;;
esac

fail=0
run() { echo "> $*"; "$@" || { echo "失败：$*" >&2; fail=1; }; }

if command -v claude >/dev/null && claude plugin list 2>/dev/null | grep -q 'gungnir@gungnir'; then
  run claude plugin marketplace update gungnir
  run claude plugin update gungnir@gungnir
else echo "跳过 Claude：未安装 gungnir"; fi

if command -v codex >/dev/null && codex plugin list 2>/dev/null | grep -q 'gungnir@gungnir'; then
  run codex plugin marketplace upgrade gungnir
else echo "跳过 Codex：未安装 gungnir"; fi

if command -v grok >/dev/null && grok plugin list 2>/dev/null | grep -q 'Dikui/Gungnir'; then
  name=$(grok plugin list 2>/dev/null | grep 'Dikui/Gungnir' | sed -E 's/^[^:]+: *([^ ]+) .*/\1/' | head -n1)
  run grok plugin update "$name"
else echo "跳过 Grok：未安装 gungnir"; fi

echo "--- 当前版本"
command -v claude >/dev/null && claude plugin list 2>/dev/null | grep -A1 'gungnir@gungnir' | grep -i version
command -v codex >/dev/null && codex plugin list 2>/dev/null | grep 'gungnir@gungnir'
command -v grok >/dev/null && grok plugin list 2>/dev/null | grep 'Dikui/Gungnir'
exit $fail
