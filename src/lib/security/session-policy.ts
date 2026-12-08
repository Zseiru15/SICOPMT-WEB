// Política compartida; el tick visual del reloj no provoca solicitudes ni compilaciones.
export const SESSION_SECONDS = 8 * 60 * 60;
export const SESSION_WARNING_SECONDS = 5 * 60;
export function sessionUrgency(seconds: number): "green" | "blue" | "yellow" | "orange" | "red" {
 if (seconds > 4 * 3600) return "green";
 if (seconds > 3600) return "blue";
 if (seconds > 15 * 60) return "yellow";
 if (seconds > SESSION_WARNING_SECONDS) return "orange";
 return "red";
}
export function formatSessionTime(seconds: number): string {
 const remaining = Math.max(0,Math.ceil(seconds));
 return [Math.floor(remaining/3600),Math.floor(remaining/60)%60,remaining%60].map(value => String(value).padStart(2,"0")).join(":");
}
