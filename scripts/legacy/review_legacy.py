"""Read-only SQLite review. Writes private review files, never edits the source."""
import argparse, collections, csv, difflib, hashlib, json, re, sqlite3, unicodedata
from pathlib import Path
from datetime import datetime, timezone

def clean(value):
    return ' '.join(unicodedata.normalize('NFC',str(value or '')).split())
def key(value):
    return ''.join(c for c in unicodedata.normalize('NFKD',clean(value).upper()) if not unicodedata.combining(c))
def digest(p): return hashlib.sha256(p.read_bytes()).hexdigest()
def write_csv(p, rows, fields):
    with p.open('w',encoding='utf-8-sig',newline='') as f:
        w=csv.DictWriter(f,fieldnames=fields,extrasaction='ignore');w.writeheader();w.writerows(rows)

def main():
    a=argparse.ArgumentParser();a.add_argument('--source',required=True);a.add_argument('--output',required=True);args=a.parse_args()
    source=Path(args.source).resolve();out=Path(args.output).resolve()
    if out==source or source in out.parents: raise ValueError('La salida debe estar separada de la base de origen')
    out.mkdir(parents=True,exist_ok=True)
    before=digest(source)
    con=sqlite3.connect(source.as_uri()+'?mode=ro',uri=True);con.row_factory=sqlite3.Row;con.execute('PRAGMA query_only=ON');con.execute('BEGIN')
    if con.execute('PRAGMA quick_check').fetchone()[0]!='ok':raise ValueError('SQLite no supera la comprobacion de integridad')
    counts={r[0]:con.execute('SELECT count(*) FROM "'+r[0]+'"').fetchone()[0] for r in con.execute("SELECT name FROM sqlite_master WHERE type='table' AND name NOT LIKE 'sqlite_%'")}
    equipment=[dict(r) for r in con.execute('SELECT e.*,c.nombre nombre_categoria FROM equipos e LEFT JOIN categorias c ON c.id=e.categoria_id')]
    grouped=[dict(r) for r in con.execute('SELECT * FROM consumibles')]
    categories=[dict(r) for r in con.execute('SELECT id,nombre,descripcion FROM categorias')]
    # Explicit allowlist: no password hashes, biometric templates, RFID identities or session IPs.
    users=[dict(r) for r in con.execute('SELECT id,codigo_institucional,nom_comp,nombre,apellido,email,telefono,rol,programa_academico,activo,fecha_registro FROM usuarios')]
    serials=collections.defaultdict(list)
    for row in equipment:
        if clean(row['numero_serie']):serials[key(row['numero_serie'])].append(row['id'])
    duplicates={s:ids for s,ids in serials.items() if len(ids)>1}
    rows=[]
    for source_table,items in [('equipos',equipment),('consumibles',grouped)]:
        for item in items:
            name=clean(item['nombre']);issues=[]
            candidates=[]
            if source_table=='consumibles':
                for eq in equipment:
                    score=difflib.SequenceMatcher(None,key(name),key(eq['nombre'])).ratio()
                    if score>=.60:candidates.append((round(score,3),eq['id'],eq['codigo_interno']))
                candidates=sorted(candidates,reverse=True)[:3]
                if candidates:issues.append('POSIBLE_COINCIDENCIA_CON_EQUIPOS')
                issues.append('CONFIRMAR_CATEGORIA_Y_RETORNO')
                issues.append('CONFIRMAR_UNIDAD_O_KIT') if re.search(r'\bKIT\b|\bPIEZAS\b|\bUNIDADES\b',key(name)) else None
                category='';returnable='';tracking='QUANTITY';quantity=item['cantidad_total']
                if any(word in key(name) for word in ['MULTIMETRO','GENERADOR DE SE','OSCILOSC','BANCO ','IMPRESORA 3D','ESTACION DE SOLDADURA']): category='EQUIPO';returnable='SI'
                elif any(word in key(name) for word in ['CABLE','PROTOBOARD','ALICATE','PISTA ']):category='EXTRA';returnable='SI'
                if 'TRASLAD' in key(name):issues.append('UBICACION_DISTINTA_MENCIONADA_EN_NOMBRE')
                if 'DESENSAMBLADO' in key(name):issues.append('REVISAR_CONDICION_Y_COMPONENTES')
                if not item['activo']:issues.append('INACTIVO_NO_EQUIVALE_A_BAJA')
                serial=None;code=f'LEG-C-{item["id"]:04d}';state='SIN_ESTADO_OPERATIVO'
            else:
                category='EQUIPO';returnable='SI';tracking='INDIVIDUAL';quantity=1;serial=clean(item['numero_serie']) or None
                code=clean(item['codigo_interno']);state=item['estado']
                if key(serial) in duplicates:issues.append('SERIE_REPETIDA_CON_CODIGOS_DISTINTOS')
                if state=='BAJA' and not item['fecha_baja']:issues.append('BAJA_SIN_FECHA_NI_PROCESO_HISTORICO')
                if state=='MANTENIMIENTO':issues.append('MANTENIMIENTO_SIN_ORDEN_HISTORICA')
                if not item['ubicacion']:issues.append('LABORATORIO_PENDIENTE')
            if len(name)>180:issues.append('NOMBRE_SUPERA_180_CONSERVAR_COMPLETO_EN_DESCRIPCION')
            rows.append({'origen_tabla':source_table,'origen_id':item['id'],'codigo_propuesto':code,'nombre_original':name,'categoria_original':clean(item.get('nombre_categoria') or item.get('categoria')),'categoria_propuesta':category,'retornable_propuesto':returnable,'seguimiento_propuesto':tracking,'cantidad_origen':quantity,'estado_original':state,'serie_original':serial or '', 'candidatos_equipo':'; '.join(f'id={i}/codigo={code}/similitud={score}' for score,i,code in candidates),'pendientes':'; '.join(issues),'sede_confirmada':'','laboratorio_confirmado':'','decision_importar':'PENDIENTE','observacion_decision':''})
    user_rows=[]
    for u in users:
        name=clean(u['nom_comp']) or clean(f'{u["nombre"] or ""} {u["apellido"] or ""}')
        email=clean(u['email']).lower() or None
        if email and not re.fullmatch(r'[^\s@]+@[^\s@]+\.[^\s@]+',email):email=None
        u['nombre_depurado']=name;u['correo_depurado']=email
        missing=['cedula','establecer_contrasena','confirmar_sede']
        if not email:missing.append('correo')
        if u['rol']=='ADMIN':missing.append('confirmar_identidad_administrador')
        u['pendientes']=missing
        user_rows.append({'origen_id':u['id'],'codigo':clean(u['codigo_institucional']).upper(),'nombre':name,'correo':email or '', 'rol_original':u['rol'],'programa_original':clean(u['programa_academico']),'estado_destino':'PENDIENTE_SIN_ACCESO','campos_pendientes':'; '.join(missing)})
    con.close()
    if before!=digest(source):raise ValueError('La base de origen cambio durante la revision; repetir sobre copia consistente')
    payload={'sourceName':source.name,'sourceSha256':before,'reviewedAt':datetime.now(timezone.utc).isoformat(),'counts':counts,'users':users,'equipment':equipment,'groupedInventory':grouped,'categories':categories}
    (out/'payload.json').write_text(json.dumps(payload,ensure_ascii=False,indent=2),encoding='utf-8')
    write_csv(out/'inventario_revision.csv',rows,list(rows[0]))
    write_csv(out/'usuarios_pendientes.csv',user_rows,list(user_rows[0]))
    summary={'sourceUnchanged':True,'sourceSha256':before,'counts':counts,'inventorySourceRows':len(rows),'serialDuplicates':duplicates,'possibleInventoryOverlapRows':sum(bool(r['candidatos_equipo']) for r in rows),'inventoryNamesOver180':sum(len(r['nombre_original'])>180 for r in rows),'usersMissingDocument':len(users),'usersMissingValidEmail':sum(not u['correo_depurado'] for u in users),'decisionsPending':['laboratorios_y_asignacion_de_inventario','relacion_entre_equipos_y_consumibles','clasificacion_consumible_o_retornable','unidades_de_kits','identidad_administrador','tratamiento_de_estados_heredados']}
    (out/'resumen.json').write_text(json.dumps(summary,ensure_ascii=False,indent=2),encoding='utf-8')
    print(json.dumps(summary,ensure_ascii=True,indent=2))

if __name__=='__main__':main()
