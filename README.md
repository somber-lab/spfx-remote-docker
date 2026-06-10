# Contenedor SPFx para SharePoint 2019

Contenedor Docker para desarrollo de SharePoint Framework compatible con **SharePoint 2019 On-Premise**.

## 🚀 Instalación

1. **Subir archivos al servidor Docker**
2. **Crear el contenedor:**
   ```bash
   docker-compose up -d --build
   ```
3. **Configurar SSH:**
   ```bash
   ./setup-key.sh
   ```

## 🔌 Conexión desde VS Code

1. Instalar extensión **Remote - SSH**
2. Agregar configuración SSH:
   ```ssh
   Host spfx-dev
       HostName IP_DE_TU_SERVIDOR
       User spfxdev
       Port 7223
       IdentityFile ~/.ssh/id_ed25519
   ```
3. Conectar: `Ctrl+Shift+P` → **Remote-SSH: Connect to Host** → `spfx-dev`

## 📦 Crear proyecto SPFx

```bash
# En el contenedor (conectado por SSH)
cd /workspace
yo @microsoft/sharepoint
npm install
gulp serve
```

## 🌐 Acceder al Workbench

**URL:** `https://localhost:4321/temp/workbench.html`

## ⚙️ Versiones incluidas

- **Node.js**: 10.21.0
- **SPFx**: 1.11.0 (compatible SharePoint 2019)
- **Yeoman**: 3.1.1
- **SSH**: Puerto 7223

## 🛠️ Comandos útiles

```bash
gulp serve          # Desarrollo
gulp build          # Construir
gulp bundle --ship  # Bundle producción
gulp package-solution --ship  # Crear .sppkg
```

## 📁 Estructura del proyecto

```
spfx-remote-docker/
├── Dockerfile
├── docker-compose.yml
├── start.sh
├── setup-key.sh
├── workspace/          # Tu código SPFx aquí
└── README.md
```
