import * as React from "react"
import { cn } from "@/lib/utils"

export interface TextareaProps
  extends React.TextareaHTMLAttributes<HTMLTextAreaElement> {}

export const Textarea = React.forwardRef<
  HTMLTextAreaElement,
  React.TextareaHTMLAttributes<HTMLTextAreaElement>
>(({ className, ...props }, ref) => {
  const innerRef = React.useRef<HTMLTextAreaElement>(null)

  // Allow parent ref to access the textarea
  React.useImperativeHandle(ref, () => innerRef.current as HTMLTextAreaElement)

  const handleInput = (e: React.FormEvent<HTMLTextAreaElement>) => {
    const target = e.currentTarget
    target.style.height = "auto"
    target.style.height = target.scrollHeight + "px"
    if (props.onInput) props.onInput(e)
  }

  React.useEffect(() => {
    if (innerRef.current) {
      innerRef.current.style.height = "auto"
      innerRef.current.style.height = innerRef.current.scrollHeight + "px"
    }
  }, [])

  return (
    <textarea
      ref={innerRef}
      className={cn(
        "min-h-[44px] px-4 py-2 text-base md:text-lg font-serif rounded-lg border border-input bg-background shadow-sm placeholder:text-muted-foreground focus:outline-none focus:ring-2 focus:ring-primary focus:border-primary resize-none",
        className
      )}
      onInput={handleInput}
      {...props}
    />
  )
})
Textarea.displayName = "Textarea" 