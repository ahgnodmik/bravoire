"use client"

export function MarketingPanel() {
  return (
    <div className="hidden marketing-panel-visible w-64 xl:w-80 p-6 bg-white/30 backdrop-blur-sm rounded-2xl shadow-lg sticky top-8 h-fit">
      <div className="space-y-6">
        {/* 브랜드 소개 */}
        <div className="text-center">
          <div className="text-3xl font-serif mb-2 text-[#2F3E46]">
            Bravoire
          </div>
          <div className="text-sm text-[#3E5060] leading-relaxed">
            매일 나에게 보내는<br />
            따뜻한 박수와 격려
          </div>
        </div>

        {/* 핵심 메시지 */}
        <div className="space-y-4">
          <div className="bg-white/50 rounded-xl p-4">
            <div className="text-lg font-semibold text-[#2F3E46] mb-2">
              🌟 자존감 저수지
            </div>
            <div className="text-sm text-gray-700 leading-relaxed">
              매일의 작은 성취와 칭찬을 저장해 
              마음의 저수지를 가득 채워보세요
            </div>
          </div>

          <div className="bg-white/50 rounded-xl p-4">
            <div className="text-lg font-semibold text-[#2F3E46] mb-2">
              📊 감정 리듬
            </div>
            <div className="text-sm text-gray-700 leading-relaxed">
              나의 감정 패턴을 시각화하여
              더 나은 내일을 준비해요
            </div>
          </div>

          <div className="bg-white/50 rounded-xl p-4">
            <div className="text-lg font-semibold text-[#2F3E46] mb-2">
              🔔 일일 리마인더
            </div>
            <div className="text-sm text-gray-700 leading-relaxed">
              자신을 돌아보는 시간을
              놓치지 않도록 알려드려요
            </div>
          </div>
        </div>

        {/* Call to Action */}
        <div className="text-center pt-4">
          <div className="text-xs text-gray-500 mb-2">
            ✨ 오늘부터 시작하세요 ✨
          </div>
          <div className="text-sm font-medium text-[#748CAB]">
            &ldquo;나만의 브라보 컬렉션&rdquo;
          </div>
        </div>
      </div>
    </div>
  )
} 
