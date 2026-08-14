"use client"

import { BravoNote, EmotionRating } from "@/types/bravo"

interface WeeklyEmotionChartProps {
  notes: BravoNote[]
}

const emotionValues: Record<EmotionRating, number> = {
  '😞': 1,
  '😐': 2,
  '🙂': 3,
  '😊': 4,
  '😍': 5,
}

const emotionEmojis: Record<number, string> = {
  1: '😞',
  2: '😐',
  3: '🙂',
  4: '😊',
  5: '😍',
}

export function WeeklyEmotionChart({ notes }: WeeklyEmotionChartProps) {
  // 최근 7일간의 감정 평균 계산
  const getWeeklyData = () => {
    const today = new Date()
    const weekData = []
    
    for (let i = 6; i >= 0; i--) {
      const date = new Date(today)
      date.setDate(today.getDate() - i)
      
      const dayNotes = notes.filter(note => {
        const noteDate = new Date(note.createdAt)
        return noteDate.toDateString() === date.toDateString()
      })
      
      const emotionNotes = dayNotes.filter(note => note.emotionRating)
      const avgEmotion = emotionNotes.length > 0 
        ? emotionNotes.reduce((sum, note) => sum + emotionValues[note.emotionRating!], 0) / emotionNotes.length
        : 0
      
      weekData.push({
        date: date.toLocaleDateString('ko-KR', { weekday: 'short' }),
        emotion: avgEmotion,
        hasData: emotionNotes.length > 0
      })
    }
    
    return weekData
  }

  const weekData = getWeeklyData()
  const maxHeight = 80

  return (
    <div className="h-[120px] bg-muted border border-muted rounded-lg p-4 shadow-sm">
      <div className="flex items-end justify-between h-full gap-2">
        {weekData.map((day, index) => (
          <div key={index} className="flex flex-col items-center flex-1">
            <div className="flex-1 flex items-end">
              {day.hasData ? (
                <div 
                  className="w-full min-h-[4px] flex items-end justify-center rounded-t-lg transition-all duration-300 ease-in-out group"
                  style={{
                    height: `${(day.emotion / 5) * maxHeight}px`,
                    background: 'linear-gradient(180deg, var(--ocean-green-400) 0%, var(--ocean-green-600) 100%)',
                    boxShadow: '0 2px 8px 0 rgba(60, 160, 120, 0.10)',
                  }}
                >
                  <span className="text-xl mb-1 select-none transition-transform duration-200 group-hover:scale-125">
                    {emotionEmojis[Math.round(day.emotion)]}
                  </span>
                </div>
              ) : (
                <div className="w-full h-1 bg-muted-foreground/10 rounded"></div>
              )}
            </div>
            <span className="text-xs text-muted-foreground font-medium mt-2">{day.date}</span>
          </div>
        ))}
      </div>
    </div>
  )
} 