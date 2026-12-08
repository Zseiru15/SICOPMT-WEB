// Current schema: natural keys, physical units and shared bytea images.
process.argv.push('--functional','--fresh');
await import('./db-domain-verify.mjs');
