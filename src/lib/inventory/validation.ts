export class InventoryInputError extends Error {}
export function fail(message:string):never{throw new InventoryInputError(message);}
export function text(input:Record<string,string>,key:string,maximum:number,required=false){
 const value=(input[key]??"").trim().normalize("NFC");
 if((required&&!value)||value.length>maximum)fail(`Revisa el campo ${key}: es obligatorio o supera ${maximum} caracteres.`);
 return value;
}
export function date(input:Record<string,string>,key:string){
 const value=text(input,key,10);if(!value)return null;
 if(!/^\d{4}-\d{2}-\d{2}$/.test(value))fail("Revisa las fechas ingresadas.");
 const result=new Date(value+"T00:00:00.000Z");
 if(Number.isNaN(result.getTime())||result.toISOString().slice(0,10)!==value)fail("Una de las fechas no es válida.");
 return result;
}
export function positiveQuantity(value:string){if(!/^\d{1,11}(?:\.\d{1,3})?$/.test(value)||Number(value)<=0)fail("La cantidad debe ser positiva y admitir como máximo tres decimales.");return value;}
export function requestToken(value:string){if(!/^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i.test(value))fail("Actualiza el formulario e intenta de nuevo.");return value;}
