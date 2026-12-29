# Phase 0: Xiaomi probe

Objective: a Flutter app that answers whether a `.mtz` built on the phone can be applied, detected and reverted on real Xiaomi devices.
Branch: `main` (first commits of the repository). Delivery: `ask-on-risk`. Test runner: `flutter test`.

## Specs

Source: `docs/requirements.md`.

- S1 (phase 0): "Aplicar un .mtz ya hecho y luego uno creado por nosotros; comprobar detección y reversión". Closes when: "Funciona en 3 de los 5 Xiaomi de prueba, y al menos 2 tienen ROM global".
- S2 (RF-24): "Crear en el teléfono un paquete .mtz a partir de una fuente TTF u OTF, fija o variable".
- S3 (RF-35): "Guardar el paquete en Descargas, abrir Temas y guiar la importación y la aplicación paso a paso".
- S4 (RF-36, RF-01): "Detectar la región, el tipo de ROM y la versión de Temas, y avisar si la pestaña Fuentes puede estar oculta".
- S5 (RF-38, RF-39): "Comprobar si la fuente quedó aplicada, al volver de Temas y al abrir la app"; report a reverted font.
- S6 (RF-25, RF-37): explain how to go back to MiSans or Roboto before applying; offer help when Xiaomi rejects the package.
- S7 (RF-34): "Nada se envía sin la aprobación del usuario". The report is only copied to the clipboard.
- S8 (RNF-08, RNF-15, RNF-16): 50 MB limit, untrusted font input, Spanish and English, no broad storage permission.

Out of scope: bypassing Xiaomi's authorization (certificates, modules, modified Themes).

## Tasks

- [x] T1 Font parser, package builder, ROM and verification rules in Dart with tests (S2, S4, S5, S8), inline; 2bb3b2b, 8272d0f, 8936912, 971ce02
- [ ] T2 Native Android bridge (S3, S4, S5), inline; 8936912; compiles, not run on a device yet
- [x] T3 Probe UI, session log and report (S3, S5, S6, S7, S8), inline; 1d95edd
- [ ] T4 Run on 5 physical Xiaomi phones, check at 24 h and 7 days (S1), needs devices

## Log

- L1 (2026-12-29), user request verbatim: "los unicos archivos que hay en la base son el requerimiento de lo que debes hacer"
- The `.md` in the project root is really a PNG (the architecture diagram). The actual text came from the ZIP of the same name in Downloads and now lives in `docs/requirements.md`.
- Package format follows https://github.com/zhangswings/hyperos-font-mtz (MIT), reimplemented in Dart. It was verified by its author on one device only: Redmi K100, HyperOS 4.0.6.0, China ROM.
- Detection thresholds (`appliedSimilarity` 0.97) and the `/data/system/theme/fonts` read are hypotheses to calibrate with the reports from T4.
- 2026-12-29: `flutter test` 17 passed, `flutter analyze` clean, release APK builds. No phone or emulator was available, so previews, Downloads, opening Themes and font comparison have not run yet.
- Next: T4. Pending user decisions are at the end of `docs/requirements.md`.
- L2 (2026-12-29), user request verbatim: "realiza commits y todo lo que corresponda a git de forma separada y limpia, tambien deja listo readme, versiones, etc". Version 0.1.0, not pushed.
- L3 (2026-12-29), user request verbatim: "ponle una licencia que permita que la gente ayude a hacer crecer el proyecto y me quite responsabilidad sobre su uso". Chosen: Apache License 2.0. This settles the open source question in pending decision 5 of the requirements.
