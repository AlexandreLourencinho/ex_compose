# ==========================================
# CHECKSUM REFRESH
# ==========================================

# Update stored checksums for secrets that have been refreshed.

if [[ "$refresh_quarkus" == true ]]; then
    echo "Refreshing quarkus checksum..."
    printf '%s\n' "$quarkus_pw_checksum_value" > "$quarkus_pw_checksum"
fi

if [[ "$refresh_db" == true ]]; then
    echo "Refreshing db checksum..."
    printf '%s\n' "$db_pw_checksum_value" > "$db_pw_checksum"
fi

if [[ "$admin_profile_active" == true && "$refresh_pgadmin" == true ]]; then
    echo "Refreshing pgadmin checksum..."
    printf '%s\n' "$pgadmin_pw_checksum_value" > "$pgadmin_pw_checksum"
fi