import React from "react";
type Props = React.HTMLAttributes<HTMLSpanElement> & { variant?: "secondary"|"outline" };
export function Badge({ className="", variant="secondary", ...props }: Props) {
  const v = variant==="outline" ? "border border-neutral-300 text-neutral-700 bg-white" : "bg-amber-100 text-amber-900 border border-amber-200";
  return <span {...props} className={["inline-flex items-center px-2 py-0.5 rounded-full text-xs",v,className].join(" ")} />;
}
