# SICOPMT WEB

Aplicación web para el control de inventario, trazabilidad de uso y programación de mantenimiento de los laboratorios de la Facultad de Ciencias Naturales e Ingeniería de UNISANGIL Yopal.

## Estado inicial

Proyecto generado con `create-next-app`: Next.js, React, TypeScript, Tailwind CSS, ESLint y App Router. La entrada principal abre la vista de login en `/login`. La guía de identidad visual se conserva en `/diseno`, con ejemplos de los componentes compartidos. Ninguna de estas vistas autentica usuarios ni guarda registros todavía.

## Ejecutar en desarrollo

Desde PowerShell:

```powershell
Set-Location -LiteralPath 'C:\xampp\htdocs\Proyecto_de_grado\SICOPMT WEB'
npm install
npm run dev
```

Abrir http://localhost:3000. Si las dependencias ya están instaladas, basta con `npm run dev`.

La carpeta está dentro de `htdocs` por organización. La aplicación se ejecuta con Node.js y Next.js; Apache y MySQL de XAMPP no son necesarios para esta plantilla.

## Estructura generada

```text
SICOPMT WEB/
├── public/                 Recursos estáticos: imágenes, iconos y SVG
├── src/
│   └── app/
│       ├── favicon.ico     Icono de la aplicación
│       ├── globals.css     Estilos globales y Tailwind CSS
│       ├── layout.tsx      Estructura compartida por las páginas
│       └── page.tsx        Página inicial: ruta /
├── .gitignore              Archivos excluidos del control de versiones
├── eslint.config.mjs       Reglas de revisión del código
├── next-env.d.ts           Tipos generados por Next.js
├── next.config.ts          Configuración de Next.js
├── package.json            Dependencias y comandos
├── package-lock.json       Versiones resueltas por npm
├── tsconfig.json           Configuración de TypeScript y alias @/*
├── README.md               Guía original de Next.js
└── LEEME.md                Esta guía
```

`node_modules/` contiene las dependencias instaladas y `.next/` contiene archivos generados al ejecutar o compilar. No se editan manualmente ni se guardan en Git.

Para añadir una ruta se crea una carpeta dentro de `src/app` con su propio `page.tsx`. Por ejemplo, `src/app/inventario/page.tsx` corresponde a `/inventario`. Estas rutas todavía no están implementadas.

## Comandos

```powershell
npm run dev     # Servidor de desarrollo
npm run lint    # Revisión con ESLint
npm run build   # Compilación para producción
npm run start   # Servidor de producción, después de build
```

## Integraciones acordadas para los siguientes pasos

Prisma ORM 7 y el adaptador PostgreSQL ya están integrados. La conexión real se configura con DATABASE_URL en el archivo .env local. Auth.js, Zod, Vitest, Playwright, PWA y Docker Compose siguen pendientes.

Los documentos de la propuesta se conservan localmente en `documentation/`. El sistema de escritorio y el SDK permanecen separados en `..\SICOPMT`.

## Base visual y reutilización

- Los colores y medidas se definen en `src/app/globals.css`. La paleta es una propuesta propia; no representa un manual oficial de marca.
- `src/components/ui/` contiene Button, Badge, Panel, TextField, Notice e Icon. Sus estilos compartidos están en `ui.module.css`.
- `src/components/design/` contiene las demostraciones de la guía, separadas de los componentes de uso general.
- `src/app/diseno/page.module.css` define únicamente la distribución de la guía visual. La tipografía base es Geist, con tema oscuro predeterminado.
- Las nuevas pantallas deben usar los componentes y colores semánticos existentes. Se crea un componente compartido cuando representa un patrón real; las reglas específicas de cada módulo permanecen en ese módulo.
- Al desarrollar los módulos, las reglas de negocio se centralizarán por dominio en `src/features/`: servicios para operaciones, esquemas Zod para validación y tipos compartidos. Estas carpetas se crearán cuando se implemente cada módulo.
- Las páginas y formularios llamarán a los mismos servicios. Las transacciones, permisos y restricciones de disponibilidad se verificarán en el servidor; el navegador no será la autoridad de estas reglas.
- La estructura PostgreSQL está creada en sicopmt_web; los servicios de préstamos y mantenimiento siguen pendientes. Los formularios de la guía solo demuestran apariencia, estados y validación nativa del navegador.

## Pantallas disponibles

- `/`: redirige a `/login`.
- `/login`: vista previa del inicio de sesión. Incluye código o correo institucional, contraseña y control de visibilidad. Se reutilizan Button, TextField, Icon y Notice. No se envían ni almacenan credenciales y no se crean sesiones; Auth.js sigue pendiente.
- `/diseno`: guía visual conservada con paleta, componentes y criterios de diseño.
- `src/components/brand.tsx`: marca compartida por login y guía.
- `TextField` admite `endAdornment` para controles complementarios, como mostrar u ocultar una contraseña, sin duplicar la estructura del campo.

