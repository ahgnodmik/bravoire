import { useState } from "react";
import Link from "next/link";
import { Calendar } from "@/components/ui/calendar";
import { useBravo } from "@/context/BravoContext";
import { Input } from "@/components/ui/input";
import { Download, Upload } from "lucide-react";
import { Button } from "@/components/ui/button";
import { NotificationToggle } from "@/components/NotificationToggle";

interface DrawerMenuProps {
  open: boolean;
  onClose: () => void;
  showGuide: boolean;
  setShowGuide: (v: boolean) => void;
}

export function DrawerMenu({ open, onClose, showGuide, setShowGuide }: DrawerMenuProps) {
  const [selectedDate, setSelectedDate] = useState<Date | undefined>(undefined);
  const [searchQuery, setSearchQuery] = useState("");
  const [viewMode, setViewMode] = useState<"calendar" | "all">("calendar");
  const { state, dispatch } = useBravo();
  const [selectedNotes, setSelectedNotes] = useState<string[]>([]);
  const [notificationSettings, setNotificationSettings] = useState({ enabled: false, time: "20:00" });

  // NOTE: 광고(Ad) 영역은 DrawerMenu에서 렌더링하지 않음. 메인 화면에서만 노출.

  // 날짜별 노트 필터링
  const filteredNotesByDate = selectedDate
    ? state.notes.filter(note => {
        const noteDate = new Date(note.createdAt);
        return (
          noteDate.getFullYear() === selectedDate.getFullYear() &&
          noteDate.getMonth() === selectedDate.getMonth() &&
          noteDate.getDate() === selectedDate.getDate()
        );
      })
    : [];

  // 전체 노트 검색 및 정렬
  const allNotesFiltered = state.notes
    .filter(note => {
      if (!searchQuery) return true;
      const query = searchQuery.toLowerCase();
      return (
        note.title.toLowerCase().includes(query) ||
        note.content.toLowerCase().includes(query) ||
        note.tags.some(tag => tag.toLowerCase().includes(query))
      );
    })
    .sort((a, b) => new Date(b.createdAt).getTime() - new Date(a.createdAt).getTime());

  const displayNotes = viewMode === "calendar" ? filteredNotesByDate : allNotesFiltered;

  // 전체 선택/해제
  const allSelected = displayNotes.length > 0 && selectedNotes.length === displayNotes.length;
  const toggleSelectAll = () => {
    if (allSelected) setSelectedNotes([]);
    else setSelectedNotes(displayNotes.map(note => note.id));
  };
  const toggleSelectNote = (id: string) => {
    setSelectedNotes(prev => prev.includes(id) ? prev.filter(nid => nid !== id) : [...prev, id]);
  };
  // 일괄 삭제
  const handleDeleteSelected = () => {
    if (selectedNotes.length === 0) return;
    if (!window.confirm(`정말로 ${selectedNotes.length}개의 노트를 삭제하시겠습니까?`)) return;
    selectedNotes.forEach(id => dispatch({ type: "DELETE_NOTE", payload: id }));
    setSelectedNotes([]);
  };
  // CSV 내보내기
  const handleExportSelected = () => {
    if (selectedNotes.length === 0) return;
    const notesToExport = displayNotes.filter(note => selectedNotes.includes(note.id));
    const header = [
      "id","title","content","category","folder","createdAt","updatedAt","tags","isFavorite","emotionRating"
    ];
    // 셀이 =, +, -, @로 시작하면 Excel이 수식으로 실행하므로 ' 접두어로 무력화
    const sanitizeCell = (value: string) => (/^[=+\-@]/.test(value) ? "'" + value : value);
    const rows = notesToExport.map(note => [
      note.id,
      '"' + sanitizeCell(note.title).replace(/"/g, '""') + '"',
      '"' + sanitizeCell(note.content).replace(/"/g, '""') + '"',
      note.category,
      note.folder,
      note.createdAt,
      note.updatedAt,
      '"' + sanitizeCell((note.tags || []).join(", ")).replace(/"/g, '""') + '"',
      note.isFavorite ? "TRUE" : "FALSE",
      note.emotionRating || ""
    ]);
    const csv = [header, ...rows].map(r => r.join(",")).join("\r\n");
    const blob = new Blob(["\uFEFF" + csv], { type: "text/csv;charset=utf-8;" });
    const url = URL.createObjectURL(blob);
    const a = document.createElement("a");
    a.href = url;
    a.download = `bravo-notes-${new Date().toISOString().slice(0,10)}.csv`;
    document.body.appendChild(a);
    a.click();
    document.body.removeChild(a);
    URL.revokeObjectURL(url);
  };

  return (
    <>
      {/* Drawer 오버레이 */}
      {open && (
        <div
          className="fixed inset-0 z-40 bg-black/30 backdrop-blur-sm"
          onClick={onClose}
        />
      )}
      {/* Drawer 본체 */}
      <aside
        className={`fixed top-0 left-0 h-full w-80 max-w-full z-50 bg-card shadow-sm border-r border-muted font-pretendard font-sans overflow-y-auto transition-transform duration-300 flex flex-col ${open ? 'translate-x-0' : '-translate-x-full'}`}
        style={{ transitionProperty: 'transform' }}
        aria-hidden={!open}
      >
        <div className="flex items-center justify-between px-4 py-3 border-b border-muted">
          <span className="text-xl font-extrabold text-foreground tracking-tight">Bravoire</span>
          <button
            className="text-2xl font-bold text-muted-foreground hover:text-foreground"
            aria-label="닫기"
            onClick={onClose}
          >
            ×
          </button>
        </div>
        {/* 메인 노트 보기 영역 */}
        <div className="px-4 py-5 flex flex-col flex-1 min-h-0">
          <span className="block text-base font-bold text-foreground mb-4">전체 노트 살펴보기</span>
          <div className="flex gap-2 mb-4 justify-start items-center">
            <button
              className={`px-2 py-1 text-xs rounded font-semibold border transition-colors duration-300 ease-in-out ${viewMode === "calendar" ? "bg-primary text-primary-foreground border-primary" : "bg-muted text-foreground border-muted hover:bg-muted"}`}
              style={{ minWidth: 0 }}
              onClick={() => { setViewMode("calendar"); setSelectedNotes([]); }}
            >
              날짜별
            </button>
            <button
              className={`px-2 py-1 text-xs rounded font-semibold border transition-colors duration-300 ease-in-out ${viewMode === "all" ? "bg-primary text-primary-foreground border-primary" : "bg-muted text-foreground border-muted hover:bg-muted"}`}
              style={{ minWidth: 0 }}
              onClick={() => { setViewMode("all"); setSelectedNotes([]); }}
            >
              전체 기록
            </button>
          </div>
          {/* 검색창 (전체 기록 모드일 때만) */}
          {viewMode === "all" && (
            <Input
              placeholder="노트 검색..."
              value={searchQuery}
              onChange={(e) => setSearchQuery(e.target.value)}
              className="mb-3 text-base"
            />
          )}
          {/* 캘린더 (날짜별 모드일 때만) */}
          {viewMode === "calendar" && (
            <Calendar
              mode="single"
              selected={selectedDate}
              onSelect={setSelectedDate}
              className="w-full max-w-xs mx-auto mb-3"
              // 오늘, 노트가 있는 날짜, 선택한 날짜에 대한 스타일 구분을 위한 classNames 전달
              modifiers={{
                today: new Date(),
                hasNote: state.notes.map(n => new Date(n.createdAt).toDateString()),
                selected: selectedDate ? [selectedDate] : [],
              }}
              modifiersClassNames={{
                today: "rdp-today-custom",
                hasNote: "rdp-hasnote-custom",
                selected: "rdp-selected-custom",
              }}
              navIconClassName="w-4 h-4 text-gray-400 hover:text-gray-600 active:text-gray-700 rounded transition-colors"
            />
          )}
          {/* 노트 리스트 + 선택/일괄 버튼 */}
          <div className="flex-1 min-h-0 flex flex-col">
            {viewMode === "all" && displayNotes.length > 0 && (
              <div className="flex items-center gap-2 mb-2">
                <input
                  type="checkbox"
                  checked={allSelected}
                  onChange={toggleSelectAll}
                  className="accent-[#748CAB] w-4 h-4"
                  aria-label="전체 선택"
                />
                <span className="text-xs text-gray-600 select-none">전체 선택</span>
                {selectedNotes.length > 0 && (
                  <>
                    <Button size="sm" variant="destructive" onClick={handleDeleteSelected} className="ml-auto h-7 px-2 text-xs">삭제</Button>
                    <Button size="sm" variant="outline" onClick={handleExportSelected} className="h-7 px-2 text-xs">내보내기</Button>
                  </>
                )}
              </div>
            )}
            <div className="flex-1 min-h-0 overflow-y-auto">
              {displayNotes.length === 0 ? (
                <div className="text-xs text-gray-400 text-center py-4">
                  {viewMode === "calendar" 
                    ? (selectedDate ? "이 날짜에 작성된 노트가 없습니다." : "날짜를 선택해주세요.")
                    : (searchQuery ? "검색 결과가 없습니다." : "작성된 노트가 없습니다.")
                  }
                </div>
              ) : (
                <ul className="space-y-2">
                  {displayNotes.map(note => (
                    <li key={note.id} className="rounded-lg px-3 py-2 bg-muted hover:bg-muted cursor-pointer flex items-start gap-2 transition-colors duration-300 ease-in-out">
                      {viewMode === "all" && (
                        <input
                          type="checkbox"
                          checked={selectedNotes.includes(note.id)}
                          onChange={() => toggleSelectNote(note.id)}
                          className="accent-[#748CAB] mt-1 w-4 h-4"
                          aria-label="노트 선택"
                        />
                      )}
                      <div className="flex-1 min-w-0">
                        <div className="font-semibold text-xs line-clamp-1">{note.title}</div>
                        <div className="text-[11px] text-gray-500 line-clamp-2">{note.content}</div>
                        <div className="text-[10px] text-gray-400 mt-1">{new Date(note.createdAt).toLocaleDateString()}</div>
                      </div>
                    </li>
                  ))}
                </ul>
              )}
            </div>
          </div>
        </div>
        {/* 하단 앱 정보 및 데이터 in/out */}
        <div className="mt-4">
          <NotificationToggle settings={notificationSettings} onSettingsChange={setNotificationSettings} />
          {/* 앱 이용 안내 버튼 */}
          <button
            className="w-full mt-2 py-2 text-xs text-gray-500 hover:text-[#748CAB] border-t border-gray-100"
            onClick={() => setShowGuide(true)}
          >
            앱 이용 안내
          </button>
        </div>
        <nav className="flex flex-col gap-1 px-4 py-3 border-t">
          <span className="text-sm text-gray-500 mb-1">앱 정보</span>
          <span className="text-sm">버전: 1.0.0</span>
          <Link href="/open-source" className="text-sm hover:underline">오픈소스 라이선스</Link>
          <Link href="/terms" className="text-sm hover:underline">이용약관</Link>
          <div className="flex items-center gap-4 mt-2">
            <button className="flex items-center gap-1 text-sm text-left hover:bg-gray-100 rounded px-2 py-1 transition-colors" type="button">
              <Upload className="w-4 h-4 text-[#2F3E46]" /> 내보내기
            </button>
            <button className="flex items-center gap-1 text-sm text-left hover:bg-gray-100 rounded px-2 py-1 transition-colors" type="button">
              <Download className="w-4 h-4 text-[#2F3E46]" /> 불러오기
            </button>
          </div>
        </nav>
      </aside>
    </>
  );
} 