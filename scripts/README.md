# Scripts

This directory contains the Bash scripts responsible for configuring and managing the container environment.

The scripts are designed to be sourced by the main entry-point scripts (`start.sh` and `stop.sh`).

## Important: shared execution context

The scripts are sourced using Bash's `.` command rather than executed as independent processes.

For example:

```bash
. "$PROJECT_DIR/scripts/engine_config.sh"
```

This means that all sourced scripts share the same execution context:

- Variables are shared between scripts.
- Arrays are shared between scripts.
- Changes made to variables remain available to the calling script.
- `exit` terminates the entire running script, not just the sourced file.

The scripts therefore depend on variables initialized or modified by other scripts.

## Script responsibilities

| Script | Responsibility |
|---|---|
| `variable_initialization.sh` | Initializes shared variables and default values. |
| `engine_config.sh` | Parses arguments, selects the container engine and configures Compose files and profiles. |
| `secret_files_verification.sh` | Checks the presence of required secret files. |
| `podman_secrets.sh` | Checks and creates missing Podman secrets. |
| `checksum_verification.sh` | Calculates and compares secret file checksums. |
| `secret_refresh.sh` | Stops Compose services and refreshes changed Podman secrets. |
| `checksum_refresh.sh` | Stores the new checksums after successful startup. |

## Startup execution flow

The following sequence describes the execution of `start.sh`.

```text
start.sh
  |
  +-- Set PROJECT_DIR
  |
  +-- variable_initialization.sh
  |
  +-- engine_config.sh
  |     |
  |     +-- Parse arguments
  |     +-- Select container engine
  |     +-- Configure Compose files
  |     +-- Configure profiles
  |     +-- Verify engine availability
  |
  +-- secret_files_verification.sh
  |
  +-- Create missing DB and Quarkus checksum files
  |
  +-- Podman-specific initialization
  |     |
  |     +-- Query existing Podman secrets
  |     +-- podman_secrets.sh
  |
  +-- checksum_verification.sh
  |
  +-- secret_refresh.sh
  |
  +-- Compose startup (up -d --build)
  |
  +-- checksum_refresh.sh
```

## Shared variables

The following variables are shared across the sourced scripts.

### Project and configuration

| Variable | Initialized in | Purpose |
|---|---|---|
| `PROJECT_DIR` | `start.sh` | Absolute path to the project root. |
| `CONTAINER_ENGINE` | `variable_initialization.sh` | Selected container engine (`podman` by default). |
| `profiles` | `variable_initialization.sh` | Array containing the requested Compose profiles. |
| `admin_profile_active` | `variable_initialization.sh` | Indicates whether the `admin` profile is enabled. |
| `compose_files` | `engine_config.sh` | Array containing the Compose files to load. |
| `compose_args` | `variable_initialization.sh` / `engine_config.sh` | Array containing the Compose arguments, including profiles. |

### Secret files and names

| Variable | Purpose |
|---|---|
| `db_secret_file` | Path to the PostgreSQL password file. |
| `quarkus_secret_file` | Path to the backend database properties file. |
| `pgadmin_secret_file` | Path to the pgAdmin password file. |
| `secret_db_name` | Podman secret name for PostgreSQL. |
| `secret_quarkus_name` | Podman secret name for the backend. |
| `secret_pgadmin_name` | Podman secret name for pgAdmin. |

### Checksum files and values

The checksum file paths are configured in `engine_config.sh`.

| Variable | Purpose |
|---|---|
| `db_pw_checksum` | PostgreSQL checksum file path. |
| `quarkus_pw_checksum` | Backend checksum file path. |
| `pgadmin_pw_checksum` | pgAdmin checksum file path. |
| `db_pw_checksum_value` | Current PostgreSQL secret file checksum. |
| `quarkus_pw_checksum_value` | Current backend secret file checksum. |
| `pgadmin_pw_checksum_value` | Current pgAdmin secret file checksum. |

### Secret state flags

These variables are initialized to `false` and modified during secret initialization and verification.

| Variable | Purpose |
|---|---|
| `db_secret_created` | Indicates whether the PostgreSQL Podman secret was created during this execution. |
| `quarkus_secret_created` | Indicates whether the backend Podman secret was created during this execution. |
| `pgadmin_secret_created` | Indicates whether the pgAdmin Podman secret was created during this execution. |
| `refresh_db` | Indicates whether the PostgreSQL secret must be refreshed. |
| `refresh_quarkus` | Indicates whether the backend secret must be refreshed. |
| `refresh_pgadmin` | Indicates whether the pgAdmin secret must be refreshed. |

### Podman secret lookup variables

These variables contain the names of existing Podman secrets when found, or an empty value otherwise.

- `podman_secret_db`
- `podman_secret_quarkus`
- `podman_secret_pgadmin`

They are populated by `start.sh` before sourcing `podman_secrets.sh`.

## Secret management

### Secret file verification

`secret_files_verification.sh` checks that the PostgreSQL and backend secret files exist.

The pgAdmin secret file is checked only when the `admin` profile is active.

The corresponding checksum files are created when necessary.

### Podman secret initialization

`podman_secrets.sh` creates missing Podman secrets.

PostgreSQL and backend secrets are always considered.

The pgAdmin secret is considered only when the `admin` profile is active.

Newly created secrets set their corresponding `*_secret_created` and `refresh_*` flags.

### Checksum verification

`checksum_verification.sh` calculates the SHA-256 checksum of each relevant secret file and compares it with the previously stored value.

A mismatch sets the corresponding `refresh_*` flag.

The pgAdmin checksum is checked only when the `admin` profile is active.

### Secret refresh

`secret_refresh.sh` determines whether a secret refresh is required.

When necessary, it:

1. Stops the current Compose environment.
2. Removes the existing Podman secret.
3. Creates a new Podman secret using the updated file.

Secrets created during the current execution are not removed and recreated.

The actual secret removal and recreation operations are specific to Podman. Docker uses file-based secret definitions in its Compose configuration.

### Checksum refresh

`checksum_refresh.sh` updates the stored checksums after the Compose startup command succeeds.

This ensures that a failed startup does not prematurely mark a secret file as successfully processed.

## Important implementation details

### `PROJECT_DIR`

`PROJECT_DIR` is initialized by the main entry-point script before any other script is sourced.

It always points to the project root, not to the `scripts/` directory.

### Windows path conversion

When `cygpath` is available, secret file paths and Compose file paths are converted to Windows paths.

This is required for compatibility with the Windows container engine command-line environment when running from Git Bash.

### Profiles

Profiles are collected from repeated `--profile` arguments.

For example:

```bash
bash start.sh --profile admin --profile debug
```

The `admin_profile_active` flag is used to conditionally process pgAdmin-related files and secrets.

### Execution errors

The main startup script uses:

```bash
set -e
```

A command failure can therefore terminate the startup process.

This is particularly important for secret removal, secret creation and Compose startup operations.