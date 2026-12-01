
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

## Configuración de Git

### Configurar identidad

```bash
./bin/dev-bootstrap git configure
```

El programa solicitará:

```text
Git author name:
Git email:
Git editor:
```

### Consultar configuración

```bash
./bin/dev-bootstrap git status
```

### Diagnosticar Git

```bash
./bin/dev-bootstrap git doctor
```

## Configuración SSH

### 1. Generar una identidad SSH

```bash
./bin/dev-bootstrap ssh generate personal juan@example.com
```

Se generará una clave Ed25519 asociada al perfil personal.

### 2. Consultar perfiles SSH

```bash
./bin/dev-bootstrap ssh list
```

### 3. Mostrar clave pública

```bash
./bin/dev-bootstrap ssh public-key personal
```

Copiar el resultado completo.

**IMPORTANTE:** compartir únicamente la clave pública. Nunca compartir la clave privada.

### 4. Registrar la clave en GitHub

Acceder a:

https://github.com/settings/ssh/new

Configurar:

- Title: Dev Bootstrap Personal.
- Key type: Authentication Key.
- Key: contenido de la clave pública.

Guardar los cambios.

### 5. Iniciar SSH Agent

```bash
eval "$(ssh-agent -s)"
```

Agregar la identidad:

```bash
./bin/dev-bootstrap ssh add personal
```

Verificar:

```bash
ssh-add -l
```

### 6. Probar conexión con GitHub

```bash
./bin/dev-bootstrap ssh test personal
```

Una autenticación correcta mostrará un mensaje similar a:

```text
Hi USERNAME! You've successfully authenticated,
but GitHub does not provide shell access.
```

### 7. Diagnosticar SSH

```bash
./bin/dev-bootstrap ssh doctor
```

## Firma de commits mediante SSH

Habilitar la firma:

```bash
./bin/dev-bootstrap git signing enable \
  ~/.ssh/dev-bootstrap/personal_ed25519.pub \
  juan@example.com
```

Comprobar configuración:

```bash
git config --global --get gpg.format

git config --global --get commit.gpgsign
```

Resultado esperado:

```text
ssh
true
```

Para que GitHub muestre los commits como verificados, también debes registrar la clave pública como una Signing Key:

https://github.com/settings/ssh/new

## Comandos disponibles

### Git

| Comando | Descripción |
|---|---|
| `git configure` | Configurar identidad Git |
| `git status` | Consultar configuración |
| `git doctor` | Diagnosticar Git |
| `git signing enable` | Habilitar firma SSH |
| `git signing disable` | Deshabilitar firma |

### SSH

| Comando | Descripción |
|---|---|
| `ssh generate` | Generar identidad SSH |
| `ssh list` | Listar perfiles |
| `ssh public-key` | Mostrar clave pública |
| `ssh add` | Agregar clave al agente |
| `ssh test` | Probar conexión GitHub |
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
./bin/dev-bootstrap git doctor

./bin/dev-bootstrap ssh doctor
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

```bash
eval "$(ssh-agent -s)"
```

Agregar la clave:

```bash
./bin/dev-bootstrap ssh add personal
```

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
