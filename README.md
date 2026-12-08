# Container Compose

A container orchestration project using Docker Compose or Podman Compose.

The project provides a small environment composed of a Quarkus backend, a PostgreSQL database and an optional pgAdmin instance.

## Architecture

The environment is composed of three services:

| Service | Description | Profile |
|---|---|---|
| `postgres` | PostgreSQL database | Default |
| `quarkus` | Quarkus backend application | Default |
| `pgadmin` | PostgreSQL administration interface | `admin` |

The services communicate through dedicated container networks.

The PostgreSQL database uses a persistent named volume to retain its data between container restarts.

## Project structure

```text
ex_compose/
├── .secrets/
│   ├── .checksum/
│   │   ├── docker/
│   │   └── podman/
│   ├── db_pw.txt
│   ├── db.properties
│   └── pgadmin_pw.txt
├── scripts/
│   ├── engine_config.sh
│   ├── variable_initialization.sh
│   ├── secret_files_verification.sh
│   ├── podman_secrets.sh
│   ├── checksum_verification.sh
│   ├── secret_refresh.sh
│   └── checksum_refresh.sh
├── container-back/
│   └── Containerfile
├── compose.yaml
├── compose.docker.yaml
├── compose.podman.yaml
├── start.sh
└── stop.sh
```

### Directories

- `.secrets/`: local secret files and engine-specific checksums.
- `scripts/`: Bash scripts used to configure and manage the container environment.
- `container-back/`: backend application and its container build context.

### Compose files

The Compose configuration is split into three files:

- `compose.yaml`: shared service definitions.
- `compose.docker.yaml`: Docker-specific configuration.
- `compose.podman.yaml`: Podman-specific configuration.

The selected engine determines which engine-specific Compose file is loaded.

## Requirements

- Docker or Podman.
- A compatible Compose implementation.
- Bash.
- `sha256sum`.
- `cygpath` when running from Git Bash on Windows.

The selected container engine must be installed, available in `PATH` and able to communicate with its daemon or machine.

## Configuration

### Secret files

The following files are expected under `.secrets/`:

| File | Purpose |
|---|---|
| `db_pw.txt` | PostgreSQL password |
| `db.properties` | Database connection properties used by the backend |
| `pgadmin_pw.txt` | pgAdmin password |

These files contain local credentials and must not be committed with real secret values.

### Checksums

The project maintains SHA-256 checksums for secret files.

Checksums are stored separately for each container engine:

```text
.secrets/.checksum/
├── docker/
└── podman/
```

This prevents the checksum state of one engine from being reused by the other.

When a secret file changes, the startup scripts detect the change and refresh the corresponding secret when required.

## Usage

### Start with Podman

```bash
bash start.sh
```

### Start with Docker

```bash
bash start.sh --docker
```

### Enable the administration interface

```bash
bash start.sh --profile admin
```

The engine can also be explicitly selected:

```bash
bash start.sh --docker --profile admin
bash start.sh --podman --profile admin
```

Multiple profiles can be enabled:

```bash
bash start.sh --profile admin --profile debug
```

### Stop the environment

```bash
bash stop.sh
```

The engine and profile arguments can also be passed to the stop script.

## Startup process

The `start.sh` script handles the environment initialization before starting the Compose services.

Its main responsibilities are:

1. Initialize shared variables.
2. Parse engine and profile arguments.
3. Verify the required secret files.
4. Initialize missing Podman secrets when using Podman.
5. Compare secret file checksums.
6. Refresh changed secrets when necessary.
7. Start the Compose environment.
8. Update checksums after successful startup.

For more details about the Bash orchestration, shared variables and script dependencies, see [`scripts/README.md`](scripts/README.md).