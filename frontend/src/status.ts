// Utilidad pura (testeable sin DOM): etiqueta legible del estado de salud.
export function statusLabel(status: string | undefined): string {
  switch (status) {
    case 'ok':
      return 'Operativo'
    case 'degraded':
      return 'Degradado'
    default:
      return 'Desconocido'
  }
}
