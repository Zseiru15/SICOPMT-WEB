// DTOs compartidos. Los valores del catálogo se consultan en PostgreSQL.
export type DocumentCountryOption = { code: string; name: string };
export type DocumentTypeOption = { code: string; name: string; shortName: string };
export type DocumentOptions = {
  countries: DocumentCountryOption[];
  types: DocumentTypeOption[];
};
