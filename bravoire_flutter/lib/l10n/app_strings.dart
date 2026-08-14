import 'package:intl/intl.dart';
import '../models/bravo_note.dart';

abstract class AppStrings {
  factory AppStrings({required bool isEnglish}) =>
      isEnglish ? const _EnStrings() : const _KoStrings();

  // ── App ──────────────────────────────────────────────────────
  String get subtitle;

  // ── Home ─────────────────────────────────────────────────────
  String get todaysBravo;
  String get bravoHint;
  List<String> get dailyHooks;
  List<String> get dailyHints;

  // ── Memory card ──────────────────────────────────────────────
  String get memoriesTitle;
  String get memoryYearAgo;
  String get memoryHalfYearAgo;
  String get memoryMonthAgo;
  String memoriesMore(int count);
  String get saveButton;
  String get emotionRhythm;
  String get bravoHistory;
  String get todaysMood;
  String get bravoSavedSnack;
  String get defaultNoteTitle;

  // ── Bottom Nav ───────────────────────────────────────────────
  String get navHome;
  String get navRecords;

  // ── Chart toggle ─────────────────────────────────────────────
  String get weeklyView;
  String get monthlyView;
  String get legendNone;
  String get legendLow;
  String get legendHigh;
  String formatMonthLabel(DateTime date);

  // ── Drawer ───────────────────────────────────────────────────
  String get browseNotes;
  String get byDate;
  String get allRecords;
  String get searchHint;
  String get selectDatePrompt;
  String get noNotesForDate;
  String get noNotes;
  String get noSearchResults;
  String get viewDetail;
  String get selectAll;
  String get delete;
  String get export;
  String get exportPdf;
  String get appInfo;
  String get version;
  String get userGuide;
  String get cancel;

  // ── Language toggle ──────────────────────────────────────────
  String get languageLabel;
  String get languageCurrentLabel;

  // ── Notification ─────────────────────────────────────────────
  String get notifTitle;
  String get notifBody;
  String get notifChannelName;
  String get notifChannelDesc;
  String get notifPermNeeded;
  String get notifPermMsg;
  String get openSettings;
  String get batteryOptTitle;
  String get batteryOptDesc;
  String get allowButton;
  String get later;
  String notifEnabledMsg(String time);
  String get notifDisabledMsg;
  String timeChangedMsg(String time);
  String get changeTime;
  String get selectTimeTitle;
  String get changeTimeTitle;
  String notifOnDesc(String time);
  String get notifOffDesc;
  String get dailyReminderTitle;
  String get notifTimeLabel;
  String get batteryExemptedLabel;
  String get batteryRestrictedLabel;
  String get batteryExemptedDesc;
  String get batteryRestrictedDesc;
  String get allow;
  String get privacyNote;
  String get batteryWarningChip;
  String get notifSettingsTitle;

  // ── Edit ─────────────────────────────────────────────────────
  String get editNote;
  String get editSavedSnack;
  String get titleLabel;

  // ── Dialogs ──────────────────────────────────────────────────
  String get deleteNoteTitle;
  String get deleteNoteBody;
  String deleteSelectedBody(int count);

  // ── Guide ────────────────────────────────────────────────────
  String get guideTitle;
  String get guideContent;

  // ── Export ───────────────────────────────────────────────────
  String get exportSubject;
  String get pdfDocumentTitle;
  String get pdfGeneratedAt;
  String get pdfDateLabel;
  String get pdfCategoryLabel;
  String get pdfFolderLabel;
  String get pdfEmotionLabel;
  String get pdfTagsLabel;
  String get pdfExportFailed;

  // ── Categories / Folders ─────────────────────────────────────
  String get catDaily;
  String get catTravel;
  String get catFood;
  String get catHobby;
  String get catEtc;
  String get folderBasic;
  String get folderImportant;
  String get folderArchived;

  // ── Date / Week ───────────────────────────────────────────────
  List<String> get weekDayLabels;
  String formatNoteDate(DateTime date);
  String categoryName(NoteCategory cat);
  String folderName(NoteFolder folder);
}

// 날짜 기반 회전 문구 — 하루 동안 고정, 날마다 바뀜
extension DailyCopy on AppStrings {
  int _dayIndex(DateTime date) =>
      date.difference(DateTime(date.year, 1, 1)).inDays;

