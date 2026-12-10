# Todo App API

## Prerequisites

- Node.js `>= 20` (tested with Node 24 LTS / Node 26)
- Docker (for running PostgreSQL and container builds)

Install dependencies:

```bash
npm install
```

## Environment variables

```ini
NODE_ENV=
PORT=
DB_HOST=
DB_USER=
DB_PASSWORD=
DB_PORT=
DB_NAME=
```

- **NODE_ENV** - The application environment (`development`, `test`, `production`, ...)
- **PORT** - The port where the application is listening
- **DB_HOST** - The database host
- **DB_USER** - The database user
- **DB_PASSWORD** - The password for the database user
- **DB_PORT** - The port where the database is listening
- **DB_NAME** - The database name

## Starting Database Using Docker

First, build the database server image:

```bash
docker build -t lemoncode/postgres_todo_server -f Dockerfile.todos_db .
```

Now start the database by running:

```bash
docker run -d -p 5432:5432 -e POSTGRES_HOST_AUTH_METHOD=trust -v todos:/var/lib/postgresql/data --name postgres_todo_server lemoncode/postgres_todo_server
```

We can check that the database was initialised as expected by running:

```bash
docker exec -it postgres_todo_server psql -U postgres
```

This will open a new `psql` terminal. We can inspect the databases by running `\l`. To exit the `psql` terminal, run `\q`.

## Connecting to Database

To connect to the database in our local development environment, create a `.env` file on the project root (see `.env.template`), as follows:

```ini
NODE_ENV=development
PORT=3000
DB_HOST=localhost
DB_USER=postgres
DB_PASSWORD=postgres
DB_PORT=5432
DB_NAME=todos_db
```

To apply migrations run:

```bash
npx knex migrate:latest
```

If we want to have some sample data we can run:

```bash
npx knex seed:run
```

## Local Development & Build

Start the API in watch mode:

```bash
npm start
```

Compile TypeScript output to `app/`:

```bash
npm run build
```

## Unit Tests

```bash
npm test
```

## Integration Tests

To run the integration tests locally we need the database up and running with migrations applied (`npx knex migrate:latest`). If `postgres_todo_server` is not already running, start it:

```bash
docker run -d -p 5432:5432 -e POSTGRES_HOST_AUTH_METHOD=trust -v todos:/var/lib/postgresql/data --name postgres_todo_server lemoncode/postgres_todo_server
```

Then run:

```bash
npm run test:e2e
```

## Running the Application Locally with Docker

If `postgres_todo_server` is already running using the `todos` volume, stop and remove it first so only one container mounts that volume:

```bash
docker rm -f postgres_todo_server
```

Build the application image and create the Docker network:

```bash
docker build -t lemoncode/todo-app .
```

```bash
docker network create lemoncode
```

Start the database container (ensure migrations have been applied to the `todos` volume beforehand) and the application container:

```bash
docker run -d -v todos:/var/lib/postgresql/data \
  --network lemoncode \
  -e POSTGRES_HOST_AUTH_METHOD=trust \
  --name pg-todo-server \
  lemoncode/postgres_todo_server
```

```bash
docker run -d --rm -p 3000:3000 \
  --network lemoncode \
  -e NODE_ENV=production \
  -e PORT=3000 \
  -e DB_HOST=pg-todo-server \
  -e DB_USER=postgres \
  -e DB_PASSWORD=postgres \
  -e DB_PORT=5432 \
  -e DB_NAME=todos_db \
  lemoncode/todo-app
```

```bash
curl localhost:3000/api/
```
