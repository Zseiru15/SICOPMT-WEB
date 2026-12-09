import type { InventoryIndicator } from "./indicators";
export type DetailSection="general"|"imagenes"|"existencias"|"movimientos";
export type StockDetail={id:number;location:string;lot:string;unitCode:string;available:string;onLoan:string;maintenance:string;transit:string;retired:string;consumed:string;unit:string;attention:InventoryIndicator[]};
export type MovementDetail={id:number;type:string;quantity:string;unit:string;createdAt:string;actor:string;role:string;location:string;lot:string;unitCode:string;reason:string;operationId:number;reference:string};
export type ImageDetail={id:number;name:string;url:string;createdAt:string};
export type ResourceDetailResponse={section:DetailSection;nextCursor:number|null;general?:Record<string,string>;stocks?:StockDetail[];movements?:MovementDetail[];images?:ImageDetail[]};
