
#!/usr/bin/env bash
# Use Bash as the script interpreter.
set -e # Exit when a command fails.

# ==========================================
# INITIALIZATION
# ==========================================

# Resolve the project root independently of the current working directory.
PROJECT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

# Initialize shared variables used by the sourced scripts.
. "$PROJECT_DIR/scripts/variable_initialization.sh"

# ==========================================
# ENGINE CONFIGURATION
# ==========================================

# Parse command-line arguments and configure the selected container engine.
. "$PROJECT_DIR/scripts/engine_config.sh"

# ==========================================
# SECRET FILES VERIFICATION
# ==========================================

# Verify that all required secret files are available.
. "$PROJECT_DIR/scripts/secret_files_verification.sh"

# Create missing checksum files before comparing secret file contents.
if [[ ! -f "$db_pw_checksum" ]]; then
  touch "$db_pw_checksum"
fi

if [[ ! -f "$quarkus_pw_checksum" ]]; then
  touch "$quarkus_pw_checksum"
fi

if [[ "$CONTAINER_ENGINE" == "podman" ]]; then

  # Retrieve existing Podman secrets before checking whether they need to be created.
  podman_secret_db=$("$CONTAINER_ENGINE" secret ls --filter name="^${secret_db_name}$" --format '{{.Name}}')
  podman_secret_quarkus=$("$CONTAINER_ENGINE" secret ls --filter name="^${secret_quarkus_name}$" --format '{{.Name}}')
  podman_secret_pgadmin=$("$CONTAINER_ENGINE" secret ls --filter name="^${secret_pgadmin_name}$" --format '{{.Name}}')

  # ==========================================
  # PODMAN SECRET INITIALIZATION
  # ==========================================

  . "$PROJECT_DIR/scripts/podman_secrets.sh"

fi

# ==========================================
# CHECKSUM VERIFICATION
# ==========================================

# Detect changes in secret files by comparing their SHA-256 checksums.
. "$PROJECT_DIR/scripts/checksum_verification.sh"

# ==========================================
# SECRET REFRESH
# ==========================================

# Recreate existing Podman secrets when their source files have changed.
. "$PROJECT_DIR/scripts/secret_refresh.sh"

# ==========================================
# COMPOSE STARTUP
# ==========================================

# Build the backend image and start the Compose services in detached mode.
"$CONTAINER_ENGINE" compose "${compose_files[@]}" "${compose_args[@]}" up -d --build

# ==========================================
# CHECKSUM REFRESH
# ==========================================

# Store the new checksums only after Compose startup succeeds.
. "$PROJECT_DIR/scripts/checksum_refresh.sh"
