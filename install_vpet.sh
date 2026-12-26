#!/usr/bin/env bash
# 把 publish 产物装进 Steam 的 VPet 目录：只覆盖代码，不动存档 / MOD / 设置。
#
# 用法（在仓库根目录执行）：
#   ./install_vpet.sh                             # 自动找产物和游戏目录，备份后覆盖
#   ./install_vpet.sh -n                          # 只打印将要做的操作
#   ./install_vpet.sh -p ~/VPetRun                # 指定 publish 目录
#   ./install_vpet.sh -g /path/VPet               # 指定游戏目录
#   ./install_vpet.sh --allow-framework-dependent # 强装框架依赖版（Steam 里会秒退）

set -euo pipefail

# 常量
APPID=1920960
EXE_NAME="VPet-Simulator.MutiPlatform"
DLL_NAME="VPet-Simulator.MutiPlatform.dll"

# 参数
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
PUBLISH_DIR=""
GAME_DIR=""
DO_BACKUP=1
DRY_RUN=0
ALLOW_FD=0
ASSUME_YES=0

# 输出
msg()  { printf '\033[1;36m==>\033[0m %s\n' "$*"; }
ok()   { printf '\033[1;32m  +\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m  !\033[0m %s\n' "$*"; }
die()  { printf '\033[1;31m错误:\033[0m %s\n' "$*" >&2; exit 1; }

usage() {
  cat <<'EOF'
用法: ./install_vpet.sh [选项]

把 Release 产物装进 Steam 的 VPet 目录：只覆盖代码，不动存档 / MOD / 设置。

选项:
  -p, --publish <目录>     指定 publish 产物目录
                           默认依次查找 VPet-Simulator.MutiPlatform/bin/Release/*/linux-x64/publish、
                           ./publish、./dist、./out；都没有才调用 dotnet publish
  -g, --game <目录>        指定 Steam 游戏目录
                           默认按 libraryfolders.vdf + appmanifest_1920960.acf 定位
      --no-backup          跳过备份（默认备份整个游戏目录到 ~/VPet-backups/VPet-<时间戳>）
  -n, --dry-run            只打印操作，不实际写入
  -y, --yes                不询问，直接执行
      --allow-framework-dependent
                           允许装框架依赖产物（Steam 容器里没有 .NET，通常会秒退）
  -h, --help               显示本帮助

产物要求: 必须是 dotnet publish --self-contained true 的自包含输出
          （runtimeconfig.json 里有 includedFrameworks），否则 Steam 里报 No frameworks were found

覆盖范围: publish 目录下除数据目录外的全部内容（程序集、.so、createdump、json、tools/ 等）
保留不动: Saves/ mod/ Setting*.lps ModStorage/ cache/

示例:
  ./install_vpet.sh
  ./install_vpet.sh -n
  ./install_vpet.sh -p ~/VPetRun
  ./install_vpet.sh -g ~/.local/share/Steam/steamapps/common/VPet
EOF
}

while [ $# -gt 0 ]; do
  case "$1" in
    -p|--publish)                PUBLISH_DIR="${2:-}"; shift 2 ;;
    -g|--game)                   GAME_DIR="${2:-}";    shift 2 ;;
    --no-backup)                 DO_BACKUP=0;          shift ;;
    -n|--dry-run)                DRY_RUN=1;            shift ;;
    --allow-framework-dependent) ALLOW_FD=1;           shift ;;
    -y|--yes)                    ASSUME_YES=1;         shift ;;
    -h|--help)                   usage; exit 0 ;;
    *)                           usage >&2; die "未知参数: $1" ;;
  esac
done

# ---------- 1. 查找产物 ----------
valid_publish() { [ -f "$1/$DLL_NAME" ]; }

find_publish() {
  local d
  for d in \
    "$ROOT/VPet-Simulator.MutiPlatform/bin/Release/net10.0/linux-x64/publish" \
    "$ROOT"/VPet-Simulator.MutiPlatform/bin/Release/*/linux-x64/publish \
    "$ROOT/publish" "$ROOT/dist" "$ROOT/out"
  do
    [ -d "$d" ] && valid_publish "$d" && { printf '%s\n' "$d"; return 0; }
  done
  return 1
}

if [ -n "$PUBLISH_DIR" ]; then
  valid_publish "$PUBLISH_DIR" || die "不是有效的 publish 目录（缺 $DLL_NAME）: $PUBLISH_DIR"
else
  msg "查找编译产物"
  if PUBLISH_DIR="$(find_publish)"; then
    ok "已有产物: $PUBLISH_DIR"
  else
    warn "没找到现成产物，尝试编译"
    command -v dotnet >/dev/null || die "未安装 dotnet，无法编译"
    PUBLISH_DIR="$ROOT/dist/linux-x64"
    if [ "$DRY_RUN" = 1 ]; then
      ok "[dry-run] 将执行 dotnet publish → $PUBLISH_DIR"
    else
      rm -rf "$PUBLISH_DIR"
      dotnet publish "$ROOT/VPet-Simulator.MutiPlatform/VPet-Simulator.MutiPlatform.csproj" \
        -c Release -r linux-x64 --self-contained true -o "$PUBLISH_DIR" \
        || die "编译失败"
      valid_publish "$PUBLISH_DIR" || die "编译完成但产物不对: $PUBLISH_DIR"
      ok "编译完成: $PUBLISH_DIR"
    fi
  fi
fi

