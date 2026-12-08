# ==========================================
# INITIALIZATION
# ==========================================

echo "variable initialization..."

db_secret_file="$PROJECT_DIR/.secrets/db_pw.txt"
quarkus_secret_file="$PROJECT_DIR/.secrets/db.properties"
pgadmin_secret_file="$PROJECT_DIR/.secrets/pgadmin_pw.txt"
profiles=()
compose_args=()
admin_profile_active=false

# Convert secret file paths to Windows format when running from Git Bash.
if command -v cygpath > /dev/null 2>&1; then
    db_secret_file="$(cygpath -w "$db_secret_file")"
    quarkus_secret_file="$(cygpath -w "$quarkus_secret_file")"
    pgadmin_secret_file="$(cygpath -w "$pgadmin_secret_file")"
fi

secret_db_name="db_password"
secret_quarkus_name="db_pw_prop"
secret_pgadmin_name="pgadmin_pw"

# Track which secrets were created during this run and which need refreshing.
db_secret_created=false
refresh_db=false
quarkus_secret_created=false
refresh_quarkus=false
pgadmin_secret_created=false
refresh_pgadmin=false
CONTAINER_ENGINE="podman"