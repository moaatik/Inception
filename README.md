*This project has been created as part of the 42 curriculum by moaatik.*

# Inception

## Description

Inception is a system administration and Docker project from the 42 curriculum.

The goal of this project is to build a small infrastructure composed of several Docker containers running together through Docker Compose. The infrastructure provides a WordPress website served through NGINX and connected to a MariaDB database.

The project is built from custom Dockerfiles based on Debian Bookworm images. Each main service runs in its own container:

- **NGINX**: The public entry point. It accepts HTTPS connections on port `443`, handles TLS, serves static files, and forwards PHP requests to WordPress/PHP-FPM.
- **WordPress/PHP-FPM**: Runs the WordPress application and executes PHP scripts through PHP-FPM.
- **MariaDB**: Stores the WordPress database.

The general request flow is:

```text
Browser
   |
   | HTTPS
   v
NGINX container :443
   |
   | FastCGI
   v
WordPress/PHP-FPM container :9000
   |
   | MariaDB protocol
   v
MariaDB container :3369
```

### Main design choices

- Use **Docker Compose** to manage the complete multi-container application.
- Use one container for each main service.
- Use a custom Docker bridge network named `inception`.
- Use NGINX as the only publicly exposed service.
- Use HTTPS with a TLS certificate generated for the project.
- Use PHP-FPM instead of running PHP directly inside NGINX.
- Use MariaDB as the database server.
- Use persistent storage for WordPress files and MariaDB data.
- Use environment variables from `.env` for configuration.
- Use Docker service names for internal communication:
  - `wordpress:9000`
  - `mariadb:3369`

### Project sources

The project is organized around the following main sources:

```text
.
├── Makefile
├── README.md
├── USER_DOC.md
├── DEV_DOC.md
└── srcs
    ├── .env
    ├── docker-compose.yml
    └── requirements
        ├── mariadb
        │   ├── Dockerfile
        │   └── tools
        │       └── setup.sh
        ├── wordpress
        │   ├── Dockerfile
        │   └── tools
        │       └── setup.sh
        └── nginx
            ├── Dockerfile
            └── conf
                └── nginx.conf
```

The exact files may vary depending on the final project version.

## Virtual Machines vs Docker

A virtual machine virtualizes a complete computer. It usually contains its own virtual CPU, virtual memory, virtual disk, guest operating system, and guest kernel.

Docker containers work at the process level. Linux containers share the kernel of the Linux system on which Docker is running. They use isolation mechanisms such as namespaces and resource controls such as cgroups.

| Virtual Machines | Docker Containers |
|---|---|
| Run a complete guest operating system | Run isolated application processes |
| Have their own guest kernel | Share the host Linux kernel |
| Usually require more RAM and disk space | Usually require fewer resources |
| Usually start more slowly | Usually start quickly |
| Provide strong machine-level isolation | Provide process-level isolation |
| Useful for running different operating systems | Useful for packaging and deploying applications |

For this project, Docker is appropriate because the goal is to run several cooperating services while keeping them separated and reproducible without creating a complete virtual machine for every service.

When Docker runs on a Windows host, Linux containers normally run inside a Linux environment provided by WSL2 or a lightweight virtual machine. When Docker runs on a Linux host, containers use the host Linux kernel directly.

## Secrets vs Environment Variables

Environment variables are key-value configuration values passed to a process. They are convenient for values such as:

- Website URL
- Website title
- Database name
- Database user
- Internal service port

For example:

```text
WP_URL=https://example.org
WP_TITLE=My Website
MARIADB_LISTENING_PORT=3369
```

Secrets are intended for sensitive values such as:

- Database passwords
- Administrator passwords
- API tokens
- Private keys
- TLS private keys

Environment variables are easy to use, but sensitive values can potentially be exposed through container inspection, debugging output, logs, or accidental printing. A dedicated secret mechanism is preferable for production deployments.

This project uses `.env` because it is convenient for the 42 project requirements and for Docker Compose configuration. The `.env` file must not be committed to Git and must never contain credentials that are printed in logs or shared publicly.

## Docker Network vs Host Network

This project uses a custom Docker bridge network:

```yaml
networks:
  inception:
    name: inception
    driver: bridge
```

A bridge network gives containers their own network namespaces and allows them to communicate through Docker's internal DNS.

The services communicate using service names instead of fixed IP addresses:

```text
NGINX      -> wordpress:9000
WordPress  -> mariadb:3369
```

The `ports` section publishes a container port on the host. For example:

```yaml
ports:
  - "443:443"
```

means:

```text
Host port 443 -> NGINX container port 443
```

MariaDB does not need to publish port `3369` to the host because WordPress accesses it through the internal Docker network.

Host networking is different:

```yaml
network_mode: host
```

With host networking, the container shares the host's network namespace. The container uses the host network stack directly, has less network isolation, and can conflict with ports already used by host processes.

| Docker Bridge Network | Host Network |
|---|---|
| Separate network namespace | Shares host network namespace |
| Container has its own internal IP | Uses host network directly |
| Docker DNS resolves service names | Does not use the same bridge DNS model |
| Port publishing is normally used | Port publishing is usually unnecessary |
| Better network isolation | Less network isolation |
| Used by this project | Not used by this project |

