#!/usr/bin/env bash
#
# bootstrap.sh — Replica mi entorno DevOps & Azure Senior en una máquina nueva
#
# Uso:
#   ./bootstrap.sh              # Instalación completa
#   ./bootstrap.sh --dry-run    # Solo muestra qué haría
#   ./bootstrap.sh --help       # Ayuda
#
# Autor: Santiago Graciano
# Repo:  https://github.com/santiagograci/dotfiles

set -euo pipefail

# ─── Configuración ─────────────────────────────────────────────
DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DRY_RUN=false
REPO_URL="https://github.com/santiagograci/dotfiles.git"

# ─── Colores ───────────────────────────────────────────────────
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[1;34m'
CYAN='\033[0;36m'
NC='\033[0m'

ok()   { printf "${GREEN}✅${NC} %s\n" "$*"; }
fail() { printf "${RED}❌${NC} %s\n" "$*"; }
warn() { printf "${YELLOW}⚠️${NC}  %s\n" "$*"; }
info() { printf "${CYAN}ℹ️${NC}  %s\n" "$*"; }
hdr()  { printf "\n${BLUE}══ %s ══${NC}\n" "$*"; }
run()  {
  if [ "$DRY_RUN" = true ]; then
    printf "${YELLOW}[DRY-RUN]${NC} %s\n" "$*"
  else
    eval "$@"
  fi
}

# ─── Argumentos ────────────────────────────────────────────────
for arg in "$@"; do
  case "$arg" in
    --dry-run) DRY_RUN=true ;;
    --help|-h)
      cat <<EOF
bootstrap.sh — Replica mi entorno DevOps & Azure Senior

Uso:
  ./bootstrap.sh              # Instalación completa
  ./bootstrap.sh --dry-run    # Solo muestra qué haría
  ./bootstrap.sh --help       # Esta ayuda

Qué hace:
  1. Verifica sistema operativo (Ubuntu/Debian)
  2. Instala paquetes base (apt)
  3. Instala CLI modernas (starship, fzf, bat, eza, zoxide, etc.)
  4. Instala lenguajes (Python, Node, Go, .NET)
  5. Instala herramientas DevOps (Terraform, Docker, kubectl, etc.)
  6. Enlaza dotfiles con stow
  7. Instala Oh My Zsh + plugins
  8. Verifica con devops-doctor

Qué NO hace:
  - Restaurar claves SSH privadas (las tienes que traer tú)
  - Restaurar credenciales de Azure (SP, tokens)
  - Instalar VS Code (eso es en Windows)
EOF
      exit 0
      ;;
  esac
done

# ─── Banner ────────────────────────────────────────────────────
clear
printf "${BLUE}"
cat <<'BANNER'
╔══════════════════════════════════════════════════════════════╗
║   DOTFILES BOOTSTRAP — Santiago Graciano                     ║
║   DevOps & Azure Senior Engineer                             ║
╚══════════════════════════════════════════════════════════════╝
BANNER
printf "${NC}"
if [ "$DRY_RUN" = true ]; then
  warn "Modo DRY-RUN activado — no se harán cambios reales"
fi
echo ""

# ─── Verificar SO ──────────────────────────────────────────────
hdr "1/7 — Verificando sistema operativo"
if [ -f /etc/os-release ]; then
  . /etc/os-release
  info "SO detectado: $PRETTY_NAME"
  case "$ID" in
    ubuntu|debian) ok "SO soportado" ;;
    *) fail "SO no soportado (solo Ubuntu/Debian)"; exit 1 ;;
  esac
else
  fail "No se pudo detectar el SO"
  exit 1
fi

# ─── Verificar usuario ─────────────────────────────────────────
if [ "$EUID" -eq 0 ]; then
  fail "No ejecutes este script como root. Úsalo como usuario normal."
  exit 1
fi
ok "Usuario: $USER"

# ─── Instalar paquetes base ────────────────────────────────────
hdr "2/7 — Instalando paquetes base (apt)"
run "sudo apt update"
run "sudo apt install -y \
  build-essential curl wget file git unzip zip \
  ca-certificates gnupg lsb-release software-properties-common \
  apt-transport-https jq tree htop ncdu tmux stow ripgrep bat fzf direnv"
ok "Paquetes base instalados"

# ─── Instalar CLI modernas ─────────────────────────────────────
hdr "3/7 — Instalando CLI modernas (starship, eza, zoxide)"
# eza
if ! command -v eza >/dev/null 2>&1; then
  run "sudo mkdir -p /etc/apt/keyrings"
  run "wget -qO- https://raw.githubusercontent.com/eza-community/eza/main/deb.asc | sudo gpg --dearmor -o /etc/apt/keyrings/gierens.gpg"
  run "echo 'deb [signed-by=/etc/apt/keyrings/gierens.gpg] http://deb.gierens.de stable main' | sudo tee /etc/apt/sources.list.d/gierens.list"
  run "sudo apt update && sudo apt install -y eza"
else
  ok "eza ya instalado"
fi

