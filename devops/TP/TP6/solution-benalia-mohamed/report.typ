#set document(title: "TP6: Docker and Containerization", author: "Mohamed Benalia")
#set page(paper: "a4", margin: (x: 2cm, y: 2cm), numbering: "1",
  header: context if counter(page).get().first() > 1 [
    #set text(9pt, fill: gray)
    TP6: Docker and Containerization #h(1fr) Mohamed Benalia
  ])
#set text(font: "New Computer Modern", size: 10.5pt, lang: "en")
#set par(justify: true)
#set heading(numbering: none)
#show heading.where(level: 1): it => { v(0.6em); it; v(0.2em) }
#show raw.where(block: false): box.with(fill: luma(240), inset: (x: 3pt, y: 0pt), outset: (y: 3pt), radius: 2pt)

// Terminal capture: real command output saved during the lab
#let term(path, caption: none) = figure(
  block(width: 100%, fill: rgb("#1e1e2e"), radius: 4pt, inset: 8pt, clip: true,
    align(left, text(fill: rgb("#cdd6f4"), size: 7.5pt, raw(read(path), block: true)))),
  caption: caption, kind: "capture", supplement: [Capture],
)
#let shot(path, url, caption: none) = figure(
  block(stroke: 0.6pt + luma(170), radius: 4pt, clip: true, width: 85%)[
    #block(fill: luma(235), width: 100%, inset: (x: 8pt, y: 5pt),
      align(left, text(8pt, font: "DejaVu Sans Mono")[#sym.circle.filled.small #h(4pt) #url]))
    #image(path, width: 100%)
  ],
  caption: caption, kind: "capture", supplement: [Capture],
)
#let qa(q, body) = block(above: 0.9em, below: 0.6em)[
  *Q: #q* \
  #body
]

// ---------- Title ----------
#align(center)[
  #text(9pt)[USTHB, Computer Science Department #h(1fr) 5#super[th] Year Software Engineering, 2026/2027] \
  #line(length: 100%, stroke: 0.5pt)
  #v(1.2em)
  #text(18pt, weight: "bold")[TP6: Docker and Containerization] \
  #v(0.2em)
  #text(12pt, style: "italic")[Application Packaging and Deployment] \
  #v(0.8em)
  Module: DevOps and Cloud Computing #h(2em) Instructor: Ameur Imane \
  Student: *Mohamed Benalia* #h(2em) Identifier: `mohamed-benalia`
  #v(0.4em)
  #line(length: 100%, stroke: 0.5pt)
]

*Environment.* macOS (Apple Silicon, arm64), Docker Engine 29.8.2 (OrbStack context), Docker Compose v5.5.0.
Every image, container, volume, network and Compose project uses the identifier `mohamed-benalia`.

*Note on port 5000.* On macOS, the AirPlay Receiver service (`ControlCenter`) listens on TCP port 5000, so
`-p 5000:5000` cannot bind. The host port was therefore changed to *5050* (`-p 5050:5000` and `"5050:5000"` in
Compose). The container still listens on port 5000; only the host side of the mapping changes. Port 5001
(Task 5, step 9) was used as written.

*Note on listings.* The Docker host also runs unrelated projects. To keep captures readable, listings are
filtered with `--filter name=mohamed-benalia` (or by image name).

#outline(depth: 2, indent: auto)

= Part 1: Exploring Docker

== Task 1: Docker Architecture and Containers

`docker --version` prints the client version. `docker info` queries the daemon and shows server version,
storage driver, number of containers and images, and so on. `docker run` pulls the image if missing,
creates a container and starts it.

#term("logs/01_version.txt", caption: [Docker version])
#term("logs/x_info.txt", caption: [`docker info` (first lines)])
#term("logs/03_hello.txt", caption: [Running the `hello-world` container])

#qa[What is Docker Engine? Briefly describe the Docker client and daemon.][
  Docker Engine is the client-server application that builds and runs containers. It has three parts:
  the *daemon* (`dockerd`), a long-running background process that manages images, containers, networks
  and volumes; a *REST API* exposed by the daemon; and the *client* (`docker` CLI), which turns user
  commands into API calls. The output above shows this flow: the client contacted the daemon, the daemon
  pulled the image from Docker Hub, created the container and streamed its output back to the client.
]
#qa[What is the difference between a Docker image and a container?][
  An *image* is a read-only, layered template (filesystem plus metadata such as the default command). A
  *container* is a running (or stopped) instance of an image: Docker adds a thin writable layer on top of the
  image layers and gives it its own process space, network and resources. One image can start many
  containers.
]
#qa[Does the `hello-world` container remain running after displaying its message? Explain.][
  No. A container lives as long as its main process (PID 1). The `/hello` program prints its message and
  exits with code 0, so the container stops right away. `docker ps -a` shows it as `Exited (0)`.
]
#qa[Give two differences between a virtual machine and a container.][
  + *Isolation level:* a VM virtualizes hardware and runs a full guest OS with its own kernel on a hypervisor.
    A container shares the host kernel and is isolated with namespaces and cgroups.
  + *Weight and speed:* VM images are gigabytes and boot in tens of seconds. Container images are megabytes
    (`hello-world` is 18.5 kB) and start in under a second, so many more fit on one host.
]

