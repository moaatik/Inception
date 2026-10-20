# Developer Documentation

## Project architecture

The project contains three main services:

```text
NGINX
  - Public HTTPS entry point
  - TLS
  - Static files
  - FastCGI forwarding

WordPress/PHP-FPM
  - WordPress application
  - PHP execution
  - WP-CLI installation and setup

MariaDB
  - Database server
  - WordPress database storage
```

The request flow is:

```text
Client
  |
  | HTTPS
  v
NGINX :443
  |
  | FastCGI
  v
WordPress/PHP-FPM :9000
  |
  | MariaDB protocol
  v
MariaDB :3369
```

## Prerequisites

Install the following tools:

- Git
- GNU Make
- Docker Engine
- Docker Compose plugin
- A Linux environment
- Internet access for downloading Debian packages, WordPress, and WP-CLI

Check the tools:

```bash
git --version
make --version
docker --version
docker compose version
```

The project is designed to run on Linux. If Docker is used from Windows, Linux containers require a Linux environment such as WSL2 or a lightweight virtual machine.

## Repository structure

A typical structure is:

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

The exact structure must match the files actually present in the repository.

## Configuration

Create the `.env` file inside srcs folder.

Typical configuration variables are:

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

Use values appropriate for your local installation. Never commit real credentials.

## Hostname configuration

If the project uses `moaatik.42.fr`, add it to the host machine's `/etc/hosts`:

```text
127.0.0.1 moaatik.42.fr
```

The hostname must resolve to the machine running the NGINX container.

## Makefile commands

### Build and start

```bash
make
```

The default target normally:

1. Creates the host data directories.
2. Builds the Docker images.
3. Creates the containers.
4. Starts the stack in detached mode.

### Start existing containers

```bash
make start
```

### Stop containers

```bash
make stop
```

### Restart

```bash
make restart
```

### Show logs

```bash
make logs
```

### Show container status

```bash
make ps
```

### Remove containers and network

```bash
make clean
```

Persistent data should remain available.

### Full cleanup

```bash
make fclean
```

This normally removes:

- Containers
- Networks
- Docker volume objects
- Images
- Contents of the MariaDB data directory
- Contents of the WordPress data directory

This command is destructive and should not be used on data that must be preserved.

### Rebuild from scratch

```bash
make re
```

Depending on the Makefile implementation, this performs a full cleanup and starts the project again.

## Docker Compose commands

Use the Compose file directly:

```bash
docker compose -f srcs/docker-compose.yml up --build -d
docker compose -f srcs/docker-compose.yml ps
docker compose -f srcs/docker-compose.yml logs
docker compose -f srcs/docker-compose.yml logs -f nginx
docker compose -f srcs/docker-compose.yml stop
docker compose -f srcs/docker-compose.yml start
docker compose -f srcs/docker-compose.yml down
docker compose -f srcs/docker-compose.yml down -v
```

Inspect the final Compose configuration:

```bash
docker compose -f srcs/docker-compose.yml config
```

This is useful for checking environment substitution, volumes, networks, and service definitions.

## Container inspection

List all containers:

```bash
docker ps -a
```

Inspect a container:

```bash
docker inspect nginx
docker inspect wordpress
docker inspect mariadb
```

Open a shell inside a container:

```bash
docker exec -it nginx bash
docker exec -it wordpress bash
docker exec -it mariadb bash
```

Check processes:

```bash
docker top nginx
docker top wordpress
docker top mariadb
```

Check container resource usage:

```bash
docker stats
```

## Network management

List networks:

```bash
docker network ls
```

Inspect the project network:

```bash
docker network inspect inception
```

The containers should be attached to the same network.

Expected internal service names:

```text
wordpress
mariadb
```

Expected internal connections:

```text
NGINX      -> wordpress:9000
WordPress  -> mariadb:3369
```

Do not use container IP addresses in application configuration. Docker IP addresses can change when containers are recreated. Use service names instead.

## Volume and data management

List Docker volumes:

```bash
docker volume ls
```

Inspect a volume:

```bash
docker volume inspect wordpress_data
docker volume inspect mariadb_data
```

The project uses named volumes backed by host directories.

Typical host storage:

```text
/home/moaatik/data/wordpress
/home/moaatik/data/mariadb
```

Container mount points:

```text
WordPress:
  /var/www/html

MariaDB:
  /var/lib/mysql
```

List the host data:

```bash
sudo ls -la /home/moaatik/data/wordpress
sudo ls -la /home/moaatik/data/mariadb
```

## Persistence model

Container filesystems are temporary. If a container is deleted, files written only inside its writable layer are lost.

Persistent data is stored outside the container writable layer:

```text
Host WordPress directory
        |
        v
wordpress_data volume
        |
        v
/var/www/html
```

```text
Host MariaDB directory
        |
        v
mariadb_data volume
        |
        v
/var/lib/mysql
```

Therefore:

- Recreating the WordPress container preserves website files.
- Recreating the MariaDB container preserves database files.
- `docker compose down` normally preserves volume data.
- `docker compose down -v` removes Docker volume objects.
- The Makefile's `fclean` may additionally delete the host data directories.

## Database troubleshooting

Check MariaDB logs:

```bash
docker logs mariadb --tail 100
```

## NGINX troubleshooting

Test the configuration:

```bash
docker exec nginx nginx -t
```

Check the logs:

```bash
docker logs nginx --tail 100
```

## Development workflow

A recommended workflow is:

1. Make changes on the native Linux filesystem.
2. Validate the Docker Compose file.
3. Rebuild the affected image.
4. Start the stack.
5. Inspect logs.
6. Test the website.
7. Test the administration panel.
8. Verify persistence by recreating containers.

Useful validation commands:

```bash
docker compose -f srcs/docker-compose.yml build
docker compose -f srcs/docker-compose.yml up -d
docker compose -f srcs/docker-compose.yml ps
docker compose -f srcs/docker-compose.yml logs
```

## Security and maintenance notes

- Do not commit `.env`.
- Keep only NGINX publicly accessible.
- Avoid using fixed container IP addresses.
- Use service names for internal connections.