# zoxide
if ! command -v zoxide >/dev/null 2>&1; then
  run "curl -sS https://raw.githubusercontent.com/ajeetdsouza/zoxide/main/install.sh | bash"
else
  ok "zoxide ya instalado"
fi

# starship
if ! command -v starship >/dev/null 2>&1; then
  run "curl -sS https://starship.rs/install.sh | sh -s -- -y"
else
  ok "starship ya instalado"
fi

# ─── Instalar lenguajes ────────────────────────────────────────
hdr "4/7 — Instalando lenguajes (Python, Node, Go)"
# Python + pipx
run "sudo apt install -y python3 python3-pip python3-venv python3-full pipx"
# Poetry + uv vía pipx
run "pipx install poetry 2>/dev/null || true"
run "pipx install uv 2>/dev/null || true"

# Node vía nvm
if [ ! -d "$HOME/.nvm" ]; then
  run "curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.1/install.sh | bash"
  info "nvm instalado. Reinicia la shell para usarlo."
else
  ok "nvm ya instalado"
fi

# ─── Instalar herramientas DevOps ──────────────────────────────
hdr "5/7 — Instalando herramientas DevOps (Azure CLI, Terraform, Docker)"
# Azure CLI
if ! command -v az >/dev/null 2>&1; then
  run "curl -sL https://aka.ms/InstallAzureCLIDeb | sudo bash"
else
  ok "Azure CLI ya instalado"
fi

# Terraform (HashiCorp repo)
if ! command -v terraform >/dev/null 2>&1; then
  run "wget -O- https://apt.releases.hashicorp.com/gpg | sudo gpg --dearmor -o /usr/share/keyrings/hashicorp-archive-keyring.gpg"
  run "echo \"deb [signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] https://apt.releases.hashicorp.com \$(lsb_release -cs) main\" | sudo tee /etc/apt/sources.list.d/hashicorp.list"
  run "sudo apt update && sudo apt install -y terraform packer"
else
  ok "Terraform ya instalado"
fi

# Docker
if ! command -v docker >/dev/null 2>&1; then
  info "Docker NO se instala automáticamente (requiere systemd=true en wsl.conf)"
  info "Ejecuta manualmente: sudo apt install docker-ce docker-ce-cli containerd.io"
else
  ok "Docker ya instalado"
fi

# ─── Enlazar dotfiles con stow ─────────────────────────────────
hdr "6/7 — Enlazando dotfiles con stow"
cd "$DOTFILES_DIR"

# Backup de archivos existentes
BACKUP_DIR="$HOME/.dotfiles-backup-$(date +%Y%m%d-%H%M%S)"
mkdir -p "$BACKUP_DIR"

for file in .zshrc .gitconfig .ssh/config .config/starship.toml .local/bin/devops-doctor .vscode-server/data/Machine/settings.json; do
  if [ -e "$HOME/$file" ] && [ ! -L "$HOME/$file" ]; then
    cp -v "$HOME/$file" "$BACKUP_DIR/" 2>/dev/null || true
  fi
done
info "Backup de archivos existentes en: $BACKUP_DIR"

# Stow paquetes
for pkg in zsh git ssh starship bin vscode; do
  if [ -d "$pkg" ]; then
    # Solo stow si el symlink no existe
    run "stow -v $pkg 2>&1 | grep -v 'is not owned' || true"
  fi
done
ok "Dotfiles enlazados"

# ─── Instalar Oh My Zsh + plugins ──────────────────────────────
hdr "7/7 — Instalando Oh My Zsh + plugins"
if [ ! -d "$HOME/.oh-my-zsh" ]; then
  run "sh -c \"\$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)\" \"\" --unattended"
fi

# Plugins externos
ZSH_CUSTOM="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"
for plugin in zsh-autosuggestions zsh-syntax-highlighting zsh-completions; do
  if [ ! -d "$ZSH_CUSTOM/plugins/$plugin" ]; then
    case "$plugin" in
      zsh-autosuggestions)     URL="https://github.com/zsh-users/zsh-autosuggestions" ;;
      zsh-syntax-highlighting) URL="https://github.com/zsh-users/zsh-syntax-highlighting" ;;
      zsh-completions)         URL="https://github.com/zsh-users/zsh-completions" ;;
    esac
    run "git clone --depth=1 $URL $ZSH_CUSTOM/plugins/$plugin"
  fi
done
ok "Oh My Zsh + plugins listos"

# ─── Resumen final ─────────────────────────────────────────────
hdr "¡BOOTSTRAP COMPLETADO!"
echo ""
ok "Entorno replicado. Pasos siguientes:"
echo ""
echo "  1. Cerrar y reabrir la terminal (para cargar zsh)"
echo "  2. Restaurar tus claves SSH privadas (id_ed25519, id_rsa_azure)"
echo "  3. Restaurar ~/.azure-terraform-env (credenciales del SP)"
echo "  4. Ejecutar: devops-doctor"
echo ""
info "Backup de archivos previos: $BACKUP_DIR"
echo ""
