# Bravoire — Play 스토어 등록정보 (ASO)

## 앱 이름 (30자 이내)
```
Bravoire - 자기 칭찬 감정 일기
```
(22자. "Bravoire" 단독보다 핵심 키워드 "칭찬", "감정 일기" 포함으로 검색 노출 확대)

## 간단한 설명 (80자 이내)
```
매일 나를 칭찬하는 한 줄 기록과 감정 리듬 차트. 모든 기록은 내 폰에만 저장되는 프라이빗 감정 일기
```
(57자)

## 자세한 설명 (4000자 이내)
```
오늘 하루, 나에게 박수를 쳐 주세요. 🎉

Bravoire(브라부아르)는 매일 나 자신을 칭찬하고 감정을 기록하는 개인 감정 일기 앱입니다.
거창한 일이 아니어도 좋습니다. 아침에 일찍 일어난 것, 미루던 일을 끝낸 것, 힘든 하루를 버텨낸 것 — 오늘의 브라보를 한 줄로 남겨 보세요.

■ 주요 기능

• 오늘의 브라보 — 하루 한 줄, 나를 칭찬하는 기록
• 감정 이모지 — 오늘의 기분을 이모지 하나로 간단하게
• 감정 리듬 차트 — 주간·월간 감정 흐름을 한눈에
• 칭찬 히스토리 캘린더 — 기록이 쌓이는 달력, 잔디처럼 채워지는 성취감
• 전체 기록 검색 — 지난 기록을 빠르게 찾기
• CSV 내보내기 — 엑셀 호환 파일로 내 기록 백업
• PDF 출력 — 기록을 문서로 보관·인쇄
• 기록 알림 — 원하는 시간에 오늘의 브라보 리마인드

■ 개인정보를 지키는 앱

모든 기록은 오직 내 스마트폰에만 저장됩니다.
서버로 전송되지 않고, 회원가입도 필요 없습니다.
앱을 삭제하면 데이터도 함께 삭제되니, 백업은 CSV 내보내기를 이용하세요.

■ 이런 분께 추천합니다

• 자존감을 높이고 싶은 분
• 감정 일기, 무드 트래커를 찾는 분
• 하루를 짧게라도 기록하고 싶은 분
• 습관처럼 나를 돌아보는 루틴을 만들고 싶은 분

내가 나에게 박수치는 루틴, Bravoire와 함께 시작하세요.
```

## 카테고리 / 태그
- 카테고리: **라이프스타일** (대안: 건강/운동)
- 태그 후보: 일기, 감정, 무드트래커, 자존감, 습관, 셀프케어

## 그래픽 자산
| 항목 | 파일 | 사양 | 상태 |
|---|---|---|---|
| 앱 아이콘 | `asset/store/icon-512.png` | 512×512 PNG | ✅ 변환 완료 (Play는 JPEG 불가) |
| 그래픽 이미지 | `asset/1024x500.jpg` | 1024×500 | ✅ 사양 충족 |
| 스크린샷(신규) | `asset/store/screenshot-01-home.png`, `screenshot-02-calendar.png` | 1080×2280 | ✅ 새 디자인 반영 |
| 스크린샷(기존) | `asset/Mobile-01~06.jpg` | 540~1081px | ⚠️ 구 디자인 — 교체 필요 |

## 콘솔 설정 체크리스트 (수동)
- [ ] 데이터 보안 설문: "수집하는 데이터 없음" + 광고 SDK(AdMob)가 수집하는 항목(기기 ID 등)은 **수집함**으로 신고 — 불일치 시 정책 위반
- [ ] 광고 포함 여부: **예** (AdMob 배너)
- [ ] 콘텐츠 등급 설문: 전체이용가 예상
- [ ] 개인정보처리방침 URL 등록 (웹사이트에 페이지 필요 — 현재 없음)
- [ ] 스크린샷 최소 2장, 권장 4~8장 (실사용 데이터 채운 화면으로 재촬영 권장)
- [ ] 출시 노트: 디자인 개편(v1.0.7) 기재
```
새로운 디자인으로 단장했어요. 더 깔끔한 화면에서 오늘의 브라보를 기록해 보세요.
```

---

# ASO 보완 (2026-08-15)

## 스토어 첫인상 = 감성 후킹 정렬
- 자세한 설명 첫 줄("오늘 하루, 나에게 박수를 쳐 주세요. 🎉")이 '더보기' 접힘 전 노출 구간 — 앱 내 후킹 문구와 톤 일치시킴
- 앱 홈 화면도 날짜별 회전 감성 문구 적용됨 (v1.0.8) — 스토어 약속과 첫 실행 경험 일치

## 스크린샷 캡션 제안 (이미지 상단 오버레이용)
1. "하루 한 줄, 나를 칭찬하는 습관"
2. "오늘의 기분, 이모지 하나로"
3. "감정 리듬이 한눈에"
4. "기록이 쌓이는 칭찬 캘린더"
5. "검색·백업·PDF까지"
6. "모든 기록은 내 폰에만"

## 제목 A/B 대안 (30자 이내)
- A안(현행): `Bravoire - 자기 칭찬 감정 일기`
- B안: `브라부아르 - 하루 한 줄 칭찬 일기` (한글 표기 검색 대응)
- 콘솔 실험(스토어 등록정보 실험) 으로 A/B 테스트 권장

## 영문 리스팅 (en-US)
### Title (30)
```
Bravoire - Self-Praise Journal
```
### Short description (80)
```
Applaud yourself daily. One-line praise journal with mood chart, stored on-device.
```
### Full description
```
You made it through today — that alone deserves applause. 🎉

Bravoire is a private self-praise journal. Write one line a day about
something you did well, tag it with a mood emoji, and watch your
emotion rhythm grow.

■ Features
• Today's Bravo — one line of self-praise a day
• Mood emoji check-in
• Weekly & monthly emotion rhythm chart
• Praise history calendar
• Search, CSV export, PDF print
• Daily reminder

■ Privacy first
All records stay on your device only. No account, no server.
Back up anytime with CSV export.

Start the routine of applauding yourself, with Bravoire.
```
