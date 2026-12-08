import {RecoveryLayout} from "@/components/auth/recovery-layout";
import {ResetPasswordForm} from "@/components/auth/recovery-forms";
export const metadata={title:'Nueva contraseña | SICOPMT WEB',referrer:'no-referrer' as const,robots:{index:false,follow:false}};
export default function ResetPage(){return <RecoveryLayout title="Elige una nueva contraseña" description="El enlace se utiliza una sola vez. Al guardar la contraseña se invalidarán las sesiones anteriores de tu cuenta."><ResetPasswordForm/></RecoveryLayout>;}
