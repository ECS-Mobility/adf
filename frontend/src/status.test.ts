import { describe, expect, it } from 'vitest'
import { statusLabel } from './status'

describe('statusLabel', () => {
  it('traduce estados conocidos', () => {
    expect(statusLabel('ok')).toBe('Operativo')
    expect(statusLabel('degraded')).toBe('Degradado')
  })
  it('devuelve Desconocido ante estado ausente', () => {
    expect(statusLabel(undefined)).toBe('Desconocido')
    expect(statusLabel('otro')).toBe('Desconocido')
  })
})