  String hookOfDay(DateTime date) =>
      dailyHooks[_dayIndex(date) % dailyHooks.length];

  String hintOfDay(DateTime date) =>
      dailyHints[_dayIndex(date) % dailyHints.length];
}

// ─── 한국어 ────────────────────────────────────────────────────
class _KoStrings implements AppStrings {
  const _KoStrings();

  @override
  String get subtitle => '내가 나에게 박수치는 루틴';
  @override
  String get todaysBravo => '오늘의 브라보';
  @override
  String get bravoHint => '오늘 나는 어떤 칭찬을 받을 만한 일을 했을까?';
  @override
  List<String> get dailyHooks => const [
        '내가 나에게 박수치는 루틴',
        '오늘도 여기까지 온 당신, 이미 충분해요',
        '작은 일도 칭찬받을 자격이 있어요',
        '버텨낸 하루도 브라보예요',
        '지금 이 순간의 나를 안아주세요',
        '오늘의 나, 어제보다 한 걸음 더',
        '누구보다 먼저, 내가 나를 응원할 것',
        '당신의 하루엔 박수받을 순간이 숨어 있어요',
        '수고한 나에게 건네는 한마디',
        '나를 아끼는 가장 쉬운 방법, 기록',
      ];
  @override
  List<String> get dailyHints => const [
        '오늘 나는 어떤 칭찬을 받을 만한 일을 했을까?',
        '작지만 해낸 일 하나를 적어보세요',
        '오늘 몸과 마음을 위해 한 일이 있다면?',
        '오늘 참아낸 것도 칭찬거리예요',
        '누군가에게 건넨 친절, 기억나나요?',
      ];
  @override
  String get memoriesTitle => '그날의 브라보';
  @override
  String get memoryYearAgo => '1년 전 오늘';
  @override
  String get memoryHalfYearAgo => '반년 전 오늘';
  @override
  String get memoryMonthAgo => '한 달 전 오늘';
  @override
  String memoriesMore(int count) => '외 $count개';
  @override
  String get saveButton => '기록하기';
  @override
  String get emotionRhythm => '감정 리듬';
  @override
  String get bravoHistory => '나의 칭찬 히스토리';
  @override
  String get todaysMood => '오늘의 기분 (선택사항)';
  @override
  String get bravoSavedSnack => '브라보! 오늘도 수고했어요 🎉';
  @override
  String get defaultNoteTitle => '오늘의 브라보';

  @override
  String get navHome => '홈';
  @override
  String get navRecords => '전체 기록';
  @override
  String get weeklyView => '주간';
  @override
  String get monthlyView => '월간';
  @override
  String get legendNone => '없음';
  @override
  String get legendLow => '낮음';
  @override
  String get legendHigh => '높음';
  @override
  String formatMonthLabel(DateTime date) =>
      '${date.year}년 ${date.month}월';

  @override
  String get browseNotes => '전체 노트 살펴보기';
  @override
  String get byDate => '날짜별';
  @override
  String get allRecords => '전체 기록';
  @override
  String get searchHint => '노트 검색...';
  @override
  String get selectDatePrompt => '날짜를 선택해주세요.';
  @override
  String get noNotesForDate => '이 날짜에 작성된 노트가 없습니다.';
  @override
  String get noNotes => '작성된 노트가 없습니다.';
  @override
  String get noSearchResults => '검색 결과가 없습니다.';
  @override
  String get viewDetail => '상세보기';
  @override
  String get selectAll => '전체 선택';
  @override
  String get delete => '삭제';
  @override
  String get export => '내보내기';
  @override
  String get exportPdf => 'PDF 출력';
  @override
  String get appInfo => '앱 정보';
  @override
  String get version => '버전: 1.0.2';
  @override
  String get userGuide => '앱 이용 안내';
  @override
  String get cancel => '취소';

  @override
  String get languageLabel => '언어';
  @override
  String get languageCurrentLabel => '한국어';

