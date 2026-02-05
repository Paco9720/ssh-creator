#!/usr/bin/env bash

set -e

KEY_NAME="id_ed25519"
SSH_DIR="$HOME/.ssh"
KEY_PATH="$SSH_DIR/$KEY_NAME"

echo "===> Configurando SSH para GitHub"

# Crear carpeta .ssh
mkdir -p "$SSH_DIR"
chmod 700 "$SSH_DIR"

# Preguntar email/comentario
read -p "Comentario para la clave (email o texto): " COMMENT

# Generar clave
if [ -f "$KEY_PATH" ]; then
  echo "⚠️ Ya existe $KEY_PATH — no se regenera"
else
  ssh-keygen -t ed25519 -C "$COMMENT" -f "$KEY_PATH" -N ""
fi

# Permisos correctos
chmod 600 "$KEY_PATH"
chmod 644 "$KEY_PATH.pub"

# Crear config SSH
CONFIG_FILE="$SSH_DIR/config"

if ! grep -q "Host github.com" "$CONFIG_FILE" 2>/dev/null; then
cat >> "$CONFIG_FILE" <<EOF

Host github.com
  HostName github.com
  User git
  IdentityFile $KEY_PATH
  IdentitiesOnly yes
EOF
fi

chmod 600 "$CONFIG_FILE"

# Iniciar agent si no existe
if ! pgrep -u "$USER" ssh-agent > /dev/null; then
  eval "$(ssh-agent -s)"
fi

# Agregar clave
ssh-add "$KEY_PATH"

echo
echo "✅ SSH configurado correctamente"
echo
echo "==== COPIA ESTA CLAVE EN GITHUB ===="
echo
cat "$KEY_PATH.pub"
echo
echo "===================================="
echo
echo "GitHub → Settings → SSH and GPG keys → New SSH key"
echo
echo "Prueba con:"
echo "ssh -T git@github.com"

