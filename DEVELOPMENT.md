# ZX2SB — Estado del Desarrollo

Transpilador de ZX BASIC (Spectrum) a SuperBASIC (QL).

---

## Tareas pendientes

- [ ] **Nombre de fichero de salida**: debe ser `NOMBRE_sb` (ej: `hello_sb`), no `NOMBRE._sb` (ej: `hello._sb`). Revisar la construcción del nombre en el Renumerador/Director.

---

## Fase actual: 1 — Separación en funciones `ZX_`

### Objetivo de la Fase 1
Interceptar todos los comandos de pantalla del ZX BASIC y redirigirlos a procedimientos `ZX_` en el código SuperBASIC generado. En esta fase los `ZX_` son wrappers simples que delegan al QL nativo — **no hay cursor virtual todavía**.

### Completado (fases anteriores)
- [x] Lexer — Completado
- [x] Normalizador — Completado
- [x] Parser — Completado
- [x] Semántico — Completado
- [x] Generador base — Funciona
- [x] Renumerador — Completado

### En progreso — Fase 1
- [x] Añadir procedimientos `ZX_` en `QLFnLibrary.vb`:
  - `ZX_PRINT(a$)` — imprime sin newline
  - `ZX_PuntoyComa` — separador `;` (vacío en Fase 1)
  - `ZX_Coma` — separador `,` (zona de impresión)
  - `ZX_NewLine` — fin de PRINT sin separador
  - `ZX_TAB(col)` — tabulación
  - `ZX_AT(x,y)` — posicionar cursor
  - `ZX_CLS` — limpiar pantalla
  - `ZX_INK(n)`, `ZX_PAPER(n)`, `ZX_BORDER(n)` — atributos QL nativos
  - `ZX_BRIGHT(n)`, `ZX_FLASH(n)`, `ZX_INVERSE(n)`, `ZX_OVER(n)` — stubs (no existen en QL)
- [x] Modificar `QLGenerator.vb`:
  - `Generar_PRINT` emite `ZX_PRINT`, `ZX_PuntoyComa`, `ZX_Coma`, `ZX_NewLine`
  - `EmitirDirectivaPRINT` emite `ZX_AT`, `ZX_INK`, etc.
  - `SentenciaSimpleQL` intercepta `CLS` → `ZX_CLS` y `BORDER` → `ZX_BORDER`
  - `EmitirFuncionesAuxiliares` incluye el sistema ZX_
- [ ] Probar con ejemplos
- [ ] Actualizar tests

### Reglas de emisión de separadores
- `PRINT "a";"b"` → `ZX_PRINT "a" : ZX_PuntoyComa : ZX_PRINT "b" : ZX_NewLine`
- `PRINT "a","b"` → `ZX_PRINT "a" : ZX_Coma : ZX_PRINT "b" : ZX_NewLine`
- `PRINT "a"` → `ZX_PRINT "a" : ZX_NewLine`
- `PRINT "a";` → `ZX_PRINT "a" : ZX_PuntoyComa` (sin `ZX_NewLine`)
- `PRINT "a",` → `ZX_PRINT "a" : ZX_Coma` (sin `ZX_NewLine`)
- `ZX_NewLine` solo se emite si el PRINT **no** termina en `;` o `,`

---

## Fase 2 — Cursor virtual

**Pendiente.** Los procedimientos `ZX_` mantendrán variables `ZX_X`, `ZX_Y` para simular la posición del cursor del ZX Spectrum (0-31, 0-23). Se convertiran a coordenadas QL al imprimir.

## Fase 3 — Caracteres definidos por el usuario

**Pendiente.** Emular los caracteres gráficos definidos por el usuario del Spectrum.

## Fase 4 — Gráficos y fidelidad máxima

**Pendiente.** Comandos de puntos (`PLOT`, `DRAW`, `CIRCLE`) y emulación pixel-perfect.

---

## Decisiones de diseño

- Prefijo **`ZX_`** para todas las funciones de emulación de pantalla
- Fase 1 no busca fidelidad de color/tamaño de carácter — solo separación de comandos
- Todos los comandos gráficos pasan por la capa `ZX_` aunque el QL los tenga nativos
- Los separadores `;` y `,` se emiten como llamadas separadas (`ZX_PuntoyComa`, `ZX_Coma`) para permitir control fino en Fase 2
- `ZX_NewLine` solo se emite cuando el PRINT no termina en separador

---

## Archivos modificados en Fase 1

| Archivo | Cambios |
|---------|---------|
| `src_lib/ZX2SB_4_Generator/QLFnLibrary.vb` | Añadido `Generate_ZX_System()` con todos los procedimientos `ZX_` |
| `src_lib/ZX2SB_4_Generator/QLGenerator.vb` | `Generar_PRINT`, `EmitirDirectivaPRINT`, `SentenciaSimpleQL`, `EmitirFuncionesAuxiliares` |
| `DEVELOPMENT.md` | Nuevo fichier de estado |

- [ ] **Caracteres acentuados**: el QL usa su propio juego de caracteres. Mapear acentos ZX (á, é, í, ó, ú, ñ, etc.) a caracteres QL equivalentes en las cadenas generadas.