  @override
  String get notifTitle => 'Bravoire ✨';
  @override
  String get notifBody => '오늘 나에게 박수칠 일이 있었나요?';
  @override
  String get notifChannelName => '매일 기록 알림';
  @override
  String get notifChannelDesc => '매일 설정한 시간에 브라보 기록을 알려드립니다';
  @override
  String get notifPermNeeded => '알림 권한 필요';
  @override
  String get notifPermMsg =>
      '설정에서 Bravoire의 알림 권한을 허용해야 합니다.\n설정 화면으로 이동하시겠습니까?';
  @override
  String get openSettings => '설정 열기';
  @override
  String get batteryOptTitle => '정확한 알림을 위해';
  @override
  String get batteryOptDesc => '"배터리 최적화 무시" 허용 시\n정확한 시간에 알림을 받을 수 있습니다.';
  @override
  String get allowButton => '허용하기';
  @override
  String get later => '나중에';
  @override
  String notifEnabledMsg(String time) => '✅ 매일 $time 알림이 설정되었습니다.';
  @override
  String get notifDisabledMsg => '알림을 껐습니다.';
  @override
  String timeChangedMsg(String time) => '⏰ $time 로 변경되었습니다.';
  @override
  String get changeTime => '변경';
  @override
  String get selectTimeTitle => '알림 시간 선택';
  @override
  String get changeTimeTitle => '알림 시간 변경';
  @override
  String notifOnDesc(String time) => '매일 $time 에 알림을 보냅니다';
  @override
  String get notifOffDesc => '알림을 켜면 매일 기록을 도와드립니다';
  @override
  String get dailyReminderTitle => '매일 기록 알림';
  @override
  String get notifTimeLabel => '알림 시간';
  @override
  String get batteryExemptedLabel => '배터리 최적화 예외 적용됨';
  @override
  String get batteryRestrictedLabel => '배터리 최적화 예외 권장';
  @override
  String get batteryExemptedDesc => '정확한 시간에 알림을 받을 수 있습니다.';
  @override
  String get batteryRestrictedDesc => '삼성·샤오미 등 일부 기기에서 알림이 오지 않을 수 있습니다.';
  @override
  String get allow => '허용';
  @override
  String get privacyNote => '알림은 100% 기기 내에서 처리되며 서버에 전송되지 않습니다.';
  @override
  String get batteryWarningChip => '절전 최적화 예외 권장 →';
  @override
  String get notifSettingsTitle => '알림 설정';

  @override
  String get editNote => '노트 수정';
  @override
  String get editSavedSnack => '수정 완료! ✏️';
  @override
  String get titleLabel => '제목';

  @override
  String get deleteNoteTitle => '노트 삭제';
  @override
  String get deleteNoteBody => '이 노트를 삭제할까요?';
  @override
  String deleteSelectedBody(int count) => '$count개의 노트를 삭제하시겠습니까?';

  @override
  String get guideTitle => '앱 이용 안내';
  @override
  String get guideContent =>
      'Bravoire는 여러분의 하루를 기록하고, 감정을 돌아볼 수 있도록 도와주는 개인 노트 앱입니다.\n\n'
      '• 기록은 100% 내 기기에만 저장\n'
      '작성한 모든 노트와 감정 기록은 오직 내 스마트폰에만 저장됩니다.\n\n'
      '• 간편한 감정 기록\n'
      '오늘의 기분을 이모지로 간단하게 남길 수 있습니다.\n\n'
      '• 노트 관리\n'
      '날짜별, 전체 보기로 노트를 쉽게 찾아볼 수 있습니다.\n\n'
      '• 데이터 내보내기\n'
      '내 기록을 CSV로 내보낼 수 있습니다.\n\n'
      '• 개인정보 보호\n'
      '모든 데이터는 서버에 저장되지 않습니다.';

  @override
  String get exportSubject => 'Bravoire 노트 내보내기';
  @override
  String get pdfDocumentTitle => 'Bravoire 노트';
  @override
  String get pdfGeneratedAt => '생성일';
  @override
  String get pdfDateLabel => '날짜';
  @override
  String get pdfCategoryLabel => '카테고리';
  @override
  String get pdfFolderLabel => '폴더';
  @override
  String get pdfEmotionLabel => '감정';
  @override
  String get pdfTagsLabel => '태그';
  @override
  String get pdfExportFailed => 'PDF를 만들 수 없습니다. 잠시 후 다시 시도해주세요.';

  @override
  String get catDaily => '일상';
  @override
  String get catTravel => '여행';
  @override
  String get catFood => '음식';
  @override
  String get catHobby => '취미';
  @override
  String get catEtc => '기타';
  @override
  String get folderBasic => '기본';
  @override
  String get folderImportant => '중요';
  @override
  String get folderArchived => '보관';

