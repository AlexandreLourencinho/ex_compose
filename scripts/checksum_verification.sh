
# ==========================================
# CHECKSUM VERIFICATION
# ==========================================

# Calculate the current checksum and compare it with the stored value.
echo "Checking the quarkus pw checksum."
quarkus_pw_checksum_value=$(sha256sum "$quarkus_secret_file" | cut -d ' ' -f 1)
if [[ "$quarkus_pw_checksum_value" != "$(cat "$quarkus_pw_checksum")" ]]; then
    echo "Quarkus secret checksum does not match."
    refresh_quarkus=true
else
    echo "Quarkus checksum matches, nothing to do."
fi

echo "Checking the db pw checksum."
db_pw_checksum_value=$(sha256sum "$db_secret_file" | cut -d ' ' -f 1)
if [[ "$db_pw_checksum_value" != "$(cat "$db_pw_checksum")" ]]; then
    echo "db secret checksum does not match."
    refresh_db=true
else
    echo "db checksum matches, nothing to do."
fi

if [[ "$admin_profile_active" == "true" ]]; then
  echo "Checking the pgadmin pw checksum since admin profile is active."
  pgadmin_pw_checksum_value=$(sha256sum "$pgadmin_secret_file" | cut -d ' ' -f 1)
  if [[ "$pgadmin_pw_checksum_value" != "$(cat "$pgadmin_pw_checksum")" ]]; then
    echo "pgadmin secret checksum does not match."
    refresh_pgadmin=true
  else
    echo "pgadmin checksum matches, nothing to do."
  fi
fi
