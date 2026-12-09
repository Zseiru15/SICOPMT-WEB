export const EXPIRY_WARNING_DAYS=30;
export const MAINTENANCE_WARNING_DAYS=7;
export type InventoryIndicator={kind:"stock"|"expiry"|"maintenance";tone:"warning"|"danger";label:string;description:string};
export type IndicatorInput={active:boolean;available:number|null;minimumStock:number|null;expiresAt?:string|null;maintenanceDueAt?:string|null;lotExpiresAt?:string|null;unitExpiresAt?:string|null;unitMaintenanceDueAt?:string|null};
const DAY=86400000;
function dayInColombia(now:Date){const parts=new Intl.DateTimeFormat("en-CA",{timeZone:"America/Bogota",year:"numeric",month:"2-digit",day:"2-digit"}).formatToParts(now);const value=(type:string)=>parts.find(part=>part.type===type)!.value;return `${value("year")}-${value("month")}-${value("day")}`;}
function calendarDay(value:string){const date=value.slice(0,10);const timestamp=Date.parse(date+"T00:00:00Z");return Number.isNaN(timestamp)?null:Math.floor(timestamp/DAY);}
function readableDate(value:string){return new Intl.DateTimeFormat("es-CO",{timeZone:"UTC",dateStyle:"medium"}).format(new Date(value.slice(0,10)+"T00:00:00Z"));}
export function inventoryIndicators(input:IndicatorInput,now=new Date()):InventoryIndicator[]{
 if(!input.active)return [];
 const result:InventoryIndicator[]=[];
 if(input.available!==null&&Number.isFinite(input.available)){
  if(input.available<=0)result.push({kind:"stock",tone:"danger",label:"Sin disponibilidad",description:"No hay unidades disponibles dentro de la ubicación y el alcance seleccionados."});
  else if(input.minimumStock!==null&&input.minimumStock>0&&Math.round(input.available*1000)<=Math.round(input.minimumStock*1000))result.push({kind:"stock",tone:"warning",label:"Existencias bajas",description:`Disponible: ${input.available}. Mínimo configurado para el recurso: ${input.minimumStock}. Comparación dentro de la ubicación seleccionada.`});
 }
 const today=calendarDay(dayInColombia(now))!;
 const expiries=[{value:input.expiresAt,source:"Recurso"},{value:input.lotExpiresAt,source:"Lote"},{value:input.unitExpiresAt,source:"Unidad"}].flatMap(item=>{if(!item.value)return [];const day=calendarDay(item.value);return day!==null?[{...item,value:item.value,days:day-today}]:[];}).filter(item=>item.days<=EXPIRY_WARNING_DAYS).sort((a,b)=>a.days-b.days);
 const expiry=expiries[0];
 if(expiry)result.push({kind:"expiry",tone:expiry.days<0?"danger":"warning",label:expiry.days<0?`${expiry.source} vencido`:expiry.days===0?`${expiry.source} vence hoy`:`${expiry.source} vence en ${expiry.days} día${expiry.days===1?"":"s"}`,description:`Vencimiento: ${readableDate(expiry.value)}. Se muestra la fecha más urgente del recurso, sus lotes o unidades visibles. La fecha de vencimiento es válida durante todo ese día en Colombia.`});
 const maintenance=[{value:input.maintenanceDueAt,source:"Recurso"},{value:input.unitMaintenanceDueAt,source:"Unidad"}].flatMap(item=>{if(!item.value)return [];const timestamp=Date.parse(item.value);return Number.isFinite(timestamp)?[{...item,value:item.value,timestamp}]:[];}).filter(item=>item.timestamp-now.getTime()<=MAINTENANCE_WARNING_DAYS*DAY).sort((a,b)=>a.timestamp-b.timestamp)[0];
 if(maintenance){const due=maintenance.timestamp<=now.getTime(),date=new Intl.DateTimeFormat("es-CO",{timeZone:"America/Bogota",dateStyle:"medium",timeStyle:"short"}).format(new Date(maintenance.timestamp));result.push({kind:"maintenance",tone:due?"danger":"warning",label:due?"Mantenimiento pendiente":"Mantenimiento próximo",description:`${maintenance.source}: ${date}. Se muestra la fecha de mantenimiento más urgente configurada para el recurso o sus unidades visibles.`});}
 return result;
}
