export type Category = '일상' | '여행' | '음식' | '취미' | '기타'
export type Folder = '기본' | '중요' | '보관'
export type EmotionRating = '😞' | '😐' | '🙂' | '😊' | '😍'

export interface BravoNote {
  id: string
  title: string
  content: string
  images: string[]
  category: Category
  folder: Folder
  createdAt: string
  updatedAt: string
  tags: string[]
  isFavorite: boolean
  emotionRating?: EmotionRating
}

export interface BravoFilter {
  year?: number
  month?: number
  category?: Category
  folder?: Folder
  searchQuery?: string
  tags?: string[]
  isFavorite?: boolean
}

export interface NotificationSettings {
  enabled: boolean
  time: string // HH:MM 형태
} 