La recuperación de contraseña y el acceso real se incorporarán al configurar la autenticación. No hay cuentas de prueba ni un backend de login en esta etapa.

## PostgreSQL y Prisma

Para esta etapa de desarrollo se utilizará el usuario local `postgres` y la base `sicopmt_web`, ya creada desde la sesión conectada de pgAdmin. No se crea un usuario personalizado ni se restablece automáticamente la contraseña de postgres.

1. En `.env`, completa `POSTGRES_PASSWORD` con la contraseña del usuario configurado. `POSTGRES_USER` queda en `postgres` y `POSTGRES_DATABASE` en `sicopmt_web`.
2. Ejecuta `npm run db:setup`. Valida la conexión, genera `DATABASE_URL`, aplica únicamente las migraciones de estructura, sin cargar catálogos ni usuarios.
3. Ejecuta `npm run db:check` y `npm run db:verify` para comprobar consultas y una transacción de prueba que se revierte sin dejar usuarios de prueba.
4. Reinicia Next.js después de modificar la conexión.

La sesión guardada en pgAdmin no proporciona automáticamente sus credenciales a Next.js. La contraseña sigue siendo necesaria. Para otra base o credenciales futuras se modifica `.env`, sin cambiar los componentes ni servicios.

Los módulos del servidor importan la conexión compartida desde `@/lib/db`. El esquema contiene las 40 tablas descritas al final de esta guía; la aplicación todavía no expone los procesos de negocio.

`GET /api/health` comprueba la conexión y devuelve únicamente `ok` o `unavailable`, sin revelar host, usuario ni registros. El login todavía no autentica usuarios; esa integración con Auth.js sigue pendiente.

`npm run db:generate` regenera el cliente Prisma. `.env` y el cliente generado están excluidos de Git; `.env.example` sí se versiona. No se deben publicar contraseñas.

El override compatible de `effect` a 3.22.1 corrige el aviso de la dependencia transitiva de Prisma 7. La preparación alternativa con un usuario exclusivo queda fuera del flujo activo.

## Estructura de base de datos (5 de diciembre de 2026)

La estructura se encuentra en `prisma/schema.prisma` (40 tablas). Las migraciones
incrementales conservan la migración inicial y agregan el dominio y sus reglas SQL.
`npm run db:setup` configura la conexión y aplica únicamente estructura. NO ejecuta
el seed. `npm run db:seed` permanece como acción explícita y no forma parte de esta etapa.

- Organización: sedes, laboratorios, programas_academicos, usuario_programas,
  vinculaciones_usuario.
- Acceso: usuarios (cédula única), roles, permisos, usuario_roles, rol_permisos,
  usuario_rol_permisos, sesiones, sesion_contextos.
- Inventario: categorias_recursos, subcategorias_recursos, recursos,
  lotes_recursos, existencias, movimientos_inventario.
- Operaciones: prestamos, detalle_prestamos, entregas, detalle_entregas,
  devoluciones, detalle_devoluciones, novedades, traslados, detalle_traslados,
  bajas, detalle_bajas, mantenimientos, detalle_mantenimientos.
- Seguridad y seguimiento: recuperaciones_contrasena, eventos_seguridad,
  auditoria, logs_tecnicos, alertas, notificaciones, intentos_notificacion,
  configuraciones.

Una persona tiene múltiples asignaciones de rol, pero cada sesión conserva un único
contexto abierto. Cambiar de rol cierra ese contexto y crea otro; los eventos anteriores
mantienen el contexto con el que ocurrieron. Los permisos excepcionales se asignan
al usuario_rol, no a toda la cuenta. La aplicación debe comprobar permiso, ámbito y
estado vigente en cada petición; la denegación explícita prevalece. Las vinculaciones
académicas no conceden permisos por sí mismas.

Las existencias se separan por recurso/laboratorio/lote. Nacen en cero y se modifican
insertando movimientos inmutables; un trigger aplica los deltas con bloqueo y rechaza
saldos negativos. Las cantidades usan decimal(14,3), para unidades o medidas. Un recurso
individual representa una sola unidad. Los consumibles no son retornables.

Cada entrega y devolución parcial tiene cabecera, detalles, participantes y fecha.
La entrega exige aprobación y receptor igual al solicitante. La devolución referencia
el detalle exacto entregado, incluyendo su lote por existencia. Las fechas reales
pendientes son NULL. La duración se calcula desde la entrega hasta la devolución
parcial correspondiente; representa tiempo en préstamo y no uso físico comprobado.

