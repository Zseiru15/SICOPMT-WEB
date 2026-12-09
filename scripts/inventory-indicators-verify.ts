import assert from "node:assert/strict";
import {inventoryIndicators as indicators,type IndicatorInput} from "../src/lib/inventory/indicators";
import {inventoryIndicatorDates} from "../src/lib/inventory/indicator-dates";
const now=new Date("2026-12-08T17:00:00Z");
const base:IndicatorInput={active:true,available:10,minimumStock:2};
const read=(input:Partial<IndicatorInput>,at=now)=>indicators({...base,...input},at);
assert.deepEqual(read({}),[]);
assert.equal(read({available:0})[0].label,"Sin disponibilidad");
assert.equal(read({available:null}).length,0);
assert.equal(read({available:1,minimumStock:null}).length,0);
assert.equal(read({available:0.1+0.2,minimumStock:0.3})[0].label,"Existencias bajas");
assert.equal(read({available:0.301,minimumStock:0.3}).length,0);
assert.deepEqual(read({active:false,available:0,expiresAt:"2020-01-01"}),[]);
assert.equal(read({expiresAt:"2026-12-08"},new Date("2026-12-09T03:00:00Z"))[0].label,"Recurso vence hoy");
assert.equal(read({expiresAt:"2026-12-08"},new Date("2026-12-09T05:00:00Z"))[0].label,"Recurso vencido");
assert.equal(read({expiresAt:"2027-01-07"})[0].label,"Recurso vence en 30 días");
assert.equal(read({expiresAt:"2027-01-08"}).length,0);
assert.equal(read({expiresAt:"invalid",maintenanceDueAt:"invalid"}).length,0);
const earliest=read({expiresAt:"2026-12-15",lotExpiresAt:"2026-12-10",unitExpiresAt:"2026-12-09"});
assert.equal(earliest.length,1);assert.equal(earliest[0].label,"Unidad vence en 1 día");
assert.equal(read({maintenanceDueAt:now.toISOString()})[0].tone,"danger");
assert.equal(read({maintenanceDueAt:new Date(+now+7*86400000).toISOString()})[0].label,"Mantenimiento próximo");
assert.equal(read({maintenanceDueAt:new Date(+now+7*86400000+1).toISOString()}).length,0);
assert.match(read({maintenanceDueAt:"2026-12-10T00:00:00Z",unitMaintenanceDueAt:"2026-12-07T00:00:00Z"})[0].description,/^Unidad:/);
assert.equal(read({available:0,expiresAt:"2020-01-01",maintenanceDueAt:now.toISOString()}).length,3);

// Validate permission short circuits and the exact scoped, aggregated query contract.
async function verifyQueries(){
const queries:{unit?:unknown;lot?:unknown}={};
let calls=0;
const fake={resourceUnit:{groupBy:async(query:unknown)=>{queries.unit=query;calls++;return [{resourceCode:"R1",_min:{expiresAt:new Date("2026-12-09"),maintenanceDueAt:null}}];}},resourceLot:{groupBy:async(query:unknown)=>{queries.lot=query;calls++;return [{resourceCode:"R1",_min:{expiresAt:new Date("2026-12-10")}}];}}} as unknown as Parameters<typeof inventoryIndicatorDates>[0];
const scope={laboratorySiteCode:"YOPAL",laboratoryCode:"ELEC-01"};
assert.equal((await inventoryIndicatorDates(fake,["R1"],scope,false,true)).size,0);assert.equal(calls,0);
assert.equal((await inventoryIndicatorDates(fake,[],scope,true,true)).size,0);assert.equal(calls,0);
const unitOnly=await inventoryIndicatorDates(fake,["R1"],scope,true,false);
assert.equal(calls,1);assert.equal(unitOnly.get("R1")?.lotExpiresAt,null);
assert.equal(unitOnly.get("R1")?.unitExpiresAt,"2026-12-09");
const all=await inventoryIndicatorDates(fake,["R1"],scope,true,true);
assert.equal(calls,3);assert.equal(all.get("R1")?.lotExpiresAt,"2026-12-10");
const operational={AND:[scope,{OR:[{available:{gt:0}},{onLoan:{gt:0}},{inMaintenance:{gt:0}},{inTransit:{gt:0}}]}]};
assert.deepEqual(queries.unit,{by:["resourceCode"],where:{resourceCode:{in:["R1"]},active:true,existencias:{some:operational}},_min:{expiresAt:true,maintenanceDueAt:true}});
assert.deepEqual(queries.lot,{by:["resourceCode"],where:{resourceCode:{in:["R1"]},existencias_existencias_lote_codigoTolotes_recursos:{some:operational}},_min:{expiresAt:true}});
console.log("Indicadores: reglas de existencias, fechas de Colombia, prioridad, permisos y consultas agrupadas correctos.");

}
verifyQueries().catch(error=>{console.error(error);process.exitCode=1;});
