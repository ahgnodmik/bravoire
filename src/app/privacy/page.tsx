import type { Metadata } from "next"

export const metadata: Metadata = {
  title: "개인정보처리방침",
  description: "Bravoire 개인정보처리방침. 모든 기록은 사용자 기기에만 저장되며 서버로 전송되지 않습니다.",
  alternates: { canonical: "/privacy" },
}

export default function PrivacyPage() {
  return (
    <main className="container mx-auto max-w-[750px] p-6 space-y-6">
      <h1 className="text-2xl font-bold">개인정보처리방침</h1>
      <p className="text-sm text-muted-foreground">시행일: 2026년 8월 14일</p>

      <section className="space-y-2">
        <h2 className="text-lg font-semibold">1. 수집하는 개인정보</h2>
        <p>
          Bravoire는 회원가입 없이 사용하는 앱으로, 이름·이메일 등 개인정보를 수집하지
          않습니다. 사용자가 작성한 노트와 감정 기록은 오직 사용자 기기(로컬 저장소)에만
          저장되며, 개발자 서버로 전송되지 않습니다.
        </p>
      </section>

      <section className="space-y-2">
        <h2 className="text-lg font-semibold">2. 광고 및 제3자 서비스</h2>
        <p>
          앱과 웹사이트에는 Google AdMob/AdSense 광고가 표시됩니다. Google은 광고 제공을
          위해 광고 식별자, 기기 정보 등을 수집할 수 있습니다. 자세한 내용은{" "}
          <a
            href="https://policies.google.com/privacy"
            className="underline"
            target="_blank"
            rel="noopener noreferrer"
          >
            Google 개인정보처리방침
          </a>
          을 참고하세요.
        </p>
      </section>

      <section className="space-y-2">
        <h2 className="text-lg font-semibold">3. 데이터 보관 및 삭제</h2>
        <p>
          모든 기록은 앱 삭제 시 함께 삭제됩니다. 백업이 필요한 경우 앱 내 CSV 내보내기
          기능을 이용하세요.
        </p>
      </section>

      <section className="space-y-2">
        <h2 className="text-lg font-semibold">4. 문의</h2>
        <p>
          개인정보 관련 문의: <a href="mailto:mitssum@gmail.com" className="underline">mitssum@gmail.com</a>
        </p>
      </section>
    </main>
  )
}
