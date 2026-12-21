terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
  }
}

provider "docker" {}

resource "docker_network" "app_network" {
  name = "tp8-app-network"
}

resource "docker_image" "flask_image" {
  name = "flask-redis-iac:1.0"
  build {
    context = ".."
  }
}

resource "docker_container" "redis" {
  name  = "tp8-redis"
  image = "redis:7-alpine"

  networks_advanced {
    name    = docker_network.app_network.name
    aliases = ["redis"] # app.py connects to the host name "redis"
  }

  # the Docker engine adds its own default log options; do not treat them as drift
  lifecycle {
    ignore_changes = [log_opts]
  }
}

resource "docker_container" "flask" {
  name  = "tp8-flask"
  image = docker_image.flask_image.image_id
  env   = ["STUDENT_NAME=Adel HB"]

  ports {
    internal = 5000
    external = 8080 # was 5050 (5000 is taken by the AirPlay Receiver on macOS)
  }

  networks_advanced {
    name = docker_network.app_network.name
  }

  depends_on = [docker_container.redis]

  # the Docker engine adds its own default log options; do not treat them as drift
  lifecycle {
    ignore_changes = [log_opts]
  }
}
