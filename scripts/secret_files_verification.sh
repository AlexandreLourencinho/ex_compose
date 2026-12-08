# ==========================================
# SECRET FILES VERIFICATION
# ==========================================

echo "secrets verification..."

# PostgreSQL and backend secret files are always required.
if [[ -f "$db_secret_file" ]]; then
    echo "Db secret file exist"
else
    echo "DB secret file is missing"
    exit 1
fi

if [[ -f "$quarkus_secret_file" ]]; then
    echo "Quarkus secret file exist"
else
    echo "Quarkus file is missing"
    exit 1
fi

# The pgAdmin secret file is only required when the admin profile is enabled.
if [[ "$admin_profile_active" == "true" ]]; then
  if [[ -f "$pgadmin_secret_file" ]]; then
    echo "Admin profile is active and pgadmin secret exists. continuing..."
    if [[ ! -f "$pgadmin_pw_checksum" ]]; then
      touch "$pgadmin_pw_checksum"
    fi
  elif [[ ! -f "$pgadmin_secret_file" ]]; then
    echo "Admin profile is active and pgadmin secret doesn't exists. exiting..."
    exit 1
  fi
else
  echo "Admin profile is not active. ignoring pgadmin secret..."
fi