## Docker Volumes vs Bind Mounts

A bind mount maps an exact host directory into a container:

```yaml
volumes:
  - /home/moaatik/data/wordpress:/var/www/html
```

A Docker volume is a storage object managed by Docker:

```yaml
volumes:
  wordpress_data:
```

This project uses named Docker volumes configured with the local driver and bind options. Therefore, the volume is managed by Docker, but its data is stored in a required host directory.

Conceptually:

```text
wordpress_data
      |
      v
/home/moaatik/data/wordpress
      |
      v
/var/www/html inside the containers
```

The same design is used for MariaDB:

```text
mariadb_data
      |
      v
/home/moaatik/data/mariadb
      |
      v
/var/lib/mysql inside the MariaDB container
```

| Bind Mount | Docker Volume |
|---|---|
| Uses an exact host path | Usually uses a Docker-managed path |
| Host directory is managed manually | Docker manages the volume object |
| Easy to inspect with normal host commands | Managed through Docker commands |
| Less portable because paths are host-specific | Usually more portable |
| Useful when a specific host path is required | Useful for persistent application data |

The project uses persistent storage so that deleting and recreating a container does not automatically delete the WordPress files or MariaDB database.

## Instructions

### Prerequisites

The following tools are required:

- Linux system or a Linux environment such as a Debian VM
- Docker Engine
- Docker Compose plugin
- GNU Make
- Git
- Internet access during image building and initial WordPress setup
- Sufficient permissions to create the required data directories

Check the installation:

```bash
docker --version
docker compose version
make --version
git --version
```

### Configuration

Create the environment file expected by the Compose configuration:

```bash
cp .env.example .env
```

If the project does not include `.env.example`, create `.env` manually according to the variables used by `srcs/docker-compose.yml` and the setup scripts.

Do not commit `.env`.

The configuration normally contains :

```text
MYSQL_DATABASE=""
MYSQL_USER=""
MYSQL_PASSWORD=""
MYSQL_ROOT_PASSWORD=""
MARIADB_LISTENING_PORT=""

WP_URL=""
WP_TITLE=""
WP_ADMIN_USER=""
WP_ADMIN_PASSWORD=""
WP_ADMIN_EMAIL=""

WP_USER_LOGIN=""
WP_USER_EMAIL=""
WP_USER_PASS=""
```

Use your own values.

### Build and launch

From the repository root:

```bash
make
```

This normally creates the required host data directories, builds the images, creates the containers, and starts the services in detached mode.

Equivalent Docker Compose command:

```bash
docker compose -f srcs/docker-compose.yml up --build -d
```

### Access the website

Add the domain to the host machine's `/etc/hosts` file if required:

```text
127.0.0.1 moaatik.42.fr
```

Then open:

```text
https://moaatik.42.fr
```

Because the project uses a self-signed certificate, the browser may display a security warning. This is expected for a local development certificate.

### Useful commands

```bash
make start
make stop
make restart
make logs
make ps
make clean
make fclean
make re
```

Equivalent Compose commands:

```bash
docker compose -f srcs/docker-compose.yml ps
docker compose -f srcs/docker-compose.yml logs
docker compose -f srcs/docker-compose.yml logs -f nginx
docker compose -f srcs/docker-compose.yml stop
docker compose -f srcs/docker-compose.yml start
docker compose -f srcs/docker-compose.yml down
docker compose -f srcs/docker-compose.yml down -v
```

`make fclean` is destructive. It removes containers, images, Docker volume objects, and the contents of the project data directories.

## Resources

### Official documentation

- Docker documentation: https://docs.docker.com/
- Docker Compose documentation: https://docs.docker.com/compose/
- Dockerfile reference: https://docs.docker.com/reference/dockerfile/
- Docker volumes: https://docs.docker.com/engine/storage/volumes/
- Docker bind mounts: https://docs.docker.com/engine/storage/bind-mounts/
- Docker networking: https://docs.docker.com/engine/network/
- Docker bridge networks: https://docs.docker.com/engine/network/drivers/bridge/
- Docker secrets: https://docs.docker.com/engine/swarm/secrets/
- NGINX documentation: https://nginx.org/en/docs/
- PHP-FPM documentation: https://www.php.net/manual/en/install.fpm.php
- WordPress documentation: https://wordpress.org/documentation/
- WP-CLI documentation: https://wp-cli.org/
- MariaDB documentation: https://mariadb.com/docs/
- Debian documentation: https://www.debian.org/doc/

### AI usage

AI was used as a learning and assistance tool during this project.

The following tasks were supported by AI:

- Explaining Docker concepts such as images, containers, networks, volumes, bind mounts, namespaces, cgroups, Docker Engine, containerd, and runc.
- Explaining the difference between virtual machines and containers.
- Explaining the difference between environment variables and secrets.
- Explaining NGINX HTTPS, TLS certificates, FastCGI, and PHP-FPM.

The project code, configuration decisions, testing, debugging, and final validation were performed and reviewed by the student. AI explanations and suggestions were used to understand the subject and support development, not as a replacement for learning or defending the implementation.
