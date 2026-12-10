import type { NextConfig } from "next";

const nextConfig: NextConfig = {
  /* config options here */
  // Las pruebas nunca reutilizan la compilación ni la conexión HMR habitual.
  distDir: process.env.SICOPMT_TEST_SERVER === "1" ? ".next-auth-test" : ".next",
  typescript: { tsconfigPath: process.env.SICOPMT_TEST_SERVER === "1" ? "tsconfig.auth-test.json" : "tsconfig.json" },
  // Evita restaurar grafos HMR persistidos entre reinicios de desarrollo.
  experimental: { turbopackFileSystemCacheForDev: false, serverActions: { bodySizeLimit: "10mb" } },
  cacheComponents: true,
  serverExternalPackages: ["argon2", "nodemailer"],
  partialPrefetching: true,
  turbopack: {
    rules: {
      "globals.css": {
        loaders: ["@tailwindcss/turbopack"],
        as: "*.css",
      },
    },
  },
};

export default nextConfig;
