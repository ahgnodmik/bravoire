import * as React from "react";

export interface SwitchProps extends React.InputHTMLAttributes<HTMLInputElement> {
  checked: boolean;
  onCheckedChange: (checked: boolean) => void;
  className?: string;
}

export const Switch = React.forwardRef<HTMLInputElement, SwitchProps>(
  ({ checked, onCheckedChange, className = "", ...props }, ref) => {
    return (
      <label className={`relative inline-flex items-center cursor-pointer ${className}`}>
        <input
          type="checkbox"
          checked={checked}
          onChange={e => onCheckedChange(e.target.checked)}
          ref={ref}
          className="sr-only peer"
          {...props}
        />
        <span
          className="w-10 h-6 bg-gray-300 rounded-full peer-checked:bg-[#748CAB] transition-colors duration-200 block"
        ></span>
        <span
          className="absolute left-1 top-1 w-4 h-4 bg-white rounded-full shadow peer-checked:translate-x-4 transition-transform duration-200 block"
        ></span>
      </label>
    );
  }
);
Switch.displayName = "Switch"; 