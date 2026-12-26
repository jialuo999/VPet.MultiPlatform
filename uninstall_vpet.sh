#!/usr/bin/env bash
# 撤销 install_vpet.sh 装进 Steam 目录的东西。
#
# 默认行为：从 ~/VPet-backups/ 里最新的备份恢复代码文件（存档 / MOD / 设置不动）。
#
# 用法（在仓库根目录执行）：
#   ./uninstall_vpet.sh              # 恢复最新备份
#   ./uninstall_vpet.sh -b <备份目录> # 指定某一份备份
#   ./uninstall_vpet.sh --strip      # 没有备份时：删掉装进去的代码文件，交给 Steam 校验重下
#   ./uninstall_vpet.sh --purge      # 整个游戏目录删掉（等价 Steam 卸载）
#   ./uninstall_vpet.sh -n           # 只看会做什么

set -euo pipefail

# 常量
APPID=1920960
EXE_NAME="VPet-Simulator.MutiPlatform"
DLL_NAME="VPet-Simulator.MutiPlatform.dll"
BK_ROOT="$HOME/VPet-backups"

# 参数
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
GAME_DIR=""
BACKUP_DIR=""
PUBLISH_DIR=""
MODE="restore"
KEEP_SAVES=0
DRY_RUN=0
ASSUME_YES=0

# 输出
msg()  { printf '\033[1;36m==>\033[0m %s\n' "$*"; }
ok()   { printf '\033[1;32m  +\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m  !\033[0m %s\n' "$*"; }
die()  { printf '\033[1;31m错误:\033[0m %s\n' "$*" >&2; exit 1; }

usage() {
  cat <<'EOF'
用法: ./uninstall_vpet.sh [选项]

撤销 install_vpet.sh 的改动。默认从 ~/VPet-backups/ 里最新的备份恢复代码文件。

模式（三选一，默认 restore）:
  (无)                从备份恢复（只恢复代码，Saves / mod / 设置保持现状）
  -b, --backup <目录> 指定某一份备份（如 ~/VPet-backups/VPet-20261225-212230）
      --strip         按当前 publish 产物名单删掉装进游戏目录的代码文件，
                      之后在 Steam 里"验证文件完整性"拉回官方版本
      --purge         删除整个游戏目录（等价于 Steam 卸载）

其它选项:
  -g, --game <目录>     指定 Steam 游戏目录（默认按 appmanifest_1920960.acf 定位）
  -p, --publish <目录>  --strip 时用来确定要删哪些文件（默认自动查找）
      --keep-saves     --purge 时先把 Saves/ 备份到 ~/VPet-backups/
  -n, --dry-run        只打印操作，不实际删除
  -y, --yes            不询问，直接执行
  -h, --help           显示本帮助

不动的: Saves/、mod/、ModStorage/、cache/、Setting*.lps（--purge 除外，会全删）
EOF
}

while [ $# -gt 0 ]; do
  case "$1" in
    -g|--game)     GAME_DIR="${2:-}";    shift 2 ;;
    -b|--backup)   BACKUP_DIR="${2:-}"; MODE="restore"; shift 2 ;;
    -p|--publish)  PUBLISH_DIR="${2:-}"; shift 2 ;;
    --strip)       MODE="strip";         shift ;;
    --purge)       MODE="purge";         shift ;;
    --keep-saves)  KEEP_SAVES=1;         shift ;;
    -n|--dry-run)  DRY_RUN=1;            shift ;;
    -y|--yes)      ASSUME_YES=1;         shift ;;
    -h|--help)     usage; exit 0 ;;
    *)             usage >&2; die "未知参数: $1" ;;
  esac
done

confirm() {
  [ "$ASSUME_YES" = 1 ] && return 0
  [ "$DRY_RUN" = 1 ] && return 0
  read -r -p "  $1 [y/N] " a || true
  case "$a" in y|Y|yes|YES) return 0 ;; *) die "已取消" ;; esac
}

