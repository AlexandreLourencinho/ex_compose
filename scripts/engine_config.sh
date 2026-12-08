while (($#)); do
    case "$1" in
        -d|--docker)
            CONTAINER_ENGINE="docker"
            ;;
        -p|--podman)
            CONTAINER_ENGINE="podman"
            ;;
        --profile)
            shift
            if (($# == 0)); then
                echo "Missing profile name"
                exit 1
            fi
            profiles+=("$1")
            ;;
        *)
            echo "Option inconnue : $1"
            exit 1
            ;;
    esac
            shift
done

db_pw_checksum="$PROJECT_DIR/.secrets/.checksum/$CONTAINER_ENGINE/db_pw_checksum.txt"
quarkus_pw_checksum="$PROJECT_DIR/.secrets/.checksum/$CONTAINER_ENGINE/quarkus_pw_checksum.txt"

if command -v cygpath > /dev/null 2>&1; then
    compose_files=(-f "$(cygpath -w "$PROJECT_DIR/compose.yaml")" -f "$(cygpath -w "$PROJECT_DIR/compose.$CONTAINER_ENGINE.yaml")")
else
    compose_files=(-f "$PROJECT_DIR/compose.yaml" -f "$PROJECT_DIR/compose.$CONTAINER_ENGINE.yaml")
fi

# ==========================================
# ENVIRONMENT VERIFICATION
# ==========================================

command_available=$(command -v "$CONTAINER_ENGINE")

if [[ -z "$command_available" ]]; then
    echo "Error: $CONTAINER_ENGINE is not available. Exiting..."
    exit 1
fi

if ! "$CONTAINER_ENGINE" info > /dev/null; then
  echo "Unable to communicate with $CONTAINER_ENGINE. exiting..."
  exit 1
fi

for profile in "${profiles[@]}"; do
    compose_args+=(--profile "$profile")
done