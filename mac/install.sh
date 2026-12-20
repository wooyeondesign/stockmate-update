#!/bin/bash
# Stock Mate 맥 베타 · 한 줄 설치
#   설치:  bash -c "$(curl -fsSL https://raw.githubusercontent.com/wooyeondesign/stockmate-update/main/mac/install.sh)"
#   확인:  위 줄 끝에  " - check"      제거:  " - uninstall"
# 하는 일: 설치 묶음(StockMate_Mac_1.4.13.zip)을 받아 검사값을 확인하고, 임시 폴더에 풀어 Install-Mac.command 를 실행한 뒤 임시 폴더를 지운다.
# curl 로 받은 파일에는 "인터넷에서 받은 파일" 표시가 붙지 않아 맥의 차단 창이 뜨지 않는다. 관리자 암호는 쓰지 않는다.
BASE="${SM_MAC_BASE:-https://raw.githubusercontent.com/wooyeondesign/stockmate-update/main/mac}"
ZIP="StockMate_Mac_1.4.13.zip"; SHA="0dc30604cb9ea6e753c35c207494b51520614c07402fea5a17951808d1406170"; VER="1.4.13"
fail() { echo; echo "  $1"; echo "  이 창의 글을 그대로 leewooyeondesign@gmail.com 으로 보내 주세요."; echo; [ -n "$TMPD" ] && rm -rf "$TMPD"; exit 1; }
if [ "$(uname -s)" != "Darwin" ] && [ -z "$SM_FAKE_DARWIN" ]; then fail "이 명령은 맥의 터미널에서 실행해 주세요."; fi
MODE="${1:-install}"
echo
echo "  Stock Mate 맥 베타 ($VER) 설치 묶음을 받습니다."
TMPD="$(/usr/bin/mktemp -d "${TMPDIR:-/tmp}/stockmate.XXXXXX" 2>/dev/null || mktemp -d)" || fail "임시 폴더를 만들지 못했어요."
/usr/bin/curl -fL --retry 3 --retry-delay 2 --connect-timeout 20 -# -o "$TMPD/pkg.zip" "$BASE/$ZIP" || fail "설치 묶음을 받지 못했어요. 인터넷 연결을 확인하고 다시 실행해 주세요."
GOT="$(/usr/bin/shasum -a 256 "$TMPD/pkg.zip" 2>/dev/null | /usr/bin/awk '{print $1}')"
[ -n "$GOT" ] || GOT="$(sha256sum "$TMPD/pkg.zip" | awk '{print $1}')"
[ "$GOT" = "$SHA" ] || fail "받은 파일이 올바르지 않아요(검사값 불일치). 잠시 뒤 다시 실행해 주세요."
/usr/bin/unzip -q "$TMPD/pkg.zip" -d "$TMPD" 2>/dev/null || unzip -q "$TMPD/pkg.zip" -d "$TMPD" || fail "설치 묶음을 풀지 못했어요. 디스크 공간을 확인해 주세요."
case "$MODE" in
  check) CMD="Check-Mac.command" ;;
  uninstall) CMD="Uninstall-Mac.command" ;;
  *) CMD="Install-Mac.command" ;;
esac
[ -f "$TMPD/StockMate_Mac/$CMD" ] || fail "설치 묶음 안에 $CMD 가 없어요."
if [ -n "$SM_INSTALL_DRYRUN" ]; then echo "  (시험) bash $TMPD/StockMate_Mac/$CMD"; RC=0
else bash "$TMPD/StockMate_Mac/$CMD"; RC=$?; fi
rm -rf "$TMPD"
exit $RC