# ---------- 2. 检查自包含（Steam 容器里没有 .NET） ----------
RC="$PUBLISH_DIR/VPet-Simulator.MutiPlatform.runtimeconfig.json"
if [ -f "$RC" ]; then
  if ! grep -q '"includedFrameworks"' "$RC"; then
    warn "产物是框架依赖的（runtimeconfig 里没有 includedFrameworks）"
    warn "Steam Runtime 容器里没有 Microsoft.NETCore.App，会报 No frameworks were found 后退出"
    [ "$ALLOW_FD" = 1 ] || die "请用 --self-contained true 重新发布；确实要装就加 --allow-framework-dependent"
    warn "已指定 --allow-framework-dependent，继续"
  else
    ok "产物是自包含的（includedFrameworks）"
  fi
else
  warn "缺 runtimeconfig.json，可能不是发布目录"
fi

# ---------- 3. 查找 Steam 目录 ----------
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
ok "库目录: ${#STEAM_LIBS[@]} 个"

# 按 appmanifest 里的 installdir 定位，找不到再退回 common/VPet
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

# ---------- 4. 确定主程序名（必须同名） ----------
# Steam 启动项写死了可执行文件名，名字不对点了没反应。
APP_BIN="$GAME_DIR/$EXE_NAME"
if [ ! -e "$APP_BIN" ]; then
  others=()
  while IFS= read -r f; do
    case "$f" in *.dll|*.so|*.json|*.pdb) continue ;; esac
    [ -x "$f" ] && file -b "$f" 2>/dev/null | grep -q ELF && others+=("$f")
  done < <(find "$GAME_DIR" -maxdepth 1 -type f)
  if [ ${#others[@]} -eq 1 ]; then
    APP_BIN="${others[0]}"
    warn "可执行文件名为 $(basename "$APP_BIN")，将按此名覆盖，以匹配 Steam 启动项"
  elif [ ${#others[@]} -gt 1 ]; then
    die "目录里有多个 ELF 可执行文件，无法判断: ${others[*]}；请确认后用 -g 指定或改名"
  else
    APP_BIN="$GAME_DIR/$EXE_NAME"
    warn "目录里还没有可执行文件，将新建 $EXE_NAME，请确认 Steam 启动项指向它"
  fi
fi
APP_BIN_NAME="$(basename "$APP_BIN")"

# ---------- 5. 运行中检查 ----------
# 只认这个游戏目录下的进程，避免误判别的东西
if pgrep -f -- "$GAME_DIR/" 2>/dev/null | grep -qxv -e "$$" -e "$PPID"; then
  warn "游戏进程仍在运行，先关闭"
  [ "$DRY_RUN" = 1 ] || [ "$ASSUME_YES" = 1 ] || { read -r -p "  已关闭？回车继续，Ctrl+C 退出 " _ || true; }
fi

# ---------- 6. 备份 ----------
if [ "$DO_BACKUP" = 1 ]; then
  BK="$HOME/VPet-backups/VPet-$(date +%Y%m%d-%H%M%S)"
  msg "备份游戏目录: $BK"
  if [ "$DRY_RUN" = 1 ]; then
    ok "[dry-run] 将复制 $(du -sh "$GAME_DIR" 2>/dev/null | cut -f1) → $BK"
  else
    mkdir -p "$BK"
    cp -a "$GAME_DIR" "$BK/" || die "备份失败，未改动游戏目录"
    ok "备份完成: $(du -sh "$BK" | cut -f1)"
  fi
else
  warn "已跳过备份"
fi

# ---------- 7. 覆盖代码 ----------
msg "覆盖代码（不动存档 / MOD / 设置）"

copied=0
copy_one() {
  local src="$1" dst="$2"
  if [ "$DRY_RUN" = 1 ]; then
    ok "[dry-run] $dst"
  else
    cp -a "$src" "$dst"
  fi
  copied=$((copied+1))
}

# 主程序：保持目标目录里的名字
copy_one "$PUBLISH_DIR/$EXE_NAME" "$GAME_DIR/$APP_BIN_NAME"

# 其余全部照搬（自包含产物有 200+ 个运行时文件，白名单一定会漏），
# 只按名字排除数据：mod / Saves / cache / ModStorage / 设置 / 日志
shopt -s nullglob
for e in "$PUBLISH_DIR"/*; do
  bn="$(basename "$e")"
  case "$bn" in
    "$EXE_NAME"|mod|Saves|cache|ModStorage) continue ;;
    Setting*.lps|startup_*|vpet.log|*.log|*.pdb) continue ;;
  esac
  copy_one "$e" "$GAME_DIR/$bn"
done
shopt -u nullglob

# osslsigncode 要给可执行位
[ "$DRY_RUN" = 1 ] || chmod +x "$GAME_DIR/tools/osslsigncode/osslsigncode" 2>/dev/null || true

ok "已写入 $copied 项"

# ---------- 8. 校验 ----------
msg "校验"
if [ "$DRY_RUN" = 1 ]; then
  ok "[dry-run] 跳过"
else
  [ -x "$APP_BIN" ] || die "主程序不可执行: $APP_BIN"
  file -b "$APP_BIN" | grep -q ELF || die "主程序不是 ELF: $APP_BIN"
  ok "主程序: $APP_BIN ($(file -b "$APP_BIN" | cut -d, -f1-2))"
  if file -b "$APP_BIN" | grep -q "ELF 32\|PE32"; then die "架构不对，应该是 x86-64"; fi
  for n in "$DLL_NAME" "${DLL_NAME%.dll}.runtimeconfig.json"; do
    [ -f "$GAME_DIR/$n" ] || die "缺文件: $n"
  done
  ok "程序集齐全"
  for keep in Saves mod Setting.lps ModStorage; do
    [ -e "$GAME_DIR/$keep" ] && ok "保留: $keep"
  done
fi

cat <<EOF

完成。仍从 Steam 启动。
  - Steam 更新或"验证文件完整性"会覆盖这些文件，届时重跑本脚本。
  - 回滚：从 $HOME/VPet-backups/ 里拷回对应文件。
EOF
