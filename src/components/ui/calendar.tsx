"use client"

import * as React from "react"
import { ChevronLeft, ChevronRight } from "lucide-react"
import { DayPicker } from "react-day-picker"

import { cn } from "@/lib/utils"
import { buttonVariants } from "@/components/ui/button"
import { BravoNote } from "@/types/bravo"

export type CalendarProps = React.ComponentProps<typeof DayPicker> & {
  notes?: BravoNote[]
}

export function Calendar(props: any) {
  // react-day-picker의 classNames 확장 지원
  return <DayPicker {...props} />
}

// CSS 예시 (globals.css 등)
// .rdp-today-custom { border: 1.5px solid #748CAB !important; background: #f0f4fa !important; }
// .rdp-hasnote-custom { background: #e6f7e6 !important; color: #2F3E46 !important; font-weight: bold; }
// .rdp-selected-custom { background: #748CAB !important; color: #fff !important; }
// .rdp-day:not(.rdp-selected-custom):not(.rdp-today-custom):not(.rdp-hasnote-custom):hover { background: #f3f3f3; }

Calendar.displayName = "Calendar" 