#!/bin/bash
# AI 1:1 수업 기본 설치 (macOS, Apple Silicon)
#
# 설치하는 것: Homebrew(없을 때), Orca, Git, Python 3.14, Node.js, D2Coding 글꼴, 고른 AI 에이전트 하나
# 선택(--docs): LibreOffice, Pandoc, Poppler (엑셀, 문서 스킬용)
# 이미 있는 프로그램은 건너뛴다. 기록은 ${TMPDIR}ai-class-setup.log 에 남는다.
#
# 실행: bash install-mac.sh [--agent claude|codex|antigravity|none] [--docs] [--check-only]
#   --check-only: 아무것도 설치하지 않고 설치 상태와 버전만 보여 준다.
# macOS 기본 bash(3.2)에서 돌도록 연관 배열 같은 최신 문법은 쓰지 않는다.

AGENT=""
DOCS=0
CHECK=0
while [ $# -gt 0 ]; do
  case "$1" in
    --agent) AGENT="$2"; shift 2 ;;
    --docs) DOCS=1; shift ;;
    --check-only) CHECK=1; shift ;;
    *) echo "모르는 옵션: $1"; exit 2 ;;
  esac
done

LOG="${TMPDIR:-/tmp/}ai-class-setup.log"
exec > >(tee -a "$LOG") 2>&1

green() { printf '\033[32m%s\033[0m\n' "$1"; }
yellow() { printf '\033[33m%s\033[0m\n' "$1"; }
red() { printf '\033[31m%s\033[0m\n' "$1"; }
cyan() { printf '\033[36m%s\033[0m\n' "$1"; }

if [ "$(uname -m)" != "arm64" ]; then
  red "이 맥은 인텔 칩입니다. 이 설치 방식은 Apple Silicon(M1 이후) 맥에서만 됩니다."
  echo "수업 때 강사와 같이 설치합니다."
  exit 1
fi

MACOS_MAJOR=$(sw_vers -productVersion | cut -d. -f1)

# Homebrew
if ! command -v brew >/dev/null 2>&1 && [ -x /opt/homebrew/bin/brew ]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
fi
if ! command -v brew >/dev/null 2>&1; then
  if [ "$CHECK" = 1 ]; then
    yellow "[없음] Homebrew"
    echo "Homebrew가 없어서 나머지는 확인하지 못했습니다."
    exit 0
  fi
  cyan "[설치] Homebrew ... 맥 로그인 암호를 물으면 입력하고 Enter를 누르세요. 입력해도 화면에 글자가 안 보이는 것이 정상입니다."
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  if [ -x /opt/homebrew/bin/brew ]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
  else
    red "[실패] Homebrew 설치가 끝나지 않았습니다. 이 창을 사진으로 찍어 강사에게 보내 주세요. 기록 파일: $LOG"
    exit 1
  fi
else
  green "[있음] Homebrew"
fi

# 고르기
if [ "$CHECK" = 0 ] && [ -z "$AGENT" ]; then
  echo ""
  echo "어떤 AI를 쓰시나요? (유료 계정이 있는 것 하나)"
  echo "  1. Claude (Claude Code)"
  echo "  2. ChatGPT (Codex)"
  echo "  3. Gemini (Antigravity)"
  echo "  4. 아직 모름 (에이전트는 나중에 설치)"
  read -r -p "번호를 입력하고 Enter: " choice
  case "$choice" in
    1) AGENT=claude ;; 2) AGENT=codex ;; 3) AGENT=antigravity ;; *) AGENT=none ;;
  esac
fi

# 대상 목록: 이름|종류|brew 이름|확인할 명령 또는 앱
TARGETS="Orca|cask|stablyai/orca/orca|app:Orca
Git|formula|git|git
Python|formula|python@3.14|python
Node.js|formula|node|node
D2Coding|cask|font-d2coding|font:D2Coding"
agent_line() {
  case "$1" in
    claude) echo "Claude Code|cask|claude-code|claude" ;;
    codex) echo "Codex CLI|cask|codex|codex" ;;
    antigravity) echo "Antigravity CLI|cask|antigravity-cli|agy" ;;
  esac
}
if [ -n "$AGENT" ] && [ "$AGENT" != none ]; then
  TARGETS="$TARGETS
