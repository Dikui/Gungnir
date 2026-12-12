#!/bin/sh
# 先用 safe-push 扫描未推送的提交，有阻断项（任务单、代理工作目录、密钥等）就拒绝推送。
# 再看版本号：推送到默认分支时，前两位（主版本、次版本）变化才运行全量测试；首次推送或无法读取版本时也运行。
# 由 setup-dikui-skills 生成：按项目修改下面几行。
DEFAULT_BRANCH='main'
VERSION_FILE='package.json'
FULL_TEST='npm test'
# 可固定受信任的 scan.sh 路径。留空时，优先查找本机技能，再查插件。
SAFE_PUSH_SCAN=''

set -eu
zero=0000000000000000000000000000000000000000

newest() { ls -d "$@" 2>/dev/null | sort -V | tail -n 1; }
scan=$SAFE_PUSH_SCAN
codex_home=${CODEX_HOME:-"$HOME/.codex"}
dsh_home=${DSH_HOME:-"$HOME/.dsh"}
if [ -z "$scan" ]; then
  for dir in "$codex_home/skills" "$HOME/.agents/skills" "$dsh_home/skills/gungnir" "$dsh_home/skills" "$HOME/.claude/skills"; do
    if [ -f "$dir/safe-push/scripts/scan.sh" ]; then
      scan=$dir/safe-push/scripts/scan.sh
      break
    fi
  done
fi
[ -n "$scan" ] || scan=$(newest "$HOME"/.claude/plugins/cache/*/gungnir/*/safe-push/scripts/scan.sh "$HOME"/.claude/plugins/cache/*/gungnir/*/engineering/safe-push/scripts/scan.sh)
[ -n "$scan" ] || scan=$(newest "$codex_home"/plugins/cache/*/gungnir/*/safe-push/scripts/scan.sh "$codex_home"/plugins/cache/*/gungnir/*/engineering/safe-push/scripts/scan.sh)
[ -n "$scan" ] || scan=$(newest "$HOME"/.grok/installed-plugins/*/skills/safe-push/scripts/scan.sh "$HOME"/.grok/installed-plugins/*/skills/engineering/safe-push/scripts/scan.sh)
if [ ! -f "$scan" ] || [ ! -r "$scan" ]; then
  echo 'pre-push：找不到可读的 safe-push 扫描器，已拒绝推送。请安装技能或在钩子里设置 SAFE_PUSH_SCAN。' >&2
  exit 1
fi

# 扫描器不能消费 Git 传入的 ref 列表。
report=$(bash "$scan" --unpushed < /dev/null) && code=0 || code=$?
case "$code" in
  0) ;;
  1) printf '%s\n' "$report" >&2
     echo "pre-push：safe-push 扫描发现阻断项，已拒绝推送；移出这些内容后再推送" >&2
     exit 1 ;;
  *) echo "pre-push：safe-push 扫描出错（退出码 $code），已拒绝推送；请手动核对未推送的提交" >&2
     exit 1 ;;
esac

# <提交> → x.y.z；VERSION 文件取全文，其他文件取第一处 version 键。读不到时为空。
version_at() {
  git show "$1:$VERSION_FILE" 2>/dev/null | {
    if [ "$(basename "$VERSION_FILE")" = VERSION ]; then cat; else grep -m1 -E '^[[:space:]]*"?version"?[[:space:]]*[:=]'; fi
  } | grep -oE '[0-9]+\.[0-9]+\.[0-9]+' | head -n1 || true
}

while read -r _ local_sha remote_ref remote_sha; do
  [ "$remote_ref" = "refs/heads/$DEFAULT_BRANCH" ] || continue
  [ "$local_sha" = "$zero" ] && continue
  # 远端有本地没有的提交时推送反正会被拒；先停下，免得白跑全量。
  if [ "$remote_sha" != "$zero" ] && ! git cat-file -e "$remote_sha^{commit}" 2>/dev/null; then
    echo "pre-push：远端 $DEFAULT_BRANCH 有本地没有的提交，先拉取合并再推送" >&2
    exit 1
  fi
  new=$(version_at "$local_sha")
  old=''
  [ "$remote_sha" = "$zero" ] || old=$(version_at "$remote_sha")
  [ -n "$new" ] && [ "${new%.*}" = "${old%.*}" ] && continue
  echo "pre-push：版本 ${old:-无} → ${new:-无}，前两位变化，运行全量测试：$FULL_TEST" >&2
  if [ "$local_sha" != "$(git rev-parse HEAD)" ]; then
    echo "pre-push：推送的提交不是当前 HEAD，检出它后再推送，全量测试才测得到这份代码" >&2
    exit 1
  fi
  sh -c "$FULL_TEST"
done