== Task 2: Exploring Images and Containers

`docker images` lists local images. `docker ps` lists running containers only. `docker ps -a` also lists
stopped ones.

#term("logs/04_images.txt", caption: [Listing images])
#term("logs/05_ps.txt", caption: [`docker ps`: no lab container is running])
#term("logs/06_ps_a.txt", caption: [`docker ps -a`: the stopped container `mohamed-benalia-hello` created from `hello-world`])

`docker ps` shows nothing because `mohamed-benalia-hello` already exited. `docker ps -a` shows it with image
`hello-world`, command `/hello` and status `Exited (0)`.

#term("logs/07_ubuntu.txt", caption: [Interactive Ubuntu container, `cat /etc/os-release`, then exit])

#qa[What is the purpose of the `-it` options?][
  `-i` (interactive) keeps the container's standard input open, so it can read what we type. `-t` allocates
  a pseudo-terminal (TTY), which gives a proper shell prompt, line editing and colors. Together they let us
  use `bash` inside the container like a normal terminal.
]
#qa[What happens when you exit the container?][
  `exit` ends `bash`, which is the container's main process, so the container stops (`Exited (0)`). It is
  *not* removed: it still appears in `docker ps -a` and can be restarted with `docker start -ai
  mohamed-benalia-ubuntu`. It would only be removed automatically if it had been started with `--rm`.
]

= Part 2: Building and Running Your Own Docker Image

== Task 3: Creating a Flask Application

Project directory `mohamed-benalia-docker-flask-lab/`:

#grid(columns: (1.5fr, 1fr), gutter: 8pt,
  [*app.py* #raw(read("mohamed-benalia-docker-flask-lab/app.py"), lang: "python", block: true)],
  [*requirements.txt* #raw(read("mohamed-benalia-docker-flask-lab/requirements.txt"), block: true)
   *Dockerfile* #raw(read("mohamed-benalia-docker-flask-lab/Dockerfile"), lang: "dockerfile", block: true)],
)

== Task 4: Creating a Dockerfile and Building the Image

#term("logs/x_build.txt", caption: [Building the Flask image (key build steps)])
#term("logs/09_images_flask.txt", caption: [The new image in the local image list])
#term("logs/x_inspect_image.txt", caption: [`docker image inspect` (excerpt): exposed port, workdir, default command, 8 layers])

#qa[Explain the purpose of the Dockerfile instructions.][
  #table(columns: (auto, 1fr), stroke: 0.4pt + luma(180), inset: 5pt,
    [`FROM python:3.11-slim`], [Base image to start from: a minimal Debian with Python 3.11. Must be the first instruction.],
    [`WORKDIR /app`], [Sets (and creates) the working directory for the next instructions and for the running container.],
    [`COPY src dest`], [Copies files from the build context into the image (`requirements.txt`, then `app.py`).],
    [`RUN pip install ...`], [Runs a command *at build time* and saves the result as a new layer (here, installs Flask).],
    [`EXPOSE 5000`], [Documents that the app listens on port 5000. It does not publish the port; `-p` does that.],
    [`CMD ["python", "app.py"]`], [Default command run *when a container starts*. Can be overridden on `docker run`.],
  )
  Copying `requirements.txt` and running `pip install` *before* copying `app.py` uses the layer cache:
  changing the code does not reinstall the dependencies.
]
#qa[What is the role of the final dot (`.`) in the `docker build` command?][
  It is the *build context*: the directory whose content is sent to the daemon. `COPY` paths are relative to
  it, and by default Docker looks for the `Dockerfile` there. Here it is the current directory,
  `mohamed-benalia-docker-flask-lab/`.
]

== Task 5: Running, Inspecting, and Managing the Container

`-d` runs the container in the background, `--name` names it, `-p 5050:5000` maps host port 5050 to container
port 5000, and `-e` sets an environment variable.

