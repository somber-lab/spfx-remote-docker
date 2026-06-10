#!/bin/bash

# Script para agregar tu clave SSH pública al contenedor
echo "=== Configuración de Clave SSH para SPFx Development ==="

# Verificar si el contenedor está ejecutándose
if [ ! "$(docker ps -q -f name=spfx-remote-dev)" ]; then
    echo "❌ El contenedor 'spfx-remote-dev' no está ejecutándose."
    echo "Ejecuta primero: docker-compose up -d"
    exit 1
fi

# Buscar clave SSH pública
SSH_KEY="ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIFIlL1xQ2U5pNASKsJNmJ5ye8CS4yWMGYW7f8QaJt1xi somber_@msn.com"
if [ -f ~/.ssh/id_ed25519.pub ]; then
    SSH_KEY=$(cat ~/.ssh/id_ed25519.pub)
    echo "✅ Encontrada clave ed25519"
elif [ -f ~/.ssh/id_rsa.pub ]; then
    SSH_KEY=$(cat ~/.ssh/id_rsa.pub)
    echo "✅ Encontrada clave RSA"
else
    echo "❌ No se encontró clave SSH pública en ~/.ssh/"
    echo "Genera una con: ssh-keygen -t ed25519 -C 'tu-email@ejemplo.com'"
    exit 1
fi

# Agregar clave al contenedor
echo "🔑 Agregando clave SSH al contenedor..."
docker exec spfx-remote-dev bash -c "
    mkdir -p /home/spfxdev/.ssh
    echo '$SSH_KEY' >> /home/spfxdev/.ssh/authorized_keys
    chmod 600 /home/spfxdev/.ssh/authorized_keys
    chmod 700 /home/spfxdev/.ssh
    chown -R spfxdev:spfxdev /home/spfxdev/.ssh
"

echo "✅ Clave SSH agregada exitosamente!"
echo ""
echo "🚀 Ahora puedes conectarte con:"
echo "   ssh spfxdev@localhost -p 7223"
echo ""
echo "📝 O agregar esta configuración a tu ~/.ssh/config:"
echo "Host spfx-dev"
echo "    HostName localhost"
echo "    User spfxdev"
echo "    Port 7223"
echo "    IdentityFile ~/.ssh/id_ed25519"
echo ""