  @override
  List<String> get weekDayLabels => ['일', '월', '화', '수', '목', '금', '토'];
  @override
  String formatNoteDate(DateTime date) => DateFormat('M월 d일').format(date);
  @override
  String categoryName(NoteCategory cat) => switch (cat) {
    NoteCategory.daily => catDaily,
    NoteCategory.travel => catTravel,
    NoteCategory.food => catFood,
    NoteCategory.hobby => catHobby,
    NoteCategory.etc => catEtc,
  };
  @override
  String folderName(NoteFolder folder) => switch (folder) {
    NoteFolder.basic => folderBasic,
    NoteFolder.important => folderImportant,
    NoteFolder.archived => folderArchived,
  };
}

// ─── English ───────────────────────────────────────────────────
class _EnStrings implements AppStrings {
  const _EnStrings();

  @override
  String get subtitle => 'A Routine to Applaud Myself';
  @override
  String get todaysBravo => "Today's Bravo";
  @override
  String get bravoHint =>
      'What did I do today that deserves a round of applause?';
  @override
  List<String> get dailyHooks => const [
        'A Routine to Applaud Myself',
        'You made it here today — that alone is enough',
        'Small wins deserve applause too',
        'Getting through the day is a bravo',
        'Give yourself a hug, right now',
        'Today\'s me, one step past yesterday',
        'Before anyone else, cheer for yourself',
        'Your day hides moments worth applauding',
        'A kind word for the one who tried today',
        'The easiest self-care: writing it down',
      ];
  @override
  List<String> get dailyHints => const [
        'What did I do today that deserves a round of applause?',
        'Write down one small thing you got done',
        'Did you do something for your body or mind today?',
        'What you endured today counts too',
        'Any kindness you offered someone today?',
      ];
  @override
  String get memoriesTitle => 'Bravo, That Day';
  @override
  String get memoryYearAgo => '1 year ago today';
  @override
  String get memoryHalfYearAgo => '6 months ago today';
  @override
  String get memoryMonthAgo => '1 month ago today';
  @override
  String memoriesMore(int count) => '+$count more';
  @override
  String get saveButton => 'Save';
  @override
  String get emotionRhythm => 'Emotion Rhythm';
  @override
  String get bravoHistory => 'My Bravo History';
  @override
  String get todaysMood => "Today's mood (optional)";
  @override
  String get bravoSavedSnack => 'Bravo! Great job today 🎉';
  @override
  String get defaultNoteTitle => "Today's Bravo";

  @override
  String get navHome => 'Home';
  @override
  String get navRecords => 'Records';
  @override
  String get weeklyView => 'Weekly';
  @override
  String get monthlyView => 'Monthly';
  @override
  String get legendNone => 'None';
  @override
  String get legendLow => 'Low';
  @override
  String get legendHigh => 'High';
  @override
  String formatMonthLabel(DateTime date) =>
      DateFormat('MMMM yyyy').format(date);

  @override
  String get browseNotes => 'Browse All Notes';
  @override
  String get byDate => 'By Date';
  @override
  String get allRecords => 'All Records';
  @override
  String get searchHint => 'Search notes...';
  @override
  String get selectDatePrompt => 'Please select a date.';
  @override
  String get noNotesForDate => 'No notes for this date.';
  @override
  String get noNotes => 'No notes written yet.';
  @override
  String get noSearchResults => 'No search results.';
  @override
  String get viewDetail => 'View detail';
  @override
  String get selectAll => 'Select All';
  @override
  String get delete => 'Delete';
  @override
  String get export => 'Export';
  @override
  String get exportPdf => 'Print PDF';
  @override
  String get appInfo => 'App Info';
  @override
  String get version => 'Version: 1.0.2';
  @override
  String get userGuide => 'User Guide';
  @override
  String get cancel => 'Cancel';

  @override
  String get languageLabel => 'Language';
  @override
  String get languageCurrentLabel => 'English';

