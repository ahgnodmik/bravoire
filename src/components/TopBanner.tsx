import { useState } from "react";
// import bannerMessages from "@/data/bannerMessages.json";
// TODO: bannerMessages는 추후 JSON 등 외부 데이터로 교체 가능
const bannerMessages = [
  { text: "오늘의 칭찬을 기록해보세요! 👏" },
  { text: "매일 나만의 브라보를 남겨보세요!" },
  { text: "칭찬은 습관이 됩니다. 오늘도 한 줄!" }
];

export function TopBanner() {
  const [visible, setVisible] = useState(true);
  // For now, just use the first message. You can randomize or rotate as needed.
  const message = bannerMessages[0]?.text || "오늘의 칭찬을 기록해보세요! 👏";

  if (!visible) return null;

  return (
    <div className="w-full flex items-center justify-between bg-[#B7C9C9] text-[#2F3E46] px-4 py-3 shadow font-serif relative">
      <span>{message}</span>
      <button
        className="absolute right-2 top-1 text-xl font-bold text-[#2F3E46] hover:text-[#748CAB] focus:outline-none"
        aria-label="배너 닫기"
        onClick={() => setVisible(false)}
      >
        ×
      </button>
    </div>
  );
} 