import React from "react";
export function Card(p: React.HTMLAttributes<HTMLDivElement>) { return <div {...p} className={["rounded-2xl border border-neutral-200 bg-white",p.className].join(" ")} /> }
export function CardHeader(p: React.HTMLAttributes<HTMLDivElement>) { return <div {...p} className={["p-4",p.className].join(" ")} /> }
export function CardContent(p: React.HTMLAttributes<HTMLDivElement>) { return <div {...p} className={["p-4",p.className].join(" ")} /> }
export function CardTitle(p: React.HTMLAttributes<HTMLHeadingElement>) { return <h3 {...p} className={["text-lg font-semibold",p.className].join(" ")} /> }