$(agent_line "$AGENT")"
elif [ "$CHECK" = 1 ] && [ -z "$AGENT" ]; then
  TARGETS="$TARGETS
$(agent_line claude)
$(agent_line codex)
$(agent_line antigravity)"
fi
if [ "$DOCS" = 1 ]; then
  TARGETS="$TARGETS
LibreOffice|cask|libreoffice|app:LibreOffice
Pandoc|formula|pandoc|pandoc
Poppler|formula|poppler|pdftoppm"
fi

# 3.10 이상인 python3를 찾는다. 맥 기본 python3(3.9)는 치지 않는다.
find_python() {
  for c in python3.14 python3.13 python3.12 python3.11 python3.10 python3; do
    if command -v "$c" >/dev/null 2>&1; then
      v=$("$c" -c 'import sys; print("%d.%d" % sys.version_info[:2])' 2>/dev/null) || continue
      case "$v" in
        3.1[0-9]|3.[2-9][0-9]) echo "$c"; return 0 ;;
      esac
    fi
  done
  return 1
}

# 맥 기본 git은 개발 도구가 없으면 설치 창을 띄우므로, 개발 도구가 있을 때만 있는 것으로 친다.
has_git() {
  if [ -x "$(brew --prefix)/bin/git" ]; then return 0; fi
  xcode-select -p >/dev/null 2>&1 && command -v git >/dev/null 2>&1
}

is_installed() { # $1 종류, $2 brew 이름, $3 확인 대상
  case "$3" in
    app:*) [ -d "/Applications/${3#app:}.app" ] && return 0 ;;
    font:*) for f in "$HOME/Library/Fonts/${3#font:}"* "/Library/Fonts/${3#font:}"*; do [ -e "$f" ] && return 0; done ;;
    python) find_python >/dev/null && return 0 ;;
    git) has_git && return 0 ;;
    *) command -v "$3" >/dev/null 2>&1 && return 0 ;;
  esac
  brew list "--$1" "$2" >/dev/null 2>&1
}

version_text() { # $1 확인 대상
  case "$1" in
    app:*|font:*) echo "설치됨" ;;
    python) p=$(find_python) && "$p" --version 2>&1 | head -1 ;;
    *) "$1" --version 2>&1 | head -1 ;;
  esac
}

FAILED=""
while IFS='|' read -r name kind id check; do
  [ -z "$name" ] && continue
  if is_installed "$kind" "$id" "$check"; then green "[있음] $name"; continue; fi
  if [ "$CHECK" = 1 ]; then yellow "[없음] $name"; continue; fi
  if [ "$name" = Orca ] && [ "$MACOS_MAJOR" -lt 13 ]; then
    red "[건너뜀] Orca는 macOS 13(Ventura) 이상이 필요합니다."
    FAILED="$FAILED $name"; continue
  fi
  cyan "[설치] $name ... 암호를 물으면 맥 로그인 암호를 입력하세요."
  if [ "$kind" = cask ]; then brew install --cask "$id" </dev/null; else brew install "$id" </dev/null; fi
  hash -r
  if ! is_installed "$kind" "$id" "$check"; then red "[실패] $name"; FAILED="$FAILED $name"; fi
done <<EOF
$TARGETS
EOF

echo ""
echo "설치 상태"
while IFS='|' read -r name kind id check; do
  [ -z "$name" ] && continue
  if is_installed "$kind" "$id" "$check"; then v=$(version_text "$check"); else v="없음"; fi
  printf '  %-16s %s\n' "$name" "$v"
done <<EOF
$TARGETS
EOF

echo ""
if [ -n "$FAILED" ]; then
  red "설치하지 못한 것:$FAILED"
  echo "이 창을 사진으로 찍어 강사에게 보내 주세요. 기록 파일: $LOG"
  exit 1
elif [ "$CHECK" = 0 ]; then
  green "설치가 끝났습니다. 터미널을 완전히 닫고(Cmd+Q) 새로 열어 주세요."
  echo "Orca 글꼴: Orca를 다시 연 뒤 설정 > 모양 > 터미널의 \"글꼴 패밀리\"에 D2Coding을 입력해 주세요."
fi
