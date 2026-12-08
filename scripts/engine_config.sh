
# ==========================================
# ENGINE CONFIGURATION
# ==========================================

# Parse command-line arguments to select the container engine and requested profiles.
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

# Select checksum files specific to the chosen container engine.
db_pw_checksum="$PROJECT_DIR/.secrets/.checksum/$CONTAINER_ENGINE/db_pw_checksum.txt"
quarkus_pw_checksum="$PROJECT_DIR/.secrets/.checksum/$CONTAINER_ENGINE/quarkus_pw_checksum.txt"
pgadmin_pw_checksum="$PROJECT_DIR/.secrets/.checksum/$CONTAINER_ENGINE/pgadmin_pw_checksum.txt"

# Convert Compose file paths to Windows format when running from Git Bash.
if command -v cygpath > /dev/null 2>&1; then
    compose_files=(-f "$(cygpath -w "$PROJECT_DIR/compose.yaml")" -f "$(cygpath -w "$PROJECT_DIR/compose.$CONTAINER_ENGINE.yaml")")
else
    compose_files=(-f "$PROJECT_DIR/compose.yaml" -f "$PROJECT_DIR/compose.$CONTAINER_ENGINE.yaml")
fi

# ==========================================
# ENVIRONMENT VERIFICATION
# ==========================================

# Check that the selected container engine is installed and available in PATH.
command_available=$(command -v "$CONTAINER_ENGINE")

if [[ -z "$command_available" ]]; then
    echo "Error: $CONTAINER_ENGINE is not available. Exiting..."
    exit 1
fi

# Verify that the container engine can communicate with its daemon or machine.
if ! "$CONTAINER_ENGINE" info > /dev/null; then
  echo "Unable to communicate with $CONTAINER_ENGINE. exiting..."
  exit 1
fi

# Convert the requested profiles into Compose command-line arguments.
for profile in "${profiles[@]}"; do
    compose_args+=(--profile "$profile")
done

# Set the admin flag when the admin profile is among the requested profiles.
if [[ " ${profiles[*]} " == *" admin "* ]]; then
    echo "Admin profile is active"
    admin_profile_active=true
fi