Los servicios de negocio, pendientes de implementación, deberán guardar en UNA
transacción el proceso, sus movimientos y auditoría. Para traslados, la recepción
descuenta el tránsito de origen e ingresa al destino en la misma transacción; las
diferencias conservan saldo en tránsito hasta resolverse. No se permite prestar el
saldo en tránsito. Las validaciones de aprobación, ámbitos, cantidades solicitadas,
fechas límite, cierre y recordatorios deben integrarse en esos servicios antes de
habilitar operaciones de usuarios. Tener las tablas no activa estos procesos.

Conservar historial no significa conservar secretos: solo se almacenan hashes de
contraseñas Argon2id y hashes de tokens; nunca contraseñas, cookies ni enlaces de
recuperación en auditoría/logs. Los tokens caducan y son de un solo uso. La recuperación
asistida registra iniciador y verificación de identidad; eventos_seguridad conserva
el historial visible al usuario. El envío de correos y la revocación de sesiones se
implementarán con la autenticación. La frecuencia semanal se configurará cuando
se autorice cargar datos.

Los triggers de inmutabilidad son una barrera frente a escrituras ordinarias; el
superusuario postgres puede alterarlos. Para producción se requiere una cuenta de
aplicación restringida y respaldo externo. Las referencias usan ON DELETE RESTRICT;
los usuarios y recursos se desactivan. No ejecutar migrate reset ni db push para
actualizar una base con historial. Si ya hay usuarios, completar sus cédulas mediante
una migración de datos revisada antes de aplicar la columna obligatoria; no se
inventan identificaciones automáticamente.


### Archivos para revisar e instalar

- `prisma/schema.prisma`: modelo de las 40 tablas y tipos de estados.
- `prisma/migrations/`: historial incremental; no editar una migración ya aplicada.
- `prisma/estructura-vacia.sql`: instalación transaccional desde pgAdmin, SOLO en
  sicopmt_web vacía. Incluye metadatos/checksums de las tres migraciones para que
  Prisma reconozca la instalación. No contiene datos de negocio ni credenciales.
- `documentation/ESTRUCTURA_BD.txt`: inventario de campos, tipos y relaciones.
- `npm run db:verify:structure`: pruebas aisladas con PostgreSQL 17 instalado en
  Windows y puerto 55437 libre. Usa contraseña aleatoria, destruye exclusivamente
  su clúster temporal y no utiliza `.env` ni toca la base del proyecto.

Las vistas `vista_permisos_contexto` y `vista_prestamos_detalle` centralizan consultas
de permisos vigentes (con denegación prioritaria) y cantidades entregadas/devueltas.
La consulta de préstamos debe filtrarse por usuario o laboratorio en el servidor.

### Instalación comprobada

El 5 de diciembre de 2026 se aplicó estructura-vacia.sql mediante la sesión existente
de pgAdmin en sicopmt_web. Se comprobaron 40 tablas del sistema vacías, 2 vistas
y 3 migraciones registradas. No se cargaron catálogos ni usuarios. La conexión de
Next.js sigue pendiente de configurar las credenciales locales en .env.

Validación: Prisma validate/generate, TypeScript y ESLint correctos; pruebas en
PostgreSQL 17 aislado de 14 rechazos de integridad, prioridad de denegación de
permisos, devolución parcial y dos salidas concurrentes sin saldos negativos.

## Revisión de importación del sistema anterior

La revisión y carga propuesta están documentadas en documentation/MIGRACION_BD.txt.
Los CSV de trabajo, usuarios y respaldo se guardan en .local-import/, excluido de Git.
La migración 20261205000300_pending_user_profiles y la carga base están preparadas
y probadas en una base temporal, pero siguen pendientes de aprobación para la base real.
No ejecutar la importación de inventario hasta confirmar cantidades, categorías y laboratorios.

### Cuenta personal administradora y carga base aplicada

Se cargaron 3 sedes, 26 registros de programas por sede, un laboratorio en Yopal,
6 roles, 100 permisos, 14 perfiles heredados y la cuenta personal administradora.
La cuenta genérica ADMIN se excluyó. Los usuarios siguen sin acceso hasta configurar
sus contraseñas y completar la integración de autenticación. La política acceso_total
está habilitada solo en la cuenta expresamente autorizada, incorpora roles y permisos
futuros y no omite la validación de sesión ni las denegaciones explícitas.
El inventario sigue en revisión. Los datos de identidad están en configuración local
excluida de Git; el código compartido no contiene cédulas ni correos personales.


