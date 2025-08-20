# Django demo application

This is just example app described in [Django documentation](https://docs.djangoproject.com/en/5.2/intro/tutorial01/) and dockerized in order to use with **Elastic Container Service** or **Elastic Beanstalk**.

## Environment variables

| Name                   | Required? | Default value | Description                                                                                                                                                                                                                        |
| :--------------------- | :-------: | :------------ | :--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `DJANGO_SECRET_KEY`    |    Yes    | -             | A secret key for a particular Django installation. This is used to provide cryptographic signing, and should be set to a unique, unpredictable value.                                                                              |
| `DEBUG`                |    No     | False         | A boolean that turns on/off debug mode.                                                                                                                                                                                            |
| `DJANGO_ALLOWED_HOSTS` |    No     | "127.0.0.1"   | A list of strings representing the host/domain names that this Django site can serve. This is a security measure to prevent HTTP Host header attacks, which are possible even under many seemingly-safe web server configurations. |
| `DJANGO_INTERNAL_IPS`  |    No     | "127.0.0.1"   | The Debug Toolbar is shown only for IP addresses listed in this setting.                                                                                                                                                           |
| `DATABASE_ENGINE`      |    No     | "postgresql"  | The database backend to use.                                                                                                                                                                                                       |
| `DATABASE_NAME`        |    No     | "polls"       | The name of the database to use.                                                                                                                                                                                                   |
| `DATABASE_USERNAME`    |    Yes    | -             | The username to use when connecting to the database.                                                                                                                                                                               |
| `DATABASE_PASSWORD`    |    Yes    | -             | The password to use when connecting to the database.                                                                                                                                                                               |
| `DATABASE_HOST`        |    No     | "127.0.0.1"   | Which host to use when connecting to the database.                                                                                                                                                                                 |
| `DATABASE_PORT`        |    No     | 5432          | The port to use when connecting to the database.                                                                                                                                                                                   |

## How to run (Docker)

Simple steps:

1. Copy env file
   
   ```bash
   cp .env.example .env
   ```

2. Build and start containers
   
   ```bash
   docker compose up --build
   ```

3. Open the app in browser
   
   - http://localhost

Compose services:

- web — Django app (container name: `django`), runs `python manage.py migrate` and then dev server on 0.0.0.0:8000
- db — PostgreSQL (data stored in volume `postgres_data`)
- nginx — reverse proxy, listens on port 80 and forwards to `django:8000`

To stop: Ctrl+C in the terminal.

To start in background:

```bash
docker compose up -d
```

To stop and remove containers (data stays in volume):

```bash
docker compose down
