# SICOPMT WEB

Aplicación web para el control de inventario, trazabilidad de uso y programación de mantenimiento de los laboratorios de la Facultad de Ciencias Naturales e Ingeniería de UNISANGIL Yopal.

## Estado inicial

Proyecto generado con `create-next-app`: Next.js, React, TypeScript, Tailwind CSS, ESLint y App Router. Se conserva la página de bienvenida de Next.js para explorar la estructura original antes de desarrollar los módulos de SICOPMT WEB.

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

PostgreSQL y Prisma ORM, autenticación con Auth.js, validación con Zod, pruebas con Vitest y Playwright, soporte PWA y despliegue con Docker Compose según el alojamiento. Estas integraciones aún no están configuradas en la plantilla inicial.

Los documentos de la propuesta se conservan localmente en `documentation/`. El sistema de escritorio y el SDK permanecen separados en `..\SICOPMT`.
