/** Quote every cell, preserve Unicode, and prevent spreadsheet formula execution. */
export function csvCell(value:string|number|null){
 let text=String(value??"").replace(/\u0000/g,"");
 if(/^[\s\u0000-\u001f]*[=+@-]/u.test(text)||/^[\t\r\n]/u.test(text))text="'"+text;
 return '"'+text.replace(/"/g,'""')+'"';
}
export function csvRow(values:(string|number|null)[]){return values.map(csvCell).join(";")+"\r\n";}
