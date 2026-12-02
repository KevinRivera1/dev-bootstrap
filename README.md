
# Dev Bootstrap

**Automatiza la configuración de tu entorno de desarrollo en Ubuntu y WSL2.**

Dev Bootstrap es una herramienta CLI desarrollada en Bash que permite configurar rápidamente un entorno inicial de desarrollo o recuperar herramientas esenciales en un entorno de emergencia.

## Características

- Configuración global de Git.
- Gestión de identidades SSH.
- Generación de claves Ed25519.
- Administración de perfiles SSH.
- Integración con GitHub.
- Firma de commits mediante SSH.
- Diagnóstico de Git y SSH.
- Backups de configuraciones.
- Arquitectura modular basada en Bash.

## Requisitos

### Sistemas compatibles

- Ubuntu 22.04 LTS.
- Ubuntu 24.04 LTS.
- Ubuntu sobre WSL2.
- Docker para utilizar el laboratorio aislado.

### Dependencias

```bash
sudo apt update

sudo apt install -y \
  bash \
  git \
  openssh-client \
  curl \
  ca-certificates \
  coreutils \
  gawk \
  nano
```

## Instalación

### 1. Clonar el repositorio

```bash
git clone https://github.com/KevinRivera1/dev-bootstrap.git
```

Entrar al proyecto:

```bash
cd dev-bootstrap
```

### 2. Revisar la estructura

```bash
tree -a -L 2
```

Estructura esperada:

```text
dev-bootstrap/
├── bin/
│   └── dev-bootstrap
├── modules/
│   ├── git.sh
│   ├── setup.sh
│   └── ssh.sh
├── lib/
│   ├── logger.sh
│   ├── common.sh
│   └── backup.sh
├── config/
├── tests/
├── Dockerfile
├── compose.yaml
└── README.md
```

### 3. Dar permisos de ejecución

```bash
chmod +x bin/dev-bootstrap
```

### 4. Verificar la instalación

```bash
./bin/dev-bootstrap help
```

## Configuración rápida (recomendado)

Para configurar Git, crear una identidad SSH y habilitar automáticamente la firma local de commits:

```bash
./bin/dev-bootstrap setup
```

El asistente solicita nombre, correo y editor de Git, además del perfil SSH (por defecto `personal`). El correo de Git se propone como correo de la identidad SSH para no introducirlo dos veces.

El flujo realiza lo siguiente:

1. Configura la identidad y preferencias globales de Git.
2. Genera una clave Ed25519 o permite reutilizar una pareja existente.
3. Configura el perfil en `~/.ssh/config`.
4. Configura `gpg.format=ssh`, `user.signingkey`, `gpg.ssh.allowedSignersFile` y `commit.gpgsign=true`.
5. Si ya existe un SSH Agent accesible en la sesión, intenta agregar la identidad.
6. Muestra un resumen de Git y SSH.

También puedes consultar el estado general en cualquier momento:

```bash
./bin/dev-bootstrap status
```

**Seguridad:** una clave existente nunca se sobrescribe. Si ya existe, el asistente solicita confirmación para reutilizarla. La clave privada permanece en `~/.ssh/dev-bootstrap/`.

## Configuración de Git

### Configurar identidad

```bash
./bin/dev-bootstrap git configure
```

El programa solicitará nombre, correo y editor. Para consultar la configuración:

```bash
./bin/dev-bootstrap git status
./bin/dev-bootstrap git doctor
```

## Configuración SSH

### Crear perfil y habilitar firma automáticamente

```bash
./bin/dev-bootstrap ssh generate personal juan@example.com
```

Este comando genera o reutiliza la clave, configura el perfil SSH y habilita la firma de commits con esa clave. No es necesario ejecutar después `git signing enable`.

También puedes usar el alias explícito:

```bash
./bin/dev-bootstrap ssh setup personal juan@example.com
```

Otros comandos:

```bash
./bin/dev-bootstrap ssh list
./bin/dev-bootstrap ssh public-key personal
./bin/dev-bootstrap ssh add personal
./bin/dev-bootstrap ssh test personal
./bin/dev-bootstrap ssh doctor
```

`ssh add` utiliza el agente de la sesión actual. Dev Bootstrap no inicia un agente en un proceso hijo porque sus variables de entorno no podrían propagarse al terminal que invocó el programa. La configuración SSH incluye `AddKeysToAgent yes`.

### Registrar la clave en GitHub

Muestra la clave pública:

```bash
./bin/dev-bootstrap ssh public-key personal
```

Regístrala en https://github.com/settings/ssh/new. Para autenticarte por SSH, añádela como **Authentication Key**. Para que GitHub marque los commits como verificados, añádela también como **Signing Key**. Esta acción en GitHub sigue siendo manual; la herramienta automatiza la configuración local, no accede a tu cuenta.

## Firma de commits mediante SSH

La firma se configura automáticamente con `ssh generate`, `ssh setup` o el asistente `setup`. Si necesitas hacerlo manualmente:

```bash
./bin/dev-bootstrap git signing enable ~/.ssh/dev-bootstrap/personal_ed25519.pub juan@example.com
```

Si ya tienes configurados el perfil y el correo global de Git, también puedes omitir los argumentos y usar el perfil `personal`:

```bash
./bin/dev-bootstrap git signing enable
```

Verificar:

```bash
git config --global --get gpg.format
git config --global --get commit.gpgsign
```

Para desactivar la firma automática sin borrar la clave ni el resto de la configuración:

```bash
./bin/dev-bootstrap git signing disable
```

