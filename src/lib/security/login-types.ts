export type LoginRoleOption = { id: number; name: string; scope: string };
export type LoginState = { message: string };

export type LoginRoleLookup = { status: "found" | "missing" | "unavailable" | "error"; roles: LoginRoleOption[] };
