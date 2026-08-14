"use client"

interface AdUnitProps {
  width?: number
  height?: number
  adUnitId?: string
  format?: 'banner' | 'rectangle' | 'leaderboard' | 'auto'
  className?: string
}

export function AdUnit({ 
  width = 320, 
  height = 50, 
  adUnitId = "9600286674",
  format = 'banner',
  className = "" 
}: AdUnitProps) {
  return (
    <div 
      className={`bg-gray-50 border border-gray-200 flex items-center justify-center text-gray-500 text-sm ${className}`}
      style={{ width: `${width}px`, height: `${height}px` }}
    >
      <div className="text-center">
        <div className="font-medium">광고영역</div>
        <div className="text-xs opacity-75">{width}x{height}</div>
      </div>
    </div>
  )
} 