Organización CRUD aplicada: 100 permisos activos agrupados en 27 secciones y
cuatro operaciones independientes. Las acciones especiales conservan claves
propias dentro de la operación correspondiente. Leer no implica escribir.
Consultar documentation/PERMISOS_CRUD.txt para la matriz y las excepciones de
historial inmutable. Las claves anteriores permanecen inactivas para trazabilidad.


## Identidad de usuarios actualizada

La cédula (`documentNumber` en Prisma) es la clave primaria de usuarios; ya no
existen id UUID ni codigo duplicado en esa tabla. El usuario confirmó que los
códigos antiguos eran sus cédulas y se migraron los 15 perfiles y 28 referencias.
No se inventan identificaciones ni se necesitan usuarios pendientes por ese dato.
El mapa referencias_anteriores conserva UUID históricos para auditoría.
El proyecto tiene ocho migraciones y 41 tablas de negocio/historial. Consultar
documentation/CAMBIO_CLAVE_USUARIOS.txt para el detalle y las verificaciones.


## Base de datos simplificada (6 de diciembre de 2026)

La estructura vigente usa cédula para usuarios y claves enteras consecutivas para
las demás entidades. Las operaciones también tienen un número; no se generan
UUID para nuevas claves de aplicación. Hay 42 tablas y nueve migraciones.
Los códigos/nombres útiles se conservan. Los préstamos se identifican por su id
numérico y la auditoría se consulta en `vista_auditoria_legible`, con usuario,
rol, acción, referencia, sesión y operación. Los eventos anteriores se preservan.

Revisar `documentation/BASE_DATOS_SENCILLA.txt` y `prisma/estructura-actual.sql`.
`prisma/estructura-vacia.sql` contiene la estructura actual sin usuarios ni datos
de inventario, para una instalación vacía. No usarlo sobre una base existente.
`npm run db:verify:structure` ejecuta pruebas en un clúster temporal aislado.
Las migraciones antiguas conservan su formato original como historial técnico;
el esquema final ya no tiene columnas UUID. La autenticación sigue pendiente.


## Estructura vigente: claves, unidades e imágenes

56 tablas y 11 migraciones. Las PK figuran primero físicamente en PostgreSQL y
en Prisma. Se usan documentos compuestos, códigos permanentes, unidades físicas
e imágenes compartidas en bytea. Consulte `documentation/CLAVES_UNIDADES_IMAGENES.txt`
y `documentation/ESTRUCTURA_BD.txt`; estos reemplazan las descripciones anteriores
de claves exclusivamente numéricas o de usuario identificado solo por cédula.
La interfaz y autenticación permanecen pendientes de conectar a esta estructura.


## Catálogos de identificación

La estructura vigente tiene 58 tablas y 12 migraciones. `paises` y
`tipos_documento` usan su abreviatura como `codigo` PK y se relacionan con
usuarios. El login obtiene sus opciones activas desde PostgreSQL.
Consultar `documentation/CATALOGOS_IDENTIFICACION.txt`.


## Inicio de sesión y panel administrativo

El login está conectado a Auth.js y PostgreSQL. El panel privado está en `/admin`.
Para la primera contraseña de tu cuenta personal, ejecuta `npm run auth:configure-admin`.
No hay contraseñas predeterminadas. Consulta `documentation/LOGIN_ADMIN.txt`.
Pruebas aisladas: `npm run test:auth` con Next.js detenido.


## Selección de rol al ingresar

Una asignación disponible entra directamente; con varias se muestra un selector
después de validar la contraseña. El contexto conserva el rol y alcance elegidos.
`/admin` queda para administración y `/inicio` para los demás roles.
Consultar `documentation/LOGIN_ROLES.txt`. La estructura tiene 59 tablas y 14 migraciones.


## Selector integrado en el login

El documento consulta la cuenta y sus roles disponibles. Con una asignación se
ingresa directamente; con varias aparece el selector debajo de la contraseña,
en el mismo formulario. El servidor verifica nuevamente contraseña y pertenencia
del rol al enviar. Consultar `documentation/LOGIN_ROLES.txt`.


### Navegación compartida

Las páginas privadas usan el layout de `src/app/(sistema)` con un único menú lateral adaptable, cabecera y cierre de sesión. El registro de módulos y sus reglas de visibilidad está en `src/lib/navigation.ts`. El dashboard conserva consultas reales por permiso y sede. Ver `documentation/NAVEGACION_COMPARTIDA.txt`.


### Recuperación y acceso del navegador

El login ofrece recuperación por enlace temporal y restablecimiento del acceso local del navegador. Incluye cuenta SMTP de pruebas Ethereal, tokens de un solo uso y revocación de sesiones tras cambiar la contraseña. Ver `documentation/RECUPERACION_Y_ACCESO.txt`. Las credenciales del buzón de pruebas están excluidas de Git y no se muestran en la interfaz pública.