# 数据类名字：任何模式下都不覆盖、不删除
is_data() {
  case "$1" in
    mod|Saves|cache|ModStorage) return 0 ;;
    Setting*.lps|startup_*|vpet.log|*.log|*.pdb) return 0 ;;
  esac
  return 1
}

# ---------- 1. 查找 Steam 目录 ----------
msg "查找 Steam 目录"

STEAM_LIBS=()
add_lib() {
  local p="$1"
  [ -d "$p/steamapps" ] || return 0
  local real; real="$(cd -- "$p" && pwd -P)"
  for e in "${STEAM_LIBS[@]:-}"; do [ "$e" = "$real" ] && return 0; done
  STEAM_LIBS+=("$real")
}

for p in \
  "$HOME/.local/share/Steam" \
  "$HOME/.steam/steam" \
  "$HOME/.steam/root" \
  "$HOME/.var/app/com.valvesoftware.Steam/.local/share/Steam"
do
  add_lib "$p"
done
[ ${#STEAM_LIBS[@]} -gt 0 ] || die "没找到 Steam 安装目录"

# 解析 libraryfolders.vdf，把其它库也算进来
for lib in "${STEAM_LIBS[@]}"; do
  vdf="$lib/steamapps/libraryfolders.vdf"
  [ -f "$vdf" ] || continue
  while IFS= read -r extra; do add_lib "$extra"; done < <(
    sed -n 's/.*"path"[[:space:]]*"\([^"]*\)".*/\1/p' "$vdf"
  )
done

if [ -z "$GAME_DIR" ]; then
  for lib in "${STEAM_LIBS[@]}"; do
    acf="$lib/steamapps/appmanifest_${APPID}.acf"
    if [ -f "$acf" ]; then
      installdir="$(sed -n 's/.*"installdir"[[:space:]]*"\([^"]*\)".*/\1/p' "$acf" | head -n1)"
      if [ -n "$installdir" ] && [ -d "$lib/steamapps/common/$installdir" ]; then
        GAME_DIR="$lib/steamapps/common/$installdir"
        break
      fi
    fi
    if [ -d "$lib/steamapps/common/VPet" ]; then
      GAME_DIR="$lib/steamapps/common/VPet"
      break
    fi
  done
fi
[ -n "$GAME_DIR" ] && [ -d "$GAME_DIR" ] || die "没找到游戏目录，可用 -g 指定"
GAME_DIR="$(cd -- "$GAME_DIR" && pwd -P)"
ok "游戏目录: $GAME_DIR"

# ---------- 2. 运行中检查 ----------
if pgrep -f -- "$GAME_DIR/" 2>/dev/null | grep -qxv -e "$$" -e "$PPID"; then
  warn "游戏进程仍在运行，先关闭"
  [ "$DRY_RUN" = 1 ] || [ "$ASSUME_YES" = 1 ] || { read -r -p "  已关闭？回车继续，Ctrl+C 退出 " _ || true; }
fi

case "$MODE" in

# ---------- 3. 从备份恢复 ----------
restore)
  msg "从备份恢复（只恢复代码）"
  if [ -z "$BACKUP_DIR" ]; then
    BACKUP_DIR="$(ls -1d "$BK_ROOT"/VPet-* 2>/dev/null | sort | tail -n1 || true)"
    [ -n "$BACKUP_DIR" ] || die "$BK_ROOT 下没有备份（改用 --strip 或 --purge）"
  fi
  [ -d "$BACKUP_DIR" ] || die "备份目录不存在: $BACKUP_DIR"
  SRC="$BACKUP_DIR/$(basename "$GAME_DIR")"
  [ -d "$SRC" ] || SRC="$BACKUP_DIR"
  [ -d "$SRC" ] || die "备份里找不到游戏目录: $BACKUP_DIR"
  ok "备份: $BACKUP_DIR"
  warn "只覆盖代码文件，Saves/ mod/ Setting*.lps 等保持现状"
  confirm "确认恢复？"

  copied=0
  shopt -s nullglob
  for e in "$SRC"/*; do
    bn="$(basename "$e")"
    is_data "$bn" && continue
    if [ "$DRY_RUN" = 1 ]; then
      ok "[dry-run] 恢复 $bn"
    else
      cp -a "$e" "$GAME_DIR/$bn"
    fi
    copied=$((copied+1))
  done
  shopt -u nullglob
  ok "已恢复 $copied 项（代码），未动存档 / MOD / 设置"
  ;;

# ---------- 4. 按产物名单删掉装进去的文件 ----------
strip)
  msg "删除装进去的代码文件"
  valid_publish() { [ -f "$1/$DLL_NAME" ]; }
  if [ -z "$PUBLISH_DIR" ]; then
    for d in \
      "$ROOT/VPet-Simulator.MutiPlatform/bin/Release/net10.0/linux-x64/publish" \
      "$ROOT"/VPet-Simulator.MutiPlatform/bin/Release/*/linux-x64/publish \
      "$ROOT/publish" "$ROOT/dist" "$ROOT/out"
    do
      [ -d "$d" ] && valid_publish "$d" && { PUBLISH_DIR="$d"; break; }
    done
  fi
  [ -n "$PUBLISH_DIR" ] && valid_publish "$PUBLISH_DIR" \
    || die "找不到 publish 产物，无法确定删除名单；改用 --purge 或在 Steam 里验证完整性"
  ok "产物: $PUBLISH_DIR"

  # 删除名单＝publish 目录下的所有非数据条目（自包含产物有 200+ 个文件）
  names=()
  shopt -s nullglob
  for e in "$PUBLISH_DIR"/*; do
    bn="$(basename "$e")"
    is_data "$bn" && continue
    names+=("$bn")
  done
  shopt -u nullglob
  # 主程序可能被改名过，单独兜一层
  case " ${names[*]:-} " in *" $EXE_NAME "*) ;; *) names+=("$EXE_NAME") ;; esac
  [ -n "$(ls -A "$GAME_DIR" 2>/dev/null | head -1)" ] || die "游戏目录是空的"

  hit=0; miss=0
  for n in "${names[@]}"; do
    if [ -e "$GAME_DIR/$n" ]; then
      hit=$((hit+1))
      if [ "$DRY_RUN" = 1 ]; then
        ok "[dry-run] rm -rf $GAME_DIR/$n"
      else
        rm -rf "$GAME_DIR/$n"
      fi
    else
      miss=$((miss+1))
    fi
  done
  ok "删除 $hit 项，不存在 $miss 项"

  ok "保留: Saves/ mod/ Setting*.lps ModStorage/ cache/"
  cat <<'EOF'

接下来在 Steam 里右键游戏 → 属性 → 已安装文件 → 验证游戏文件完整性，
拉回官方版本。
EOF
  ;;

# ---------- 5. 删除整个游戏目录 ----------
purge)
  msg "删除游戏目录"
  warn "将删除: $GAME_DIR"
  warn "包含 Saves/、MOD、设置，游戏本体也会一并删除"
  [ "$KEEP_SAVES" = 1 ] && ok "会先把 Saves/ 备份到 $BK_ROOT"
  confirm "确认删除？"
  if [ "$KEEP_SAVES" = 1 ] && [ -d "$GAME_DIR/Saves" ]; then
    DST="$BK_ROOT/Saves-$(date +%Y%m%d-%H%M%S)"
    if [ "$DRY_RUN" = 1 ]; then
      ok "[dry-run] cp -a Saves → $DST"
    else
      mkdir -p "$DST"
      cp -a "$GAME_DIR/Saves/." "$DST/"
      ok "存档已备份: $DST"
    fi
  fi
  if [ "$DRY_RUN" = 1 ]; then
    ok "[dry-run] rm -rf $GAME_DIR"
  else
    rm -rf "$GAME_DIR"
    ok "已删除"
  fi
  cat <<'EOF'

Steam 里这个游戏会显示为"未安装"。想重装就在 Steam 里点安装。
EOF
  ;;
esac

printf '\n完成。\n'
