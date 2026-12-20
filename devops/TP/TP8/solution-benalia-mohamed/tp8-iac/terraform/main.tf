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
    aliases = ["redis"]
  }
}

resource "docker_container" "flask" {
  name  = "tp8-flask"
  image = docker_image.flask_image.image_id
  env   = ["STUDENT_NAME=Mohamed Benalia"]
  ports {
    internal = 5000
    external = 8081
  }
  networks_advanced {
    name = docker_network.app_network.name
  }
  depends_on = [docker_container.redis]
}