#term("logs/11_run.txt", caption: [Running the container in detached mode and querying it])
#shot("screenshots/task5_home.png", "http://localhost:5050/", caption: [Browser: the page shows the student name])
#shot("screenshots/task5_info.png", "http://localhost:5050/info", caption: [Browser: `/info` without `APP_ENV`])

#term("logs/12_ps.txt", caption: [`docker ps`: container status, port mapping, name])
#term("logs/13_logs.txt", caption: [`docker logs`: Flask startup and the HTTP requests received])
#term("logs/x_inspect_cont.txt", caption: [`docker inspect` (excerpt)])

What each command reveals:
- `docker ps`: running containers with ID, image, command, uptime, port mapping (`0.0.0.0:5050->5000/tcp`) and name.
- `docker logs`: the container's stdout/stderr, here the Flask startup messages and one access-log line per request.
- `docker inspect`: full JSON configuration and state: image, state and start time, environment variables
  (`STUDENT_NAME=Mohamed Benalia`), internal IP address on the bridge network, port bindings, mounts, and so on.

#term("logs/15_lifecycle.txt", caption: [Stop, list all, restart and remove the container])

`docker stop` sends SIGTERM, then SIGKILL after 10 s (the Flask dev server does not handle SIGTERM, hence
`Exited (137)`). The stopped container stays in `docker ps -a`. `docker start` restarts the same container
with the same configuration. `docker rm -f` stops and deletes it.

#term("logs/20_env.txt", caption: [Running with `APP_ENV=development` on port 5001])
#shot("screenshots/task5_env_info.png", "http://localhost:5001/info", caption: [Browser: `/info` now shows `development`])

#qa[Explain how the environment variable changes the application's response.][
  The `/info` route returns `os.getenv('APP_ENV', 'not specified')`. Without `-e APP_ENV`, the variable does
  not exist in the container, so the default is used: "Application running in container: not specified".
  With `-e APP_ENV=development`, Docker injects the variable into the container's environment and the same
  image answers "Application running in container: development". The image is unchanged: only runtime
  configuration differs, which is how one image is reused across environments (dev, test, prod).
]

The container was then removed with `docker rm -f mohamed-benalia-flask-env`.

= Part 3: Docker Volumes and Networking

== Task 6: Docker Volumes

#term("logs/30_volume.txt", caption: [Volume persistence test])

#qa[Why is the file still available after the first container has been removed?][
  The file was written to `/data`, which is a mount of the *named volume* `mohamed-benalia-lab-data`, not to the
  container's writable layer. A volume is stored by Docker outside any container (here
  `/var/lib/docker/volumes/mohamed-benalia-lab-data/_data`) and has its own life cycle. `docker rm` deletes the
  container and its writable layer, but not the volume. A new container mounting the same volume therefore
  sees the same data.
]

Note: the TP sheet writes `Firstname-Lastname-labdata` in step 8 (missing hyphen). Using that name would
create a *new, empty* volume, so the correct name `mohamed-benalia-lab-data` was used.

== Task 7: Docker Networking: Connecting Containers

#term("logs/x_network.txt", caption: [User-defined bridge network and name-based connectivity])

#qa[What is a bridge network?][
  A bridge network is a software switch (a Linux bridge) on the Docker host. Containers attached to it get an
  IP address on a private subnet (here `192.168.156.0/24`) and can talk to each other directly. Traffic to
  the outside goes through NAT on the host, and only ports published with `-p` are reachable from outside.
]
#qa[How does the second container resolve the name `mohamed-benalia-web-nginx`?][
  On user-defined networks, Docker runs an *embedded DNS server* (at `127.0.0.11` inside each container). It
  maps each container name (and network alias) to its IP on that network. The busybox container asked this
  DNS for `mohamed-benalia-web-nginx`, received `192.168.156.2`, and the ping succeeded (4/4 packets, 0% loss).
]
#qa[Why is a user-defined bridge network useful?][
  - Automatic DNS resolution by container name. The default `bridge` network only allows IP addresses (or the
    deprecated `--link`).
  - Better isolation: only containers attached to the network can reach each other.
  - Containers can be connected and disconnected on the fly, and settings (subnet, gateway) can be customized.
  - IP addresses can change on restart, but names stay stable, so services can reference each other reliably.
]

The exercise was cleaned up with `docker rm -f mohamed-benalia-web-nginx` and `docker network rm mohamed-benalia-app-net`.

= Part 4: Multi-Container Deployment with Docker Compose

== Task 8: Flask and Redis with Docker Compose

Project directory `mohamed-benalia-compose-demo/`:

