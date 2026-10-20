# User Documentation

## Overview

This project provides a WordPress website through a Docker-based infrastructure.

The stack contains three services:

- **NGINX**: Receives HTTPS requests from the browser.
- **WordPress/PHP-FPM**: Runs the WordPress website.
- **MariaDB**: Stores the WordPress database.

The services communicate internally through the Docker network named `inception`.

```text
Browser
   |
   | HTTPS :443
   v
NGINX
   |
   | FastCGI :9000
   v
WordPress/PHP-FPM
   |
   | MariaDB protocol :3369
   v
MariaDB
```

## Starting the project

Open a terminal in the repository root and run:

```bash
make
```

This builds the Docker images and starts the containers in the background.

To check the services:

```bash
make ps
```

or:

```bash
docker compose -f srcs/docker-compose.yml ps
```

## Stopping the project

To stop the containers without deleting persistent data:

```bash
make stop
```

To stop and remove the containers and network:

```bash
make clean
```

Stopping or removing the containers does not normally delete the persistent WordPress and MariaDB data.

## Restarting the project

To restart the services:

```bash
make restart
```

If the images or configuration changed, rebuild the project:

```bash
make
```

or:

```bash
docker compose -f srcs/docker-compose.yml up --build -d
```

## Accessing the website

The website is normally available at:

```text
https://moaatik.42.fr
```

If the domain does not resolve locally, add the following line to the host machine's `/etc/hosts` file:

```text
127.0.0.1 moaatik.42.fr
```

The project uses a self-signed TLS certificate for local development. Your browser may show a certificate warning. This is expected unless the certificate is manually trusted.

## Accessing the administration panel

The WordPress administration panel is available at:

```text
https://moaatik.42.fr/wp-admin
```

Use the WordPress administrator username and password configured in the `.env` file during the initial setup.

The exact administrator username is defined by:

```text
WP_ADMIN_USER
```

The administrator email is defined by:

```text
WP_ADMIN_EMAIL
```

Do not share the administrator password.

## Credentials

Credentials are configured through the `.env` file at the repository root.

Typical values include:

- MariaDB database name
- MariaDB database username
- WordPress administrator username
- WordPress administrator password
- WordPress administrator email
- Additional WordPress user credentials

Do not:

- Commit `.env` to Git.
- Print passwords in the terminal.
- Put passwords in screenshots.
- Share the file publicly.

If credentials need to be changed, update the configuration and make sure the database account is updated as well. Changing only the `.env` file may not change a user that already exists in the persistent MariaDB database.

For a completely fresh development installation, the persistent data can be removed with:

```bash
make fclean
make
```

Warning: this deletes the stored WordPress and MariaDB data.

## Checking that services are running

### Check container status

```bash
make ps
```

All expected services should be running:

```text
nginx
wordpress
mariadb
```

### Check logs

Show all logs:

```bash
make logs
```

Show logs for one service:

```bash
docker logs nginx
docker logs wordpress
docker logs mariadb
```

Follow logs live:

```bash
docker logs -f nginx
docker logs -f wordpress
docker logs -f mariadb
```

MariaDB should listen on the configured internal port, normally:

```text
3369
```

### Test the database connection

From the WordPress container:

```bash
docker exec -it wordpress mariadb -h mariadb -P 3369 -u YOUR_DATABASE_USER -p
```

Enter the database password when prompted.

Do not put the real password directly into shell history.

## Persistent data

The project stores persistent data in host directories similar to:

```text
/home/moaatik/data/mariadb
/home/moaatik/data/wordpress
```

MariaDB data is mounted into:

```text
/var/lib/mysql
```

WordPress files are mounted into:

```text
/var/www/html
```

This means that recreating a container does not automatically delete the stored website or database.

## Important warning

The command below is destructive:

```bash
make fclean
```

It removes containers, images, Docker volume objects, and the contents of the persistent data directories. Use it only when a fresh installation is really needed.
