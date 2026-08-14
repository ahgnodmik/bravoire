"use client"

import { useState, useRef, useEffect } from "react"
import { useBravo } from "@/context/BravoContext"
import { NoteCard } from "@/components/NoteCard"
import { SearchBar } from "@/components/SearchBar"
import { FilterBar } from "@/components/FilterBar"
import { Button } from "@/components/ui/button"
import Link from "next/link"
import { Card, CardContent } from "@/components/ui/card"
import { Textarea } from "@/components/ui/textarea"
import { Calendar } from "@/components/ui/calendar"
import { Bell } from "lucide-react"
import { AdUnit } from "@/components/ads/AdUnit"
import { AdMobBanner } from "@/components/ads/AdMobBanner"
import { TopBanner } from "@/components/TopBanner"
import { DrawerMenu } from "@/components/DrawerMenu"
import { EmotionSelector } from "@/components/EmotionSelector"
import { WeeklyEmotionChart } from "@/components/WeeklyEmotionChart"
import { MarketingPanel } from "@/components/MarketingPanel"
import { EmotionRating, NotificationSettings } from "@/types/bravo"

export default function Home() {
  const { state, dispatch } = useBravo()
  const { notes, filters, searchQuery } = state

  // 상태 관리
  const [bravoContent, setBravoContent] = useState("")
  const [selectedEmotion, setSelectedEmotion] = useState<EmotionRating | undefined>()
  const [notificationSettings, setNotificationSettings] = useState<NotificationSettings>({
    enabled: false,
    time: "20:00"
  })
  const [hidden, setHidden] = useState(false)
  const [drawerOpen, setDrawerOpen] = useState(false)
  const [showGuide, setShowGuide] = useState(false)
  const lastScrollY = useRef(0)

  useEffect(() => {
    const handleScroll = () => {
      const currentY = window.scrollY
      if (currentY > lastScrollY.current) {
        setHidden(true)
      } else {
        setHidden(false)
      }
      lastScrollY.current = currentY
    }
    window.addEventListener('scroll', handleScroll)
    return () => window.removeEventListener('scroll', handleScroll)
  }, [])

  const filteredNotes = notes.filter((note) => {
    if (filters.category && note.category !== filters.category) return false
    if (filters.folder && note.folder !== filters.folder) return false
    if (searchQuery) {
      const query = searchQuery.toLowerCase()
      return (
        note.title.toLowerCase().includes(query) ||
        note.content.toLowerCase().includes(query)
      )
    }
    return true
  })

  const handleSaveBravo = () => {
    if (bravoContent.trim()) {
      const newNote: import("@/types/bravo").BravoNote = {
        id: Date.now().toString(),
        title: "오늘의 브라보",
        content: bravoContent,
        images: [],
        category: '일상',
        folder: '기본',
        createdAt: new Date().toISOString(),
        updatedAt: new Date().toISOString(),
        tags: [],
        isFavorite: false,
        emotionRating: selectedEmotion,
      }
      dispatch({ type: "ADD_NOTE", payload: newNote })
      setBravoContent("")
      setSelectedEmotion(undefined)
    }
  }

  return (
    <>
      {/* TopBanner + DrawerMenu 오픈버튼 (sticky, z-40) */}
      <div className={`sticky top-0 z-40 w-full transition-transform duration-300 ${hidden || drawerOpen ? '-translate-y-full' : 'translate-y-0'}`}>
        <TopBanner />
        <button
          className="block md:hidden p-3 text-2xl font-bold text-[#2F3E46] bg-white border-b w-full text-left"
          aria-label="메뉴 열기"
          onClick={() => setDrawerOpen(true)}
        >
          &#9776;
        </button>
      </div>
      {/* DrawerMenu (z-50, open 상태에서만 보임) */}
      <DrawerMenu open={drawerOpen} onClose={() => setDrawerOpen(false)} showGuide={showGuide} setShowGuide={setShowGuide} />
      {/* 앱 이용 안내 모달을 전역에서 렌더링 */}
      {showGuide && (
        <div className="fixed inset-0 z-50 flex items-center justify-center bg-black/30">
          <div className="bg-white rounded-xl shadow-xl p-6 max-w-[90vw] min-w-[260px] w-full max-h-screen flex flex-col items-stretch">
            <h3 className="text-lg font-bold text-[#2F3E46] mb-3">앱 이용 안내</h3>
            <div className="text-base text-[#2F3E46] mb-5 leading-relaxed space-y-3 overflow-y-auto" style={{maxHeight: '60vh'}}>
              <p><span className="font-semibold">Bravoire</span>는 여러분의 하루를 기록하고, 감정을 돌아볼 수 있도록 도와주는 개인 노트 앱입니다.</p>
              <p><span className="font-semibold">• 기록은 100% 내 기기에만 저장</span><br/>작성한 모든 노트와 감정 기록은 오직 내 스마트폰에만 저장됩니다. 앱을 삭제하면 기록도 함께 삭제됩니다.</p>
              <p><span className="font-semibold">• 간편한 감정 기록</span><br/>오늘의 기분을 이모지로 간단하게 남길 수 있습니다.</p>
              <p><span className="font-semibold">• 노트 관리</span><br/>날짜별, 전체 보기로 노트를 쉽게 찾아볼 수 있습니다. 여러 노트를 선택해 한 번에 삭제하거나 내보내기(CSV)도 지원합니다.</p>
              <p><span className="font-semibold">• 데이터 내보내기/불러오기</span><br/>내 기록을 엑셀 호환 CSV 파일로 내보내거나, 다시 불러올 수 있습니다.</p>
              <p><span className="font-semibold">• 알림 설정</span><br/>원하는 시간에 기록 알림을 받을 수 있습니다.</p>
              <p><span className="font-semibold">• 개인정보 보호</span><br/>모든 데이터는 서버에 저장되지 않으며, 앱 삭제 시 완전히 사라집니다.</p>
              <p>앱 사용 중 궁금한 점이나 불편한 점이 있다면 언제든 문의해 주세요!</p>
            </div>
            <button
              className="px-4 py-2 text-sm rounded bg-[#748CAB] text-white hover:bg-[#5A6C8F] shadow self-end"
              onClick={() => setShowGuide(false)}
            >
              닫기
            </button>
          </div>
        </div>
      )}
      <div className="min-h-screen bg-gradient-to-b from-[#E6F0EC] to-[#DDE0F5] text-gray-800">
        <div className="flex justify-center content-with-panel">
          {/* 마케팅 패널 (786px 이상에서만 표시) */}
          <MarketingPanel />
          
          {/* 메인 컨텐츠 */}
          <div className="w-full max-w-[750px] main-content-with-panel mx-auto py-4 px-3 pb-16">
            <header className="text-center mb-8">
              <h1 className="text-2xl md:text-3xl font-serif tracking-tight mb-1 text-foreground">Bravoire</h1>
              <p className="text-base md:text-lg text-muted-foreground">내가 나에게 박수치는 루틴</p>
            </header>

            {/* Daily Bravo - 일일 칭찬 입력 */}
            <Card className="mb-6 shadow-sm rounded-xl bg-card border border-muted">
              <CardContent className="p-4 flex flex-col gap-4">
                <h2 className="text-lg md:text-xl font-semibold text-foreground">오늘의 브라보</h2>
                
                <Textarea 
                  placeholder="오늘 나는 어떤 칭찬을 받을 만한 일을 했을까?" 
                  className="min-h-[60px] rounded-lg bg-muted border-none text-foreground"
                  value={bravoContent}
                  onChange={(e) => setBravoContent(e.target.value)}
                />
                
                <EmotionSelector 
                  selectedEmotion={selectedEmotion}
                  onEmotionSelect={setSelectedEmotion}
                />
                
                <Button 
                  onClick={handleSaveBravo}
                  className="w-full"
                >
                  기록하기
                </Button>
              </CardContent>
            </Card>

            {/* Selfwave - 감정 리듬 차트 */}
            <Card className="mb-6 shadow-sm rounded-xl bg-card border border-muted">
              <CardContent className="p-4">
                <h2 className="text-lg md:text-xl font-semibold mb-3 text-foreground">감정 리듬</h2>
                <WeeklyEmotionChart notes={notes} />
              </CardContent>
            </Card>

            {/* Bravo Reservoir - 칭찬 저장 및 누적 보기 */}
            <Card className="mb-6 shadow-sm rounded-xl bg-card border border-muted">
              <CardContent className="p-4">
                <h2 className="text-lg md:text-xl font-semibold mb-3 text-foreground">나의 칭찬 히스토리</h2>
                <div className="bg-card rounded-lg w-full max-w-full overflow-x-auto border border-muted">
                  <Calendar 
                    className="w-full max-w-full"
                    notes={notes}
                    navIconClassName="w-3 h-3 text-muted-foreground hover:text-foreground active:text-foreground rounded transition-colors"
                  />
                </div>
              </CardContent>
            </Card>

            {/* Echo Back - 알림 설정 */}
          </div>
        </div>

        {/* AdMob 배너 광고 */}
        <AdMobBanner 
          adUnitId="9600286674"
          width={320}
          height={50}
          format="banner"
          className="z-50"
        />
      </div>
    </>
  )
} 