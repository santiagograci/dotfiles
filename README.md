# 🐋 Dotfiles — Santiago Graciano

> *"Vida antes que muerte. Fuerza antes que debilidad. Viaje antes que destino."*
> — Primer Ideal de los Corredores del Viento

Mi entorno de trabajo DevOps & Azure Senior, versionado y replicable.

**En cualquier PC nueva:** clonas + ejecutas `./bootstrap.sh` + listo en 10 min.

---

## 🚀 Instalación rápida

    git clone https://github.com/santiagograci/dotfiles.git ~/dotfiles
    cd ~/dotfiles
    ./bootstrap.sh

Luego, cerrar y reabrir la terminal:

    exec zsh
    devops-doctor

---

## 📦 Qué incluye

| Paquete | Qué contiene |
|---|---|
| `zsh/` | `.zshrc` con Oh My Zsh + plugins + hooks |
| `git/` | `.gitconfig` con aliases y defaults |
| `ssh/` | `.ssh/config` con host-specific keys |
| `starship/` | Prompt configurado (Nerd Font) |
| `bin/` | Scripts propios (`devops-doctor`) |
| `vscode/` | `settings.json` para Remote-WSL |
| `docs/adr/` | Architecture Decision Records |

---

## 🛠️ Herramientas que instala el bootstrap

- **Shell:** Zsh, Oh My Zsh, Starship, fzf, zoxide, direnv
- **CLI:** ripgrep, bat, eza, tmux, jq, tree, ncdu
- **Lenguajes:** Python 3, pipx, Poetry, uv, nvm (Node), Go
- **DevOps:** Azure CLI, Terraform, Packer, Docker

**NO instala:**
- Claves SSH privadas
- Credenciales de Azure
- VS Code

---

## 🧪 Verificación

    devops-doctor

---

## ⚠️ Seguridad

**NO** están en este repo (por diseño):
- Claves SSH privadas
- Credenciales del Service Principal
- Tokens de Azure

---

## 📖 ADRs

- [ADR 001 — Por qué un repo de dotfiles](docs/adr/001-por-que-dotfiles.md)

---

## 🌪️ Senda del Corredor del Viento

Este repo es parte del **Juramento 1** de mi camino DevOps & Azure Senior.

---

## 📄 Licencia

MIT.
