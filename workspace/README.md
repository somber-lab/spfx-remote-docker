# SharePoint Framework Development Workspace

Este directorio es donde desarrollarás tus proyectos de SharePoint Framework (SPFx) para **SharePoint 2019**.

## 🚀 Crear un nuevo proyecto SPFx

```bash
# Navegar al directorio de proyectos
cd /workspace

# Crear un nuevo proyecto SPFx
yo @microsoft/sharepoint

# Instalar dependencias
npm install

# Ejecutar en desarrollo
gulp serve
```

## 🌐 Acceder al Workbench

Una vez que `gulp serve` esté ejecutándose:

**URL:** `https://localhost:4321/temp/workbench.html`

## 📦 Comandos principales

```bash
gulp serve          # Desarrollo
gulp build          # Construir
gulp bundle --ship  # Bundle producción
gulp package-solution --ship  # Crear .sppkg
```

## ⚙️ Configuración para SharePoint 2019

Este contenedor está configurado con las versiones exactas para SharePoint 2019:

- **Node.js**: 10.21.0
- **SPFx**: 1.11.0
- **Yeoman**: 3.1.1
- **npm**: 6.14.4

## 📁 Estructura recomendada

```
workspace/
├── mi-primer-webpart/
├── mi-segundo-proyecto/
└── shared-components/
```
