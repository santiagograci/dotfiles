# ADR 001 — Adoptar un repo de dotfiles

**Fecha:** 2026-09-23
**Estado:** Aceptado
**Contexto:** Soy Santiago Graciano, ingeniero en formación DevOps & Azure Senior. Necesito versionar mi entorno de trabajo para poder replicarlo en cualquier máquina.

**Decisión:** Crear un repositorio `dotfiles` público en GitHub que contenga todas mis configuraciones personales.

**Alternativas consideradas:**
1. No hacer nada (configuraciones dispersas en cada PC) — rechazado.
2. Backup manual en carpeta de Dropbox — rechazado (no hay historial, no hay diff).
3. Usar `chezmoi` en lugar de `stow` — pospuesto (Stow es más simple para empezar).

**Consecuencias:**
- ✅ Puedo replicar mi entorno en una VM nueva en <10 min.
- ✅ Historial de cambios en mis configuraciones.
- ✅ Backup automático en GitHub.
- ⚠️ Debo recordar no commitear secretos (mitigado con `.gitignore` y `gitleaks`).
