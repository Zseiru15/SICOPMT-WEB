"use client";
import { useState } from "react";
import { SelectField } from "@/components/ui/select-field";

type Props = {
 sites: { code: string; name: string }[];
 laboratories: { siteCode: string; code: string; name: string }[];
 showSites: boolean;
 showLaboratories: boolean;
 selectedSite: string;
 selectedLaboratory: string;
};
export function InventoryLocationFilters({ sites, laboratories, showSites, showLaboratories, selectedSite, selectedLaboratory }: Props) {
 const [site,setSite] = useState(selectedSite);
 const [laboratory,setLaboratory] = useState(selectedLaboratory);
 const options = laboratories.filter(item => !site || item.siteCode === site);
 return <>
  {showSites && <SelectField id="inventory-site" name="sede" label="Sede" value={site} onChange={event => { setSite(event.target.value); setLaboratory(""); }}><option value="">Todas las sedes</option>{sites.map(item => <option key={item.code} value={item.code}>{item.name}</option>)}</SelectField>}
  {showLaboratories && <SelectField id="inventory-laboratory" name="laboratorio" label="Laboratorio" value={laboratory} onChange={event => setLaboratory(event.target.value)}><option value="">Todos los laboratorios</option>{options.map(item => <option key={JSON.stringify([item.siteCode,item.code])} value={JSON.stringify([item.siteCode,item.code])}>{item.name}{showSites ? ` · ${item.siteCode}` : ""}</option>)}</SelectField>}
 </>;
}
