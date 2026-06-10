#!/bin/bash

# Script para ejecutar SPFx con configuración correcta para Docker
# Este script debe ser ejecutado desde dentro del proyecto SPFx

echo "🚀 Iniciando SPFx Workbench para Docker..."
echo "📍 Directorio actual: $(pwd)"
echo "🌐 Configurando para acceso remoto..."

# Verificar que estamos en un proyecto SPFx
if [ ! -f "gulpfile.js" ] || [ ! -f "package.json" ]; then
    echo "❌ Error: No se encontró un proyecto SPFx en este directorio"
    echo "   Asegúrate de estar en la raíz de un proyecto SPFx"
    echo "   Ejecuta 'yo @microsoft/sharepoint' para crear un proyecto"
    exit 1
fi

# Cargar nvm
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"

echo "📦 Versiones:"
echo "   Node.js: $(node --version)"
echo "   npm: $(npm --version)"

# Ejecutar gulp serve con hostname configurado para Docker
echo "🔧 Ejecutando: gulp serve --hostname 0.0.0.0"
echo "🌐 Workbench disponible en:"
echo "   📍 PRINCIPAL: http://192.168.1.189:7321/temp/workbench.html"
echo "   📍 ALTERNATIVO: http://192.168.1.189:4321/temp/workbench.html"
echo "   📍 (Reemplaza 192.168.1.189 con la IP de tu servidor)"
echo ""
echo "⏹️  Para detener: Ctrl+C"
echo "══════════════════════════════════════════════"

gulp serve --hostname 0.0.0.0
