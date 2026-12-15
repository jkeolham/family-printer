# 가족 프린터 (웹앱)

집에 있는 프린터(SL-T1680W)로 PDF를 보내는 가족 공용 웹앱의 **프론트엔드**입니다.
화면만 이 저장소에 있고, 실제 접수·큐·인쇄는 Google Apps Script 웹앱과 집 안의 인쇄 데몬이 처리합니다.

- 앱 주소: https://jkeolham.github.io/family-printer/
- 백엔드: Google Apps Script 웹앱 `doPost` (요청/응답은 `{ok, code, message, data}` JSON)

## 화면에서 되는 일

- PIN으로 기기 등록 (토큰 30일 보관, 기기 인증 해제 가능)
- PDF 선택 → 페이지 수 계산 → 4 MB 조각 업로드 → 접수(`.ready`) → 진행률 표시
- Word(.doc·.docx) 선택 → 서버(GAS `convert_doc` + Drive API)에서 PDF로 자동 변환 → 같은 업로드 경로로 인쇄 (20 MB까지, 4 MB 조각 지원)
- HWP(.hwp·.hwpx)는 직접 인쇄를 지원하지 않습니다. "HWP 파일은 피클에게 요청해서 PDF로 변환하세요." 안내와 함께 **프롬프트 복사** 버튼을 보여 줍니다(클립보드).
- 사진(JPG·PNG·WebP·GIF·BMP) 여러 장 → 브라우저 안에서 A4 PDF로 자동 변환(외부 전송 없음) → 같은 업로드 경로로 인쇄
- 옵션: 단면/수동 양면(긴 쪽·짧은 쪽), 모아찍기 1·2·4쪽, 컬러/흑백, 페이지 범위, 부수(최대 20)
- 장수 안내: 30장 이하 바로 인쇄, 31~100장 확인 후 인쇄, 101장 이상 차단, 컬러 15장 이상 확인
- 출력 현황 조회·자동 새로고침, 취소, 수동 양면 [짝수 쪽 인쇄 계속]

## 실행 방식

`index.html`은 정적 파일 하나입니다. 브라우저에서 열면 `fetch` POST로 GAS `/exec`에
`Content-Type: text/plain`(단순 요청, CORS 프리플라이트 없음)으로 JSON을 보내고,
GAS의 302 리다이렉트는 브라우저가 GET으로 따라가 응답 JSON을 읽습니다.
같은 페이지가 GAS(`doGet`) 안에서 열린 경우에는 `google.script.run`을 먼저 사용합니다.

## PWA

`manifest.webmanifest` + SVG/PNG 아이콘 + `sw.js`(앱 셸, 네트워크 우선).
휴대폰 브라우저에서 "홈 화면에 추가"로 앱처럼 열 수 있습니다. 라이트/다크 모드를 지원합니다.

## 저장소에 없는 것

PIN, 관리자 PIN, 기기 토큰, GAS 스크립트 속성 등 비밀값은 이 저장소에 없습니다.
기기 토큰은 각 기기의 `localStorage`에만 저장됩니다.

## 배포

`main` 브랜치 루트를 GitHub Pages로 게시합니다. (`/` 경로)