## Comandos disponibles

Antes de cada comando se debe escribir esta ruta:

```bash
./bin/dev-bootstrap <comando>
```

### Generales

| Comando | Descripción |
|---|---|
| `setup` | Asistente de configuración inicial |
| `status` | Resumen general de Git, SSH y firma |

### Git

| Comando | Descripción |
|---|---|
| `git configure` | Configurar identidad Git |
| `git status` | Consultar configuración |
| `git doctor` | Diagnosticar Git |
| `git signing enable [public-key] [email]` | Habilitar firma SSH |
| `git signing disable` | Deshabilitar firma automática |

### SSH

| Comando | Descripción |
|---|---|
| `ssh generate [profile] [email]` | Generar/reutilizar clave y habilitar firma |
| `ssh setup [profile] [email]` | Alias de configuración SSH |
| `ssh list` | Listar perfiles |
| `ssh public-key [profile]` | Mostrar clave pública |
| `ssh add [profile]` | Agregar clave al agente actual |
| `ssh test [profile]` | Probar conexión GitHub |
| `ssh doctor` | Diagnosticar SSH |

## Instalación mediante Docker

También puedes utilizar Dev Bootstrap sin modificar la configuración principal de Ubuntu.

### 1. Clonar el repositorio

```bash
git clone https://github.com/KevinRivera1/dev-bootstrap.git

cd dev-bootstrap
```

### 2. Construir la imagen

```bash
docker compose build
```

### 3. Iniciar el laboratorio

```bash
docker compose up -d
```

### 4. Entrar al contenedor

```bash
docker compose exec dev-bootstrap bash
```

### 5. Ejecutar Dev Bootstrap

```bash
./bin/dev-bootstrap help
```

### 6. Ejecutar diagnósticos

```bash
./bin/dev-bootstrap status
```

### 7. Detener el laboratorio

```bash
docker compose stop
```

**IMPORTANTE:** las claves SSH generadas dentro del contenedor pertenecen al entorno de laboratorio. No utilices claves privadas de producción en un laboratorio compartido o no confiable.

## Solución de problemas

### Error: Permission denied

Si aparece:

```text
Permission denied
```

Ejecutar:

```bash
chmod +x bin/dev-bootstrap
```

En WSL2, si el proyecto está montado en Docker y pertenece al usuario de Ubuntu, ejecutar el comando desde Ubuntu WSL2 y no desde el contenedor.

También puedes probar:

```bash
bash bin/dev-bootstrap help
```

### Error: Git name missing

```bash
./bin/dev-bootstrap git configure
```

### Error: SSH directory missing

```bash
mkdir -p ~/.ssh
chmod 700 ~/.ssh
```

Después generar un perfil:

```bash
./bin/dev-bootstrap ssh generate personal juan@example.com
```

### Error: SSH agent unavailable

En la terminal actual, inicia el agente y agrega la identidad:

```bash
eval "$(ssh-agent -s)"
./bin/dev-bootstrap ssh add personal
```

La sesión debe conservar las variables de entorno exportadas por `ssh-agent`.

### Habilitar nuestra firma de commits

```bash
./bin/dev-bootstrap git signing enable \
  ~/.ssh/dev-bootstrap/personal_ed25519.pub \
  tu_correo@example.com
```

### Verificamos que la firma se agrego correctamente

```bash
  git config --global --get gpg.format

  git config --global --get commit.gpgsign
```

### Error: GitHub no reconoce la clave

Verificar:

1. Que la clave pública esté registrada en GitHub.
2. Que el perfil SSH esté correctamente configurado.
3. Que SSH Agent tenga cargada la identidad.
4. Que la clave privada correspondiente exista.

Consultar:

```bash
ssh-add -l

./bin/dev-bootstrap ssh list

./bin/dev-bootstrap ssh doctor
```

## Seguridad

- Nunca subir claves privadas al repositorio.
- No compartir archivos `.ssh`.
- Proteger las claves privadas con passphrase.
- No ejecutar scripts descargados sin revisar su contenido.
- Mantener backups de las configuraciones.
- No utilizar claves reales en contenedores compartidos.
- Revisar los permisos de los archivos SSH.
- Evitar almacenar credenciales en texto plano.

## Desarrollo y contribuciones

Si deseas contribuir:

1. Haz un fork del repositorio.
2. Crea una rama para tu funcionalidad.
3. Implementa los cambios.
4. Ejecuta las pruebas.
5. Envía un Pull Request.

Ejemplo:

```bash
git checkout -b feature/zsh-module

# Implementar cambios

bash -n bin/dev-bootstrap

shellcheck bin/dev-bootstrap lib/*.sh modules/*.sh

git add .

git commit -m "feat: add zsh module"

git push -u origin feature/zsh-module
```

## Roadmap

- [x] CLI principal.
- [x] Módulo Git.
- [x] Módulo SSH.
- [x] Diagnóstico Git.
- [x] Diagnóstico SSH.
- [ ] Módulo Zsh.
- [ ] Oh My Zsh.
- [ ] Plugins de Zsh.
- [ ] Starship.
- [ ] fzf.
- [ ] zoxide.
- [ ] lazygit.
- [ ] fnm y Node.js.
- [ ] Instalación modular.
- [ ] Instalador general.
- [ ] Suite de pruebas automatizadas.
- [ ] Soporte para recuperación de entornos.

---

**Dev Bootstrap**

Automatización, consistencia y recuperación de entornos de desarrollo.

Built with Bash for Ubuntu + WSL2.