  @override
  String get notifTitle => 'Bravoire ✨';
  @override
  String get notifBody => 'Did something happen today worth applauding?';
  @override
  String get notifChannelName => 'Daily Reminder';
  @override
  String get notifChannelDesc => 'Reminds you to log your daily bravo';
  @override
  String get notifPermNeeded => 'Notification Permission Required';
  @override
  String get notifPermMsg =>
      'Please allow notification permission for Bravoire in Settings.';
  @override
  String get openSettings => 'Open Settings';
  @override
  String get batteryOptTitle => 'For Accurate Notifications';
  @override
  String get batteryOptDesc =>
      'Allowing "Ignore Battery Optimization"\nensures notifications arrive on time.';
  @override
  String get allowButton => 'Allow';
  @override
  String get later => 'Later';
  @override
  String notifEnabledMsg(String time) => '✅ Daily reminder set for $time.';
  @override
  String get notifDisabledMsg => 'Notification turned off.';
  @override
  String timeChangedMsg(String time) => '⏰ Changed to $time.';
  @override
  String get changeTime => 'Change';
  @override
  String get selectTimeTitle => 'Select Reminder Time';
  @override
  String get changeTimeTitle => 'Change Reminder Time';
  @override
  String notifOnDesc(String time) => 'Sends daily reminder at $time';
  @override
  String get notifOffDesc => 'Turn on to get daily reminders';
  @override
  String get dailyReminderTitle => 'Daily Reminder';
  @override
  String get notifTimeLabel => 'Reminder Time';
  @override
  String get batteryExemptedLabel => 'Battery Optimization Exempted';
  @override
  String get batteryRestrictedLabel => 'Battery Optimization Recommended';
  @override
  String get batteryExemptedDesc =>
      'You will receive notifications at the exact time.';
  @override
  String get batteryRestrictedDesc =>
      'Notifications may be delayed on Samsung, Xiaomi, etc.';
  @override
  String get allow => 'Allow';
  @override
  String get privacyNote =>
      'Notifications are processed entirely on-device and never sent to servers.';
  @override
  String get batteryWarningChip => 'Battery Exemption Recommended →';
  @override
  String get notifSettingsTitle => 'Notification Settings';

  @override
  String get editNote => 'Edit Note';
  @override
  String get editSavedSnack => 'Note updated! ✏️';
  @override
  String get titleLabel => 'Title';

  @override
  String get deleteNoteTitle => 'Delete Note';
  @override
  String get deleteNoteBody => 'Delete this note?';
  @override
  String deleteSelectedBody(int count) => 'Delete $count notes?';

  @override
  String get guideTitle => 'User Guide';
  @override
  String get guideContent =>
      'Bravoire helps you record your day and reflect on your emotions.\n\n'
      '• 100% stored on your device\n'
      'All notes and emotion records are stored only on your smartphone.\n\n'
      '• Easy emotion logging\n'
      'Leave a quick emoji note about how you feel today.\n\n'
      '• Note management\n'
      'Browse notes by date or view all records easily.\n\n'
      '• Data export\n'
      'Export your records as a CSV file.\n\n'
      '• Privacy\n'
      'All data is stored locally and never sent to any server.';

  @override
  String get exportSubject => 'Bravoire Notes Export';
  @override
  String get pdfDocumentTitle => 'Bravoire Notes';
  @override
  String get pdfGeneratedAt => 'Generated at';
  @override
  String get pdfDateLabel => 'Date';
  @override
  String get pdfCategoryLabel => 'Category';
  @override
  String get pdfFolderLabel => 'Folder';
  @override
  String get pdfEmotionLabel => 'Mood';
  @override
  String get pdfTagsLabel => 'Tags';
  @override
  String get pdfExportFailed => 'Unable to create the PDF. Please try again.';

  @override
  String get catDaily => 'Daily';
  @override
  String get catTravel => 'Travel';
  @override
  String get catFood => 'Food';
  @override
  String get catHobby => 'Hobby';
  @override
  String get catEtc => 'Other';
  @override
  String get folderBasic => 'Default';
  @override
  String get folderImportant => 'Important';
  @override
  String get folderArchived => 'Archived';

  @override
  List<String> get weekDayLabels => [
    'Sun',
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
  ];
  @override
  String formatNoteDate(DateTime date) => DateFormat('MMM d').format(date);
  @override
  String categoryName(NoteCategory cat) => switch (cat) {
    NoteCategory.daily => catDaily,
    NoteCategory.travel => catTravel,
    NoteCategory.food => catFood,
    NoteCategory.hobby => catHobby,
    NoteCategory.etc => catEtc,
  };
  @override
  String folderName(NoteFolder folder) => switch (folder) {
    NoteFolder.basic => folderBasic,
    NoteFolder.important => folderImportant,
    NoteFolder.archived => folderArchived,
  };
}
