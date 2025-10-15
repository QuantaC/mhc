import React from "react";
export function Switch({ checked, onCheckedChange }: { checked: boolean; onCheckedChange: (v:boolean)=>void }) {
  return (
    <button type="button" role="switch" aria-checked={checked}
      onClick={()=>onCheckedChange(!checked)}
      className={["h-6 w-10 rounded-full border transition", checked?"bg-emerald-600 border-emerald-600":"bg-neutral-200 border-neutral-300"].join(" ")}>
      <span className={["block h-5 w-5 bg-white rounded-full shadow transform transition", checked?"translate-x-4":"translate-x-0"].join(" ")} />
    </button>
  );
}
