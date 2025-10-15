import React from "react";
type Props = React.ButtonHTMLAttributes<HTMLButtonElement> & { variant?: "default"|"secondary"; size?: "sm"|"md"|"lg" };
export function Button({ className="", variant="default", size="md", ...props }: Props) {
  const base="inline-flex items-center justify-center rounded-xl font-medium transition border";
  const v = variant==="secondary" ? "bg-white text-neutral-800 border-neutral-300 hover:bg-neutral-50" : "bg-emerald-600 text-white border-emerald-600 hover:bg-emerald-700";
  const s = size==="sm"?"h-9 px-3 text-sm": size==="lg"?"h-11 px-5 text-base":"h-10 px-4 text-sm";
  return <button className={[base,v,s,className].join(" ")} {...props} />;
}
export default Button;
