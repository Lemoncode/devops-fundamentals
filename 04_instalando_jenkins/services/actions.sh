# Start Jenkins
docker compose up -d --build

# Retrieve password
docker compose exec jenkins cat /var/jenkins_home/secrets/initialAdminPassword

# Verify docker in docker works
docker compose exec jenkins docker version