#grid(columns: (1.5fr, 1fr), gutter: 8pt,
  [*app.py* #raw(read("mohamed-benalia-compose-demo/app.py"), lang: "python", block: true)],
  [*requirements.txt* #raw(read("mohamed-benalia-compose-demo/requirements.txt"), block: true)
   *docker-compose.yml* #raw(read("mohamed-benalia-compose-demo/docker-compose.yml"), lang: "yaml", block: true)],
)
The `Dockerfile` is the same as in Task 4, without `EXPOSE`.

#term("logs/x_compose_up.txt", caption: [`docker compose up --build -d`])
#term("logs/51_compose_ps.txt", caption: [Status of the services])
#term("logs/53_compose_curl.txt", caption: [The visit counter increases at every request])
#shot("screenshots/compose_visits.png", "http://localhost:5050/", caption: [Browser: student name and visit counter (6th visit)])
#term("logs/52_compose_logs.txt", caption: [`docker compose logs`: Redis startup and Flask requests])
#term("logs/54_compose_down.txt", caption: [`docker compose down` removes the containers and the network])

#qa[How many services are defined in the `docker-compose.yml` file?][
  Two: `web` (built from the local Dockerfile) and `redis` (from the `redis:7-alpine` image).
]
#qa[How do the `web` and `redis` services communicate?][
  Compose creates a default network for the project (`mohamed-benalia_default`) and attaches both services to it.
  Each service is reachable by its *service name* through Docker's embedded DNS. The Flask app connects with
  `redis.Redis(host="redis", port=6379)`, so `redis` resolves to the Redis container. Port 6379 is not
  published on the host: only `web` is exposed (5050), Redis stays internal.
]
#qa[What is the role of `depends_on`?][
  It sets the start order: Compose starts `redis` before `web` (and stops them in reverse order), as the logs
  show. In this short form it only waits for the container to *start*, not for Redis to be *ready*. For that,
  a `healthcheck` with `depends_on: redis: condition: service_healthy` is needed. It works here because the
  app only connects to Redis on the first request.
]
#qa[What does `docker compose up --build` do?][
  It builds (or rebuilds) the images of services that have a `build:` section (here `mohamed-benalia-web`), pulls
  missing images (`redis:7-alpine`), creates the project network, then creates and starts all containers.
  `-d` runs them in the background, and `-p mohamed-benalia` sets the project name used as a prefix for every resource.
]
#qa[Compare individual `docker run` commands with Docker Compose.][
  #table(columns: (auto, 1fr, 1fr), stroke: 0.4pt + luma(180), inset: 5pt,
    [], [*Individual `docker run`*], [*Docker Compose*],
    [Configuration], [Long command lines typed by hand, easy to forget an option], [Declarative YAML file, versioned with the code],
    [Network], [Must create a network and attach each container manually], [Default project network created automatically, with DNS by service name],
    [Order], [Start containers in the right order yourself], [`depends_on` handles start and stop order],
    [Build], [Separate `docker build` for each image], [`--build` builds all images in one step],
    [Lifecycle], [One `run`/`stop`/`rm` per container], [One `up` / `down` / `logs` / `ps` for the whole stack],
    [Reproducibility], [Depends on the person running the commands], [Same result on every machine],
  )
  `docker run` is fine for a single container or a quick test. Compose is better as soon as an application
  has several cooperating services.
]

= Cleanup

#term("logs/60_cleanup.txt", caption: [Removing the remaining lab containers and the named volume])

Before removal, each resource was checked to belong to this lab (`mohamed-benalia` prefix). The containers
`mohamed-benalia-hello` and `mohamed-benalia-ubuntu` from Part 1 were also removed. The final listings show that no
lab container or volume remains.

= Conclusion

This lab covered the full path from a single container to a multi-container application:
- *Images* are read-only, layered templates built from a Dockerfile. Instruction order matters for the layer
  cache, and the build context defines what `COPY` can reach.
- *Containers* are running instances of images. They live as long as their main process and keep their
  writable layer until removed. `docker ps`, `logs`, `inspect`, `stop`, `start` and `rm` cover their life
  cycle, and environment variables configure the same image differently at runtime.
- *Volumes* store data outside the container life cycle, so data survives when containers are removed or
  replaced.
- *Networking*: user-defined bridge networks give isolation and name-based discovery through Docker's
  embedded DNS. Port mapping (`-p`) is the only way in from the host, as the port 5000 conflict with macOS
  AirPlay showed.
- *Docker Compose* describes a whole stack (services, build, environment, ports, dependencies) in one file
  and manages it with a few commands, which makes multi-container deployments reproducible.
