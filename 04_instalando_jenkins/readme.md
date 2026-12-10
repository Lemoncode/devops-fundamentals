# Downloading and Running Jenkins in Docker

The following steps follow the official [Jenkins Docker installation docs](https://www.jenkins.io/doc/book/installing/docker/).

## macOS / Linux

### 1. Create a network for Jenkins

```bash
docker network create jenkins

```

### 2. Run Docker in Docker

To execute Docker commands inside Jenkins nodes, run a `docker:dind` container on the same network:

```bash
docker run \
  --name jenkins-docker \
  --rm \
  --detach \
  --privileged \
  --network jenkins \
  --network-alias docker \
  --env DOCKER_TLS_CERTDIR=/certs \
  --volume jenkins-docker-certs:/certs/client \
  --volume jenkins-data:/var/jenkins_home \
  --publish 2376:2376 \
  docker:dind \
  --storage-driver overlay2

```

### 3. Customize the official Jenkins Docker image

Create a file named `Dockerfile` that installs the Docker CLI and adds the recommended plugins (`docker-workflow` for Docker pipeline steps and `pipeline-graph-view`, the official modern replacement for the deprecated Blue Ocean UI):

```Dockerfile
FROM jenkins/jenkins:2.580.3-lts

USER root

RUN install -m 0755 -d /etc/apt/keyrings \
  && curl -fsSL https://download.docker.com/linux/debian/gpg -o /etc/apt/keyrings/docker.asc \
  && chmod a+r /etc/apt/keyrings/docker.asc \
  && echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/debian $(. /etc/os-release && echo "$VERSION_CODENAME") stable" > /etc/apt/sources.list.d/docker.list \
  && apt-get update \
  && apt-get install -y --no-install-recommends docker-ce-cli \
  && rm -rf /var/lib/apt/lists/*

USER jenkins

RUN jenkins-plugin-cli --plugins "pipeline-graph-view docker-workflow"

```

Build the custom image:

```bash
docker build -t jenkins-custom .

```

### 4. Run Jenkins

```bash
docker run \
  --name jenkins-custom \
  --restart=on-failure \
  --detach \
  --network jenkins \
  --env DOCKER_HOST=tcp://docker:2376 \
  --env DOCKER_CERT_PATH=/certs/client \
  --env DOCKER_TLS_VERIFY=1 \
  --publish 8080:8080 \
  --publish 50000:50000 \
  --volume jenkins-data:/var/jenkins_home \
  --volume jenkins-docker-certs:/certs/client:ro \
  jenkins-custom

```

## Starting Jenkins

To unlock Jenkins, retrieve the initial admin password stored inside the running container:

```bash
docker exec jenkins-custom cat /var/jenkins_home/secrets/initialAdminPassword

```

Example output:

```text
8b0ee7a1a0214fe0a3029b8232c56087

```

Copy this password to your clipboard, open `http://localhost:8080` in your browser, and paste it to log in. Next, select **Install suggested plugins** and wait for the setup to complete.
