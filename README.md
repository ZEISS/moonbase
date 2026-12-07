# 🌑 Moonbase with PostgresSQL

[![Test & Build](https://github.com/zeiss/moonbase/actions/workflows/main.yml/badge.svg)](https://github.com/zeiss/moonbase/actions/workflows/main.yml)
[![Go Reference](https://pkg.go.dev/badge/github.com/zeiss/moonbase.svg)](https://pkg.go.dev/github.com/zeiss/moonbase)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Taylor Swift](https://img.shields.io/badge/secured%20by-taylor%20swift-brightgreen.svg)](https://twitter.com/SwiftOnSecurity)

> Forked from [pocketbase/pocketbase](https://github.com/zeiss/moonbase)

**Features**

- ✅ PostgresSQL (v17+) support
- ✅ Support horizontal scaling
- ✅ Realtime events works normally with horizontal scaling
- ✅ 100% test case pass rate across total 4701 unit tests
- ✅ Fully compatible with latest PocketBase SDKs/Docs

**Get Started**

Everything is the same as the original PocketBase, except that an additional environment variable `POSTGRES_URL` is required.

```sh
cp .env.example .env
make start
```

> Start the PostgresSQL database with `docker compose up`. The configuration is defined in `docker-compose.yml`.

**Deploy with Docker**

1. Start PostgresSQL:

   ```sh
   docker run -d \
     --name postgres \
     -p 5432:5432 \
     -e POSTGRES_USER=user \
     -e POSTGRES_PASSWORD=pass \
     -v ./pg_data:/var/lib/postgresql/data \
     postgres:alpine
   ```

2. Start Moonbase (Don't use @latest tag, use a specific version in production)

   ```sh
   docker run -d \
     --network=host \
     --name pocketbase \
     -v ./pb_data:/data \
     -e PB_HTTP_ADDR=127.0.0.1:8090 \
     -e PB_DATA_DIR="/data" \
     -e POSTGRES_URL="postgres://user:pass@127.0.0.1:5432/postgres?sslmode=disable" \
     ghcr.io/fondoger/pocketbase:latest
   ```

3. Get admin password reset link
   ```sh
   docker logs -f pocketbase
   ```

**Available Environment Variables**
| Environment Variable | Description | Default |
|---------------------|-------------|---------|
| `POSTGRES_URL` | PostgresSQL connection URL (required) | required |
| `POSTGRES_DATA_DB` | Database name for the PocketBase data | `pb-data` |
| `POSTGRES_AUX_DB` | Database name for the PocketBase logs data | `pb-auxiliary` |
| `PB_DATA_DIR` | Directory to store the PocketBase data | `./pb_data` |
| `PB_PUBLIC_DIR` | Directory to store the public files | `./pb_public` |
| `PB_HOOKS_DIR` | Directory to store the custom hooks | `./pb_hooks` |
| `PB_REALTIME_BRIDGE` | Enable/Disable the realtime bridge. Disable it if you don't need horizontal scaling or don't need realtime feature. | `true` |
| `PB_HTTP_ADDR` | TCP address to listen for the HTTP server | `127.0.0.1:8090` if no domain specified |
| `PB_HTTPS_ADDR` | TCP address to listen for the HTTPS server | - |
| `PB_PATH_PREFIX` | URL path prefix for the HTTP server (Useful when reuse same domain for diffrent sites behind nginx) | - |
| `PB_ALLOWED_ORIGINS` | Comma separated list of allowed CORS origins | `*` (all origins) |

**Limitations**

- Local file system is not synced across multiple instances.
  > You need to add a S3 storage account if you are deploying multiple instances and need the file upload feature.
- The built-in SQLite Backup feature is not supported
  > PostgresSQL have many mature and stable backup solutions. Eg: `pg_dump`, `docker-pg-backup`, `postgres-backup-s3`.

**Disclaimer**

I don't want to create another fork of PocketBase, but I really need PostgresSQL support for my project. The eventual goal is to merge this code back into the main PocketBase repository.

If you want to contribute, please first go to [pocketbase/pocketbase](https://github.com/zeiss/moonbase). This repository only handles the bugs related to PostgresSQL.

## License

[MIT](LICENSE)
