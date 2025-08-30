"use client"

import { EmotionRating } from "@/types/bravo"

interface EmotionSelectorProps {
  selectedEmotion?: EmotionRating
  onEmotionSelect: (emotion: EmotionRating | undefined) => void
}

const emotions: { value: EmotionRating; label: string }[] = [
  { value: '😞', label: '매우 나쁨' },
  { value: '😐', label: '나쁨' },
  { value: '🙂', label: '보통' },
  { value: '😊', label: '좋음' },
  { value: '😍', label: '매우 좋음' },
]

export function EmotionSelector({ selectedEmotion, onEmotionSelect }: EmotionSelectorProps) {
  return (
    <div className="flex flex-col gap-2">
      <label className="text-sm font-medium text-gray-700">
        오늘의 기분 (선택사항)
      </label>
      <div className="flex gap-2 justify-center">
        {/* TODO: 감정 단계별로 높낮이(막대/그래프 등) 시각화 추가 가능 */}
        {emotions.map((emotion) => (
          <button
            key={emotion.value}
            type="button"
            onClick={() => 
              selectedEmotion === emotion.value 
                ? onEmotionSelect(undefined) 
                : onEmotionSelect(emotion.value)
            }
            className={`
              text-4xl p-2 rounded-full transition-all duration-200
              ${selectedEmotion === emotion.value 
                ? 'bg-[#748CAB] shadow-lg scale-110' 
                : 'bg-gray-100 hover:bg-gray-200 hover:scale-105'
              }
            `}
            title={emotion.label}
          >
            {emotion.value}
          </button>
        ))}
      </div>
    </div>
  )
} 