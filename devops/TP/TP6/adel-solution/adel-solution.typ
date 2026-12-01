#set document(title: "Docker and Containerization", author: "Adel HADJ ARAB")
#set page(paper: "a4", margin: (x: 1.8cm, y: 1.6cm), numbering: "1 / 1")
#set text(font: "New Computer Modern", size: 10.5pt)
#set par(justify: true, leading: 0.6em, spacing: 0.85em)
#let accent = rgb("#1f4e79")
#show heading.where(level: 1): it => block(above: 1.4em, below: 0.7em, width: 100%)[
  #text(13pt, weight: "bold", fill: accent, it.body)
  #v(-0.5em)
  #line(length: 100%, stroke: 0.6pt + accent)
]
#show heading.where(level: 2): set text(11pt, fill: accent)
#show raw.where(block: true): it => if it.lang == "term" { it } else { block(fill: luma(245), stroke: (left: 2pt + accent), inset: (x: 8pt, y: 6pt), width: 100%, text(size: 8pt, it)) }

// terminal capture: real command + output saved by the lab run in logs/
#let term(file, caption) = figure(
  block(fill: rgb("#1e1e1e"), radius: 4pt, inset: 8pt, width: 100%,
    align(left, text(font: "DejaVu Sans Mono", size: 7pt, fill: rgb("#e6e6e6"),
      raw(read("logs/short/" + file), block: true, lang: "term")))),
  caption: caption, kind: image, supplement: "Screenshot")
#show figure: set block(breakable: true)
#show figure.caption: set text(size: 8.5pt, fill: luma(70))
#let q(body) = text(weight: "bold", fill: accent, body)

#align(center)[
  #block(text(14pt, weight: "bold", fill: accent)[Docker and Containerization: Application Packaging and Deployment])
  #block(above: 0.5em, text(11pt)[Adel HADJ ARAB · identifier `adel-hb`])
  #block(above: 0.4em, text(9.5pt, fill: luma(90))[DevOps and Cloud Computing · USTHB · 2026/2027])
]

#block(fill: luma(245), inset: 9pt, radius: 3pt, width: 100%)[
  *Environment.* macOS (Apple Silicon), Docker 29.8.2 (OrbStack engine). Every resource uses the identifier `adel-hb`. The screenshots are the real terminal output of each command (full logs in `logs/`); long pull/download progress lines are trimmed. Listings are filtered on `adel-hb` to hide unrelated containers on the machine. *Port note:* on macOS, port 5000 is used by the AirPlay Receiver, so host port *5050* replaces 5000 (`-p 5050:5000`, and `"5050:5000"` in Compose); the container port stays 5000. Pages were opened with `curl`, which returns the same body as the browser.
]

= Part 1: Exploring Docker

== Task 1: Docker architecture and containers
#term("01-version.txt", [`docker --version` and `docker info` (summary).])
#term("02-hello.txt", [Running the hello-world container.])

#q[Docker Engine.] Client/server application that builds and runs containers. The *daemon* (`dockerd`) runs in the background, manages images, containers, volumes and networks, and exposes a REST API. The *client* (`docker` CLI) sends user commands to this API; it can talk to a local or remote daemon.

#q[Image vs container.] An image is a read-only template made of layers (filesystem + metadata such as the default command). A container is a running (or stopped) instance of an image, with its own writable layer, process, network and state. One image can start many containers.

#q[Does hello-world keep running?] No. A container lives as long as its main process. `/hello` prints the message and exits with code 0, so the container goes to `Exited (0)` (visible in `docker ps -a` below).

#q[VM vs container.] (1) A VM virtualizes hardware and runs a full guest OS with its own kernel; a container shares the host kernel and only isolates processes (namespaces, cgroups). (2) Containers are therefore much lighter: megabytes instead of gigabytes, start in milliseconds instead of minutes, and many more fit on one host.

== Task 2: Exploring images and containers
#term("03-list.txt", [`docker images`, `docker ps`, `docker ps -a`.])
`hello-world:latest` is the image; `adel-hb-hello` (status `Exited (0)`) is the container created from it. `docker ps` is empty because no lab container is running.

#term("04-ubuntu.txt", [Interactive Ubuntu container running `cat /etc/os-release`, then `exit`.])
(Run here with commands piped on stdin; typed by hand it is `docker run -it --name adel-hb-ubuntu ubuntu bash`.)

#q[Purpose of `-it`.] `-i` keeps STDIN open so we can send input to the container; `-t` allocates a pseudo-terminal, giving a normal interactive shell (prompt, line editing).

#q[What happens on exit?] `bash` is the main process; when it ends, the container stops (`Exited (0)`). It is not deleted: it stays in `docker ps -a` and can be restarted with `docker start -ai`, or removed with `docker rm`.

= Part 2: Building and running your own image

== Task 3 & 4: Flask application, Dockerfile and build
Files in `adel-hb-docker-flask-lab/`: `app.py`, `requirements.txt` (`Flask==3.0.3`) and `Dockerfile`, exactly as given in the statement.
#term("05-build.txt", [Building the Flask image, listing and inspecting it.])

#q[Dockerfile instructions.]
- `FROM python:3.11-slim`: base image the new image is built on.
- `WORKDIR /app`: working directory for the next instructions and for the running container (created if missing).
- `COPY src dest`: copies files from the build context into the image.
- `RUN pip install ...`: executes a command at build time and saves the result as a new layer (here, installs Flask).
- `EXPOSE 5000`: documents the port the app listens on; it does not publish it (that is `-p`).
- `CMD ["python", "app.py"]`: default command run when a container starts.

Copying `requirements.txt` and installing before copying `app.py` lets Docker reuse the cached dependency layer when only the code changes.

#q[Final dot.] It is the *build context*: the directory whose content is sent to the daemon. `COPY` paths are relative to it, and the `Dockerfile` is looked up there by default.

== Task 5: Running, inspecting and managing the container
#term("06-run.txt", [Detached run with port mapping and `STUDENT_NAME`; the page shows the student name.])
#term("07-manage.txt", [`docker ps`, `logs`, `inspect`, then stop, list, start and remove.])

What each command reveals: `docker ps` shows the running container, its image, command, uptime and port mapping `5050->5000`. `docker logs` shows the container's stdout/stderr: Flask startup and the two HTTP requests (`GET /` and `GET /info`, status 200). `docker inspect` returns the full JSON configuration and state (status, start time, image, port bindings, environment variables including `STUDENT_NAME=Adel HB`, command, working directory, network); the output above is filtered with `--format`. After `docker stop` the container is `Exited (137)` (killed after the stop timeout, since `python` runs as PID 1 and ignores SIGTERM) but still exists; `docker start` restarts it with the same configuration; `docker rm -f` stops and deletes it.

#term("08-env.txt", [Testing the environment variable `APP_ENV=development`.])
#q[Effect of the environment variable.] `/info` returns `os.getenv('APP_ENV', 'not specified')`. Without `-e APP_ENV` the default is used ("not specified", Screenshot 6); with `-e APP_ENV=development` the same image answers "development". Configuration changes at run time without rebuilding the image.

= Part 3: Volumes and networking

== Task 6: Docker volumes
#term("09-volume.txt", [Volume creation, inspection and persistence test across two containers.])
#q[Why is the file still there?] The file is written in the named volume `adel-hb-lab-data`, stored by Docker outside the container (`/var/lib/docker/volumes/adel-hb-lab-data/_data`), not in the container's writable layer. Removing the container deletes only that layer; the volume has its own life cycle and is mounted again by `adel-hb-volume-test2`.

== Task 7: Connecting containers
#term("10-network.txt", [User-defined bridge network, name-based ping, listing and inspection, cleanup.])
#q[Bridge network.] A private virtual network on the host (a software switch). Containers attached to it get an IP in its subnet (here `192.168.158.0/24`), can talk to each other, and reach the outside through NAT on the gateway.

#q[Name resolution.] On a user-defined network Docker runs an embedded DNS server (`127.0.0.11` in each container). It resolves container names to their IP on that network, so `adel-hb-web-nginx` resolved to `192.168.158.2`.

#q[Why user-defined?] Automatic DNS by container name (the default `bridge` only offers IPs), better isolation (only attached containers can talk), and containers can be connected/disconnected at run time. Addresses change; names stay stable.

= Part 4: Docker Compose

== Task 8: Flask and Redis
Files in `adel-hb-compose-demo/`: `app.py`, `requirements.txt` (`Flask==3.0.3`, `redis==5.0.8`), `Dockerfile` and:
```yaml
services:
  web:
    build: .
    environment:
      STUDENT_NAME: "Adel HB"
    ports:
      - "5050:5000"
    depends_on:
      - redis

  redis:
    image: redis:7-alpine
```
#term("11-compose.txt", [`up --build -d`, `ps`, `logs`, four page loads (name and counter), then `down`.])

#q[Number of services.] Two: `web` (built from the Dockerfile) and `redis` (official image).

#q[Communication.] Compose creates a default network for the project (`adel-hb_default`) and attaches both services. Each service name is a DNS name on it, so `web` connects to `redis:6379` (`redis.Redis(host="redis")`). Redis is not published on the host.

#q[`depends_on`.] Defines start order: `redis` is created and started before `web`, and stopped after it. It waits for the container to start, not for Redis to be ready (that needs a `healthcheck` with `condition: service_healthy`).

#q[`docker compose up --build`.] Builds (or rebuilds) the images of services that have `build:`, then creates the network and containers and starts everything; `-d` runs it in the background.

#q[`docker run` vs Compose.] With `docker run` we must create the network, build the image, start each container with long command lines in the right order, and remove each resource by hand. Compose describes the whole application in one versioned YAML file and manages it as a project with one command (`up`, `ps`, `logs`, `down`), reproducible on any machine.

== Cleanup
#term("12-cleanup.txt", [Final cleanup of the lab resources.])
(The Compose project was already removed in Task 8, hence the warning.)

= Conclusion
An image is an immutable, layered template built from a Dockerfile; a container is a short-lived, isolated process started from it and configured at run time with ports and environment variables. Data that must survive a container belongs in a volume. User-defined bridge networks let containers find each other by name. Docker Compose turns several containers, their network and their configuration into one declarative, reproducible project.
