// Compatibility entry point for the current database verification suite.
if (!process.argv.includes('--schema-export-only')) process.argv.push('--functional', '--fresh');
await import('./db-domain-verify.mjs');
