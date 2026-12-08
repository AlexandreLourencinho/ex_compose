# ==========================================
# SECRET REFRESH
# ==========================================

# Refresh only existing secrets that have been marked for update.
# Newly created secrets do not need to be removed and recreated.
if [[ ( "$refresh_db" == true && "$db_secret_created" == false ) || ( "$refresh_quarkus" == true && "$quarkus_secret_created" == false ) || ("$refresh_pgadmin" == true && "$pgadmin_secret_created" == false && "$admin_profile_active" == true ) ]]; then

    # Stop Compose services before removing secrets they may be using.
    echo "Deleting compose containers..."
    "$CONTAINER_ENGINE" compose "${compose_files[@]}" "${compose_args[@]}" down

    # Secret removal and recreation are required only for Podman.
    if [[ "$CONTAINER_ENGINE" == "podman" ]]; then

        if [[ "$refresh_db" == true && "$db_secret_created" == false ]]; then
          echo "Deleting db secret..."
          if ! "$CONTAINER_ENGINE" secret rm "$secret_db_name"; then
              echo "ERROR: Unable to remove secret '$secret_db_name'."
              echo "A container outside the current Compose project may still be using this secret."
              echo "Please inspect and remove the dependent container before retrying."
              exit 1
          fi
          echo "Recreating db secret..."
          "$CONTAINER_ENGINE" secret create "$secret_db_name" "$db_secret_file"
          echo "Secret is ok for db."
        fi

        if [[ "$refresh_quarkus" == true && "$quarkus_secret_created" == false ]]; then
          echo "Deleting quarkus secret..."
          if ! "$CONTAINER_ENGINE" secret rm "$secret_quarkus_name"; then
              echo "ERROR: Unable to remove secret '$secret_quarkus_name'."
              echo "A container outside the current Compose project may still be using this secret."
              echo "Please inspect and remove the dependent container before retrying."
              exit 1
          fi
          echo "Recreating quarkus secret..."
          "$CONTAINER_ENGINE" secret create "$secret_quarkus_name" "$quarkus_secret_file"
          echo "Secret is ok for quarkus."
        fi

        if [[ "$admin_profile_active" == true ]]; then
          if [[ "$refresh_pgadmin" == true && "$pgadmin_secret_created" == false ]]; then
              echo "Deleting pgadmin secret..."
              if ! "$CONTAINER_ENGINE" secret rm "$secret_pgadmin_name"; then
                  echo "ERROR: Unable to remove secret '$secret_pgadmin_name'."
                  echo "A container outside the current Compose project may still be using this secret."
                  echo "Please inspect and remove the dependent container before retrying."
                  exit 1
              fi
              echo "Recreating pgadmin secret..."
              "$CONTAINER_ENGINE" secret create "$secret_pgadmin_name" "$pgadmin_secret_file"
              echo "Secret is ok for pgadmin."
          fi
        fi

    fi

fi
