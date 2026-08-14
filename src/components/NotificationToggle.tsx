"use client"

import { useState, useEffect, useRef } from "react"
import { Bell, BellOff } from "lucide-react"
import { Button } from "@/components/ui/button"
import { NotificationSettings } from "@/types/bravo"
import { Switch } from "@/components/ui/switch"

interface NotificationToggleProps {
  settings: NotificationSettings
  onSettingsChange: (settings: NotificationSettings) => void
}

export function NotificationToggle({ settings, onSettingsChange }: NotificationToggleProps) {
  const [isOpen, setIsOpen] = useState(false)
  const [tempTime, setTempTime] = useState(settings.time)
  const notificationTimeoutRef = useRef<NodeJS.Timeout | null>(null)

  useEffect(() => {
    setTempTime(settings.time)
  }, [settings.time])

  // 알림 권한 요청
  const requestNotificationPermission = async () => {
    if (typeof window === "undefined" || !("Notification" in window)) return false;
    const permission = await Notification.requestPermission();
    if (permission !== "granted") {
      alert("알림 권한이 필요합니다.");
      return false;
    }
    return true;
  };

  // 알림 예약 (setTimeout, 1회성)
  const scheduleBravoNotification = (time: string) => {
    if (notificationTimeoutRef.current) {
      clearTimeout(notificationTimeoutRef.current);
    }
    if (typeof window === "undefined" || !("Notification" in window)) return;
    const [hour, minute] = time.split(":").map(Number);
    const now = new Date();
    const target = new Date();
    target.setHours(hour, minute, 0, 0);
    if (target < now) target.setDate(target.getDate() + 1);
    const delay = target.getTime() - now.getTime();
    notificationTimeoutRef.current = setTimeout(() => {
      new Notification("오늘의 브라보 시간이에요!", {
        body: "오늘 나에게 박수를 보내줄 일을 기록해보세요 👏"
      });
      // 실제 서비스에서는 반복 예약 필요
    }, delay);
  };

  // 알림 설정이 변경될 때 예약
  useEffect(() => {
    if (settings.enabled) {
      requestNotificationPermission().then((granted) => {
        if (granted) {
          scheduleBravoNotification(settings.time);
        }
      });
    } else {
      if (notificationTimeoutRef.current) {
        clearTimeout(notificationTimeoutRef.current);
      }
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [settings.enabled, settings.time]);

  const handleToggle = () => {
    onSettingsChange({
      ...settings,
      enabled: !settings.enabled
    })
  }

  const handleTimeChange = (time: string) => {
    setTempTime(time)
  }

  const handleSaveTime = () => {
    onSettingsChange({ ...settings, time: tempTime })
    setIsOpen(false)
  }

  const handleCancel = () => {
    setTempTime(settings.time)
    setIsOpen(false)
  }

  // TODO: 설정된 시간에 푸쉬알림 발송 로직은 서비스워커/백엔드 연동 필요

  return (
    <div className="flex items-center justify-between py-2 px-2 bg-gray-50 rounded-lg mb-2">
      <div className="flex flex-col gap-0.5">
        <span className="text-sm font-semibold text-[#2F3E46]">일일 알림</span>
        <span className="text-xs text-gray-500">
          {settings.enabled 
            ? `매일 ${settings.time}에 알림을 받아요` 
            : '매일 저녁, 나의 칭찬을 기록하도록 알려드려요'
          }
        </span>
      </div>
      <div className="flex items-center gap-2">
        {settings.enabled && (
          <button
            type="button"
            onClick={() => setIsOpen(true)}
            className="text-xs px-2 py-1 rounded border border-gray-200 bg-white hover:bg-gray-100 shadow-sm"
            style={{ minWidth: 56 }}
          >
            {settings.time}
          </button>
        )}
        <Switch
          checked={settings.enabled}
          onCheckedChange={handleToggle}
          className="ml-2"
        />
      </div>
      {isOpen && (
        <div className="fixed inset-0 z-50 flex items-center justify-center bg-black/30">
          <div className="bg-white rounded-xl shadow-xl p-4 min-w-[220px] max-w-[90vw] flex flex-col items-stretch">
            <h3 className="text-sm font-bold text-[#2F3E46] mb-2">알림 시간 설정</h3>
            <input
              type="time"
              value={tempTime}
              onChange={(e) => handleTimeChange(e.target.value)}
              className="border border-gray-300 rounded px-2 py-1 text-sm w-full mb-3 focus:ring-2 focus:ring-[#748CAB] focus:border-[#748CAB]"
            />
            <div className="flex gap-2 justify-end">
              <button onClick={handleCancel} className="px-3 py-1 text-xs rounded bg-gray-100 hover:bg-gray-200 border border-gray-200">취소</button>
              <button onClick={handleSaveTime} className="px-3 py-1 text-xs rounded bg-[#748CAB] text-white hover:bg-[#5A6C8F] shadow">저장</button>
            </div>
          </div>
        </div>
      )}
    </div>
  )
} 