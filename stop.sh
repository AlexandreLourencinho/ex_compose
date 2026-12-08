CONTAINER_ENGINE="podman"
profiles=()
compose_args=()
PROJECT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

. "$PROJECT_DIR/scripts/engine_config.sh"

"$CONTAINER_ENGINE" compose "${compose_files[@]}" "${compose_args[@]}" down