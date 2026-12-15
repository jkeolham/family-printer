#!/usr/bin/env bash
# 가족 프린터 Pages 배포 — 저장소가 (사용자가) 만들어진 뒤 실행한다.
#   1) 원격 main 과 합친 뒤 푸시  2) Pages 활성화 시도  3) 배포 완료까지 폴링  4) 배포본 스모크 검사
set -u
cd "$(dirname "$0")"

REPO="jkeolham/family-printer"
URL="https://jkeolham.github.io/family-printer/"

if ! gh repo view "$REPO" >/dev/null 2>&1; then
  echo "저장소 $REPO 가 아직 없습니다."
  echo "  1) https://github.com/new?name=family-printer&visibility=public"
  echo "  2) https://github.com/$REPO/settings/pages  (Source: Deploy from a branch, main / (root))"
  exit 2
fi

git remote get-url origin >/dev/null 2>&1 || git remote add origin "https://github.com/$REPO.git"

# 사용자가 README 등을 넣어 만들었을 수 있으니 먼저 합친다
git fetch origin main >/dev/null 2>&1 && \
  git -c user.name=jkeolham -c user.email="53851891+jkeolham@users.noreply.github.com" \
      pull --rebase --autostash origin main >/dev/null 2>&1

git -c user.name=jkeolham -c user.email="53851891+jkeolham@users.noreply.github.com" push -u origin main || exit 3
echo "푸시 완료: $(git rev-parse --short HEAD)"

# Pages 활성화(권한이 있으면). 이미 켜져 있으면 오류를 무시한다.
gh api -X POST "/repos/$REPO/pages" -f 'source[branch]=main' -f 'source[path]=/' >/dev/null 2>&1 \
  || gh api -X PUT "/repos/$REPO/pages" -f 'source[branch]=main' -f 'source[path]=/' >/dev/null 2>&1 \
  || echo "Pages 활성화는 권한이 없어 건너뜀(사용자가 Settings → Pages 에서 켜야 함)"

ok=0
for i in $(seq 1 40); do
  code=$(curl -s -o /dev/null -w '%{http_code}' "$URL")
  echo "poll $i: HTTP $code"
  if [ "$code" = "200" ]; then ok=1; break; fi
  sleep 15
done

if [ "$ok" != "1" ]; then
  echo "배포가 아직 올라오지 않았습니다. Pages 설정을 확인해 주세요."
  exit 4
fi

echo "--- 스모크 검사"
for f in "" "manifest.webmanifest" "sw.js" "icons/icon.svg" "icons/icon-192.png" "icons/icon-512.png"; do
  c=$(curl -s -o /dev/null -w '%{http_code}' "$URL$f")
  echo "  $c  $URL$f"
done
curl -sS "$URL" | grep -c "가족 프린터" | sed 's/^/  title matches: /'
echo "배포 완료: $URL"
