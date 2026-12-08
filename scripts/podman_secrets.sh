# ==========================================
# PODMAN SECRET INITIALIZATION
# ==========================================

# Create missing Podman secrets and mark newly created secrets to avoid unnecessary recreation.
if [[ "$podman_secret_db" != "$secret_db_name" ]]; then
    echo "no podman db secret set up. setting up podman db secret"
    "$CONTAINER_ENGINE" secret create "$secret_db_name" "$db_secret_file"
    echo "db secret created"
    "$CONTAINER_ENGINE" secret ls --filter name="$secret_db_name"
    refresh_db=true
    db_secret_created=true
else
    echo "db secret already set up."
fi

if [[ "$podman_secret_quarkus" != "$secret_quarkus_name" ]]; then
    echo "No podman quarkus secret set up. setting up podman quarkus secret"
    "$CONTAINER_ENGINE" secret create "$secret_quarkus_name" "$quarkus_secret_file"
    echo "Quarkus secret created"
    "$CONTAINER_ENGINE" secret ls --filter name="$secret_quarkus_name"
    refresh_quarkus=true
    quarkus_secret_created=true
else
    echo "quarkus secret already set up."
fi

# pgAdmin secrets are only managed when the admin profile is enabled.
if [[ "$admin_profile_active" == true ]]; then

    if [[ "$podman_secret_pgadmin" != "$secret_pgadmin_name" ]]; then
        echo "No podman pgadmin secret set up. setting up podman pgadmin secret"
        "$CONTAINER_ENGINE" secret create "$secret_pgadmin_name" "$pgadmin_secret_file"
        echo "Pgadmin secret created"
        "$CONTAINER_ENGINE" secret ls --filter name="$secret_pgadmin_name"
        refresh_pgadmin=true
        pgadmin_secret_created=true
    else
        echo "pgadmin secret already set up."
    fi

fi
