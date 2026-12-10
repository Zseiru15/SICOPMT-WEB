import {InventoryInputError} from "./validation";
export const IMPORT_HEADERS=["codigo","nombre","categoria","subcategoria","seguimiento","retornable","unidad","cantidad","marca","modelo","descripcion","existencia_minima","fecha_adquisicion","codigo_fabricante","fecha_fabricacion","fecha_vencimiento","series"] as const;
export const MAX_IMPORT_BYTES=8*1024*1024,MAX_IMPORT_ROWS=5000,MAX_IMPORT_UNITS=5000;
export type ImportRecord={line:number;values:Record<string,string>};
/** RFC 4180 quoting, including embedded newlines, with Excel's comma/semicolon separators. */
export function parseInventoryCsv(source:string):ImportRecord[]{
 const text=source.replace(/^\uFEFF/,"");
 if(new TextEncoder().encode(text).length>MAX_IMPORT_BYTES)throw new InventoryInputError("El CSV debe pesar como máximo 8 MB.");
 if(text.includes("\u0000"))throw new InventoryInputError("El archivo contiene caracteres no válidos.");
 const firstLine=text.split(/\r?\n/,1)[0],delimiter=firstLine.includes(";")?";":",";
 const rows:{line:number;cells:string[]}[]=[];let cells:string[]=[],cell="",quoted=false,closed=false,line=1,start=1;
 const pushRow=()=>{cells.push(cell);if(cells.some(value=>value.trim()))rows.push({line:start,cells});cells=[];cell="";closed=false;start=line+1;if(rows.length>MAX_IMPORT_ROWS+1)throw new InventoryInputError("El archivo admite hasta 5.000 recursos por carga.");};
 for(let i=0;i<text.length;i++){const ch=text[i];
 if(quoted){if(ch==='"'){if(text[i+1]==='"'){cell+='"';i++;}else{quoted=false;closed=true;}}else{cell+=ch;if(ch==='\n')line++;}continue;}
 if(ch==='"'){if(cell||closed)throw new InventoryInputError(`Comillas inválidas en la línea ${line}.`);quoted=true;continue;}
 if(ch===delimiter){cells.push(cell);cell="";closed=false;continue;}
 if(ch==='\r'||ch==='\n'){if(ch==='\r'&&text[i+1]==='\n')i++;pushRow();line++;continue;}
 if(closed)throw new InventoryInputError(`Hay texto fuera de comillas en la línea ${line}.`);
 if(ch==='\u0000')throw new InventoryInputError("El archivo contiene caracteres no válidos.");cell+=ch;
 }
 if(quoted)throw new InventoryInputError("El archivo tiene comillas sin cerrar.");
 if(cell||cells.length)pushRow();
 const header=rows.shift()?.cells.map(value=>value.trim().toLowerCase());
 if(!header||header.length!==IMPORT_HEADERS.length||new Set(header).size!==header.length||IMPORT_HEADERS.some(name=>!header.includes(name)))throw new InventoryInputError("Las columnas no coinciden con la plantilla. Descarga una plantilla nueva y conserva sus encabezados.");
 if(!rows.length)throw new InventoryInputError("La plantilla no tiene recursos. Completa al menos una fila.");
 return rows.map(row=>{if(row.cells.length!==header.length)throw new InventoryInputError(`La línea ${row.line} tiene ${row.cells.length} columnas; se esperaban ${header.length}.`);return {line:row.line,values:Object.fromEntries(header.map((key,index)=>[key,row.cells[index].trim().normalize("NFC")]))};});
}
