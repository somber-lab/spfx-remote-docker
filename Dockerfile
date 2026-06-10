# Imagen base Ubuntu limpia
FROM ubuntu:20.04

# Evitar prompts interactivos durante la instalación
ENV DEBIAN_FRONTEND=noninteractive

# Instalar dependencias para VS Code Server y SSH
RUN apt-get update && apt-get install -y \
    openssh-server \
    sudo \
    curl \
    wget \
    git \
    unzip \
    nano \
    vim \
    bash \
    tar \
    gzip \
    ca-certificates \
    locales \
    python3 \
    python3-pip \
    build-essential \
    && rm -rf /var/lib/apt/lists/*

# Configurar locale
RUN sed -i 's/# en_US.UTF-8 UTF-8/en_US.UTF-8 UTF-8/' /etc/locale.gen && \
    locale-gen en_US.UTF-8 && \
    update-locale LANG=en_US.UTF-8
ENV LANG=en_US.UTF-8
ENV LANGUAGE=en_US:en
ENV LC_ALL=en_US.UTF-8

# Configurar SSH
RUN mkdir /var/run/sshd
RUN echo 'root:password' | chpasswd
RUN sed -i 's/#PermitRootLogin prohibit-password/PermitRootLogin yes/' /etc/ssh/sshd_config
RUN sed -i 's/#PasswordAuthentication yes/PasswordAuthentication yes/' /etc/ssh/sshd_config

# Crear usuario para desarrollo
RUN useradd -m -s /bin/bash -G sudo spfxdev
RUN echo 'spfxdev:devpass' | chpasswd

# Configurar usuario spfxdev para sudo sin contraseña
RUN echo 'spfxdev ALL=(ALL) NOPASSWD:ALL' >> /etc/sudoers

# Asegurar que el usuario tenga un shell válido
RUN usermod -s /bin/bash spfxdev

# Cambiar a usuario spfxdev
USER spfxdev
WORKDIR /home/spfxdev

# Instalar nvm como usuario spfxdev
ENV NVM_DIR /home/spfxdev/.nvm
RUN curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.0/install.sh | bash

# Instalar Node.js 10.21.0 usando nvm
RUN /bin/bash -c "source $NVM_DIR/nvm.sh && nvm install 10.21.0 && nvm use 10.21.0 && nvm alias default 10.21.0"

# Configurar PATH para incluir Node.js
ENV PATH $NVM_DIR/versions/node/v10.21.0/bin:$PATH

# Instalar herramientas globales de SPFx con las versiones exactas (solo gulp, sin gulp-cli)
RUN /bin/bash -c "source $NVM_DIR/nvm.sh && npm install -g @microsoft/generator-sharepoint@1.11.0"
RUN /bin/bash -c "source $NVM_DIR/nvm.sh && npm install -g yo@3.1.1"
RUN /bin/bash -c "source $NVM_DIR/nvm.sh && npm install -g gulp@4.0.2"

# Crear directorio SSH para el usuario spfxdev
RUN mkdir -p /home/spfxdev/.ssh
RUN chmod 700 /home/spfxdev/.ssh

# Crear directorio para VS Code Server
RUN mkdir -p /home/spfxdev/.vscode-server
RUN chmod -R 755 /home/spfxdev/.vscode-server

# Configurar npm cache
RUN /bin/bash -c "source $NVM_DIR/nvm.sh && npm config set cache /home/spfxdev/.npm"
RUN /bin/bash -c "source $NVM_DIR/nvm.sh && npm config set registry https://registry.npmjs.org/"

# Agregar nvm al bashrc para que esté disponible en sesiones SSH
RUN echo 'export NVM_DIR="$HOME/.nvm"' >> /home/spfxdev/.bashrc
RUN echo '[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"' >> /home/spfxdev/.bashrc
RUN echo '[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"' >> /home/spfxdev/.bashrc

# Volver a root para configuración final
USER root

# Configurar variables de entorno para Node.js y npm
ENV NODE_OPTIONS="--max-old-space-size=4096"
ENV NPM_CONFIG_CACHE=/home/spfxdev/.npm

# Exponer puertos
EXPOSE 22 4321 35729 8080

# Crear directorio de trabajo
WORKDIR /workspace
RUN chown spfxdev:spfxdev /workspace
RUN chmod 755 /workspace

# Asegurar que spfxdev tenga permisos completos en su directorio home
RUN chown -R spfxdev:spfxdev /home/spfxdev
RUN chmod -R 755 /home/spfxdev

# Scripts de inicio y utilidades
RUN mkdir -p /usr/local/bin
COPY start.sh /start.sh
COPY spfx-serve.sh /usr/local/bin/spfx-serve

# Verificar que los archivos se copiaron
RUN echo "=== Verificando archivos copiados ===" && \
    ls -la /start.sh && \
    ls -la /usr/local/bin/spfx-serve

# Establecer permisos correctos
RUN chmod +x /start.sh && \
    chmod +x /usr/local/bin/spfx-serve && \
    chown root:root /usr/local/bin/spfx-serve

# Verificar permisos finales
RUN echo "=== Verificando permisos ===" && \
    ls -la /usr/local/bin/spfx-serve && \
    echo "=== Contenido de /usr/local/bin ===" && \
    ls -la /usr/local/bin/ && \
    echo "=== Test de ejecución ===" && \
    which spfx-serve && \
    echo "Script instalado correctamente"

# Asegurar que /usr/local/bin esté en PATH para todos los usuarios
RUN echo 'export PATH="/usr/local/bin:$PATH"' >> /etc/bash.bashrc && \
    echo 'export PATH="/usr/local/bin:$PATH"' >> /home/spfxdev/.bashrc

CMD ["/start.sh"]
