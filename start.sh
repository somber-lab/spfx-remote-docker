#!/bin/bash

# Iniciar SSH service
service ssh start

# Asegurar permisos correctos en workspace (importante para volúmenes montados)
# Primero cambiar el propietario
chown -R spfxdev:spfxdev /workspace 2>/dev/null || true
# Luego los permisos (775 para que el grupo también pueda escribir)
chmod -R 775 /workspace 2>/dev/null || true

# Asegurar permisos en directorios de usuario
chown -R spfxdev:spfxdev /home/spfxdev 2>/dev/null || true
chmod -R 755 /home/spfxdev 2>/dev/null || true

# Asegurar permisos específicos en directorios críticos
chown -R spfxdev:spfxdev /home/spfxdev/.nvm* 2>/dev/null || true
chown -R spfxdev:spfxdev /home/spfxdev/.npm* 2>/dev/null || true
chmod -R 755 /home/spfxdev/.nvm* 2>/dev/null || true
chmod -R 755 /home/spfxdev/.npm* 2>/dev/null || true

# Configurar nvm en el bashrc del usuario si no está
if [ ! -f /home/spfxdev/.bashrc ] || ! grep -q "NVM_DIR" /home/spfxdev/.bashrc; then
    su - spfxdev -c "
        echo 'export NVM_DIR=\"\$HOME/.nvm\"' >> ~/.bashrc
        echo '[ -s \"\$NVM_DIR/nvm.sh\" ] && \\. \"\$NVM_DIR/nvm.sh\"' >> ~/.bashrc
        echo '[ -s \"\$NVM_DIR/bash_completion\" ] && \\. \"\$NVM_DIR/bash_completion\"' >> ~/.bashrc
    "
fi

# Configurar Git para el usuario spfxdev
su - spfxdev -c "
    # Cargar nvm en la sesión
    export NVM_DIR=\"/home/spfxdev/.nvm\"
    [ -s \"\$NVM_DIR/nvm.sh\" ] && \\. \"\$NVM_DIR/nvm.sh\"
    
    # Configurar Git si no está configurado
    if [ ! -f ~/.gitconfig ]; then
        git config --global user.name 'SPFx Developer'
        git config --global user.email 'dev@company.com'
        git config --global init.defaultBranch main
    fi
    
    # Crear estructura de directorios si no existe
    mkdir -p /workspace/projects
    
    # Mostrar información de versiones instaladas
    echo '=== SPFx Development Environment Ready ==='
    echo 'Node.js version:' \\$(node --version 2>/dev/null || echo 'Loading...')
    echo 'npm version:' \\$(npm --version 2>/dev/null || echo 'Loading...')
    echo 'nvm version:' \\$(nvm --version 2>/dev/null || echo 'Loading...')
    echo 'Yeoman version:' \\$(yo --version 2>/dev/null || echo 'Loading...')
    echo 'Gulp version:' \\$(gulp --version 2>/dev/null || echo 'Loading...')
    echo ''
    echo 'Compatible with SharePoint 2019 On-Premise'
    echo 'Workspace directory: /workspace (owner: spfxdev)'
    echo 'SSH Connection: ssh spfxdev@localhost -p 7223'
    echo 'nvm loaded: Node.js 10.21.0 ready'
    echo '============================================='
"

# Verificar y corregir permisos de workspace una vez más
echo "Verificando permisos de /workspace..."
ls -la /workspace
chown -R spfxdev:spfxdev /workspace 2>/dev/null || true
chmod -R 775 /workspace 2>/dev/null || true
echo "Permisos corregidos."

# Si hay argumentos específicos, ejecutarlos
if [ \$# -gt 0 ]; then
    exec \"\$@\"
else
    # Mantener el contenedor ejecutándose indefinidamente
    tail -f /dev/null
fi
