"use client"

import { useEffect, useRef } from 'react'

interface AdMobBannerProps {
  adUnitId: string
  width?: number
  height?: number
  format?: 'banner' | 'rectangle' | 'leaderboard' | 'auto'
  className?: string
}

export function AdMobBanner({ 
  adUnitId, 
  width = 320, 
  height = 50, 
  format = 'banner',
  className 
}: AdMobBannerProps) {
  const adRef = useRef<HTMLDivElement>(null);
  useEffect(() => {
    // 광고가 이미 로드된 경우 push를 하지 않음
    const adIns = adRef.current?.querySelector('ins.adsbygoogle');
    if (adIns && !(adIns as any)._adsbygoogle_loaded) {
      try {
        // @ts-ignore
        (window.adsbygoogle = window.adsbygoogle || []).push({});
        (adIns as any)._adsbygoogle_loaded = true;
      } catch (err) {
        console.error('AdMob error:', err)
      }
    }
  }, [])

  return (
    <div ref={adRef} className={`fixed bottom-0 left-0 right-0 bg-white border-t border-gray-200 shadow-lg ${className}`}>
      <div className="flex items-center justify-center" style={{ height: `${height}px` }}>
        <ins
          className="adsbygoogle"
          style={{ display: 'block', width: `${width}px`, height: `${height}px` }}
          data-ad-client="ca-app-pub-8527804772343765"
          data-ad-slot={adUnitId}
          data-ad-format={format}
          data-ad-width={width.toString()}
          data-ad-height={height.toString()}
        />
        {/* 개발용 플레이스홀더 */}
        <div className="absolute inset-0 flex items-center justify-center bg-gray-50 text-gray-500 text-sm border-t border-gray-200">
          <div className="text-center">
            <div className="font-medium">광고영역</div>
            <div className="text-xs opacity-75">{width}x{height}</div>
          </div>
        </div>
      </div>
    </div>
  )
} 