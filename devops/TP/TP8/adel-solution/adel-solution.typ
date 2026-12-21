#set document(title: "Infrastructure as Code, Automation and Container Orchestration", author: "Adel HADJ ARAB")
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
#let term(file, caption, size: 7pt) = figure(
  block(fill: rgb("#1e1e1e"), radius: 4pt, inset: 8pt, width: 100%,
    align(left, text(font: "DejaVu Sans Mono", size: size, fill: rgb("#e6e6e6"), {
      show raw.line: it => if it.text.starts-with("$ ") {
        text(fill: rgb("#7ee787"), weight: "bold", it)
      } else if it.text.trim() == "[...]" { text(fill: rgb("#7d8590"), it) } else { it }
      raw(read("logs/short/" + file), block: true, lang: "term")
    }))),
  caption: caption, kind: image, supplement: "Screenshot")
#show figure: set block(breakable: true)
#show figure.caption: set text(size: 8.5pt, fill: luma(70))
#let q(body) = text(weight: "bold", fill: accent, body)
#set table(stroke: 0.5pt + luma(190), inset: 5pt, fill: (_, y) => if y == 0 { rgb("#e8eef5") })
#show table: set text(size: 9pt)
#show table: set block(breakable: false)
#show table: set par(justify: false)

#align(center)[
  #block(text(14pt, weight: "bold", fill: accent)[TP8: Infrastructure as Code, Automation and Container Orchestration])
  #block(above: 0.5em, text(11pt)[Adel HADJ ARAB · identifier `adel-hb`])
  #block(above: 0.4em, text(9.5pt, fill: luma(90))[DevOps and Cloud Computing · Ameur Imane · USTHB · 2026/2027])
]

#block(fill: luma(245), inset: 9pt, radius: 3pt, width: 100%)[
  *Environment.* macOS (Apple Silicon), Docker 29.8.2 (OrbStack engine), Terraform 1.17.3 with provider `kreuzwerker/docker` 3.9.0, ansible-core 2.22.1, kubectl 1.33.9 and a local one-node Kubernetes 1.37.0 cluster created with `kind`. The screenshots are the real terminal output of each command (full logs in `logs/`); `[...]` marks trimmed lines and long identifiers are shortened. Pages were opened with `curl`, which returns the same body as the browser.

  *Adaptations to the statement.*
  - *Port:* port 5000 is used by the macOS AirPlay Receiver, so the first host port is *5050* instead of 5000. It then changes to *8080* as requested. The container port stays 5000.
  - *Docker host:* the provider looks for `/var/run/docker.sock`, which OrbStack does not create here. `DOCKER_HOST` was exported with the OrbStack socket, so `provider "docker" {}` is unchanged.
  - *Redis name:* `app.py` connects to `redis`, but the container is called `tp8-redis`. The network alias `redis` was added so that the name resolves.
  - *Log options:* OrbStack adds default log options to each container. Terraform saw them as a difference and also replaced Redis, which reset the counter. `ignore_changes = [log_opts]` avoids this.
]

= Part 1: Preparing the project

== Task 1 & 2: Application and working directory
The Flask + Redis visit counter of TP6 is reused in `tp8-iac/`. `app.py` connects to `redis.Redis(host="redis", port=6379)`. The `Dockerfile` exposes port 5000 (`EXPOSE 5000` was added to the TP6 version) and starts the application with `CMD ["python", "app.py"]`.
#term("01-files.txt", [Files of the project at the end of the lab.])
#term("02-build.txt", [Building the image `flask-redis-iac:1.0` and checking that it exists.], size: 6pt)

#q[Role of the Dockerfile.] It is the recipe of the image: base image, dependencies, source code, documented port and start command. Anyone can rebuild the same environment from this text file.

#q[Image vs container.] An image is a read-only template made of layers. A container is a running (or stopped) instance of it, with its own process, network and writable layer. One image can start many containers.

#q[Why `redis` and not `localhost`?] Each container has its own network namespace, so inside the Flask container `localhost` is the Flask container itself, where no Redis runs. The name `redis` is resolved by Docker's internal DNS to the IP address of the Redis container.

#q[Purpose of a Docker network.] It connects chosen containers, lets them find each other by name, and isolates them from other containers. Redis is reachable by Flask without being published on the host.

= Part 2: Infrastructure as Code with Terraform

== Task 3: Configuring the Docker provider
#term("03-init.txt", [`terraform init` installs the Docker provider; the configuration is valid.])

#q[Terraform provider.] A plugin that translates Terraform resources into calls to a platform's API. Here `kreuzwerker/docker` talks to the Docker Engine; other providers exist for AWS, Azure, Kubernetes, etc.

#q[Why `init` first?] It prepares the directory: it downloads the required providers, sets up the backend that stores the state, and writes `.terraform.lock.hcl` to fix the provider version. Without the provider, `plan` and `apply` do not know what a `docker_container` is.

#q[Purpose of `validate`.] It checks the syntax and internal consistency of the files (arguments, types, references) without contacting Docker or changing anything. It does not guarantee that `apply` will succeed: a used port, for example, is only detected at creation.

== Task 4: Defining the Docker infrastructure
Final `terraform/main.tf` (after Task 6; the external port was 5050 in this task):
#raw(read("tp8-iac/terraform/main.tf"), block: true, lang: "hcl")
#term("04-plan.txt", [`terraform plan`: four resources to add, nothing to change or destroy.])
The plan contains only the four expected resources, so it can be applied.
#term("05-apply.txt", [`terraform apply`, confirmed with `yes`.])
The order comes from the dependencies: the network and the image are created in parallel, then Redis, and finally Flask.
#term("06-verify.txt", [Containers and network created by Terraform; `redis` resolves from the Flask container.], size: 5.7pt)
#term("07-app.txt", [Three page loads, then the Flask logs: the counter increases, so Flask reaches Redis.], size: 6.6pt)

#q[Declared resources.] Four resources, described below.
#table(columns: (auto, auto, 1fr),
  [*Resource*], [*Real object*], [*Role*],
  [`docker_network.app_network`], [`tp8-app-network`], [Private bridge network shared by the two containers],
  [`docker_image.flask_image`], [`flask-redis-iac:1.0`], [Image built from the `Dockerfile` in `tp8-iac/`],
  [`docker_container.redis`], [`tp8-redis`], [Redis 7 server storing the counter, not published on the host],
  [`docker_container.flask`], [`tp8-flask`], [Web application, published on the host],
)

#q[Role of `docker_network.app_network`.] It creates the network to which both containers are attached, so they can communicate by name. Writing `docker_network.app_network.name` also tells Terraform to create the network before the containers.

#q[Why does Flask depend on Redis?] The application needs Redis to count visits. Nothing in the Flask block refers to the Redis resource, so Terraform cannot guess this link: `depends_on` states it. It guarantees the creation order, not that Redis is ready to answer.

#q[Purpose of the `ports` block.] It publishes a container port on the host: `external` is the host port, `internal` the port on which Flask listens. Without it, the page could not be opened from the browser.

#q[`plan` vs `apply`.] `plan` compares the configuration with the state and the real infrastructure, then displays the actions without executing them. `apply` computes the same plan, asks for confirmation, executes it and updates the state.

#q[How to verify the creation?] With `terraform state list` on the Terraform side, `docker ps`, `docker network ls` and `docker images` on the Docker side, and by opening the application.

= Part 3: Terraform lifecycle

== Task 5: Inspecting the state
#term("08-state.txt", [Generated files, tracked resources and details of the Flask container.])

#q[What does the state file maintain?] The link between each resource of the configuration and the real object: its identifier, its attributes (image, IP address, ports, environment variables) and its dependencies.

#q[Why compare configuration and state?] To compute the smallest set of actions. The configuration is what we want and the state is what Terraform created; it is first refreshed from Docker. The difference tells what to create, replace, destroy or leave unchanged. Without state, Terraform would not know which objects it manages.

#q[Why not commit `terraform.tfstate`?] It stores attributes in clear text, including environment variables, so passwords or tokens may appear in it, as well as details useful to an attacker. Two people using different copies could also damage the infrastructure. It is excluded here by `.gitignore`; in a team, a protected remote backend with locking is used.

== Task 6: Modifying the infrastructure
#term("09-port.txt", [The external port becomes 8080: only the Flask container is replaced.])
#term("10-port-check.txt", [The application answers on 8080, no longer on 5050, and the plan is empty.], size: 5.7pt)

#q[How did Terraform find the change?] It compared the file (`external = 8080`) with the state (`5050`). Docker cannot change the published port of an existing container, so the provider marks this attribute `forces replacement`: the container is destroyed and recreated. The network, the image and Redis are not touched, which is why the counter continues at *4*. The last `plan` reports no changes: real and desired states match.

#q[Why is the internal port still 5000?] Flask still listens on 5000 inside its container (`app.run(port=5000)`). Only the host side of the mapping changed: `8080->5000`.

#q[What changed?] Only the Flask container: it has a new identifier and a new port mapping (`1 added, 0 changed, 1 destroyed`).

#q[Advantage of a desired state.] We describe the result, not the steps. Terraform finds the necessary actions, and running it again changes nothing. The file can be versioned, reviewed, reused, and used to rebuild the same environment.

== Task 7: Destroying the infrastructure
#term("11-destroy.txt", [`terraform destroy`, then verification: no container, no network, empty state.])

#q[Purpose of `terraform destroy`.] It deletes all the resources tracked in the state, in the reverse order of dependencies: Flask before Redis, and the network last.

#q[Does it remove the source files?] No. `app.py`, the `Dockerfile` and `main.tf` are still there; only managed resources are deleted. This includes the image `flask-redis-iac:1.0`, which can be rebuilt.

#q[Why understand its impact first?] The operation cannot be undone. In production it would stop the service and could delete databases. Here the counter was lost because Redis had no volume. The list of resources must be read before typing `yes`.

= Part 4: Configuration management with Ansible

== Task 8: A simple playbook
The file `configure.yml` is the one given in the statement.
#raw(read("tp8-iac/configure.yml"), block: true, lang: "yaml")
#term("12-ansible.txt", [First run (`changed=2`), created files, and second run (`changed=0`).])
The second run was added to show *idempotence*: the directory and file already have the requested state, so Ansible answers `ok` and modifies nothing. The warning is normal: no inventory is needed for `localhost`.

#q[Ansible playbook.] A YAML file that lists, for a group of machines, the ordered tasks that bring them to the desired state. Each task calls a module.

#q[Purpose of `hosts: localhost`.] It selects the target machines, here the local one. With `connection: local`, Ansible runs the tasks directly, without SSH.

#q[Role of the `file` module.] It manages the properties of files and directories: existence, type, permissions, owner. Here it ensures that `./deployment` is a directory with mode `0755`. The `copy` module then writes the content of `README.txt`.

#q[Terraform vs Ansible.] Terraform _provisions_: it creates and deletes infrastructure (networks, servers, containers) and tracks it in a state file. Ansible _configures_ existing machines (packages, files, services) by running ordered tasks, without a state file.

= Part 5: Container orchestration with Kubernetes

== Task 9: Verifying the environment
#term("13-k8s-cluster.txt", [The node is `Ready` and `kubectl` reaches the cluster.])

== Task 10: Creating a Deployment
Final `nginx-deployment.yaml` (the first version had `replicas: 2`):
#raw(read("tp8-iac/nginx-deployment.yaml"), block: true, lang: "yaml")
#term("14-k8s-apply.txt", [Deployment applied with two replicas: two Pods are running.])
#term("15-k8s-scale.txt", [Scaling to three replicas: a third Pod is created, the first two are kept.])
As an additional test, one Pod was deleted by hand:
#term("16-k8s-heal.txt", [Self-healing: the deleted Pod is replaced by a new one, `4blmx`.])
#term("17-k8s-delete.txt", [Removing the Deployment also removes its Pods.])

#q[Kubernetes cluster.] A set of machines (nodes) managed together. The control plane stores the desired state and takes decisions; the worker nodes run the containers. Here one node plays both roles.

#q[Pod.] The smallest unit deployed by Kubernetes: one or more containers sharing the same IP address and volumes. Pods are temporary and replaceable.

#q[Role of a Deployment.] It describes the desired Pods (image, number, labels) and keeps them running through a ReplicaSet. It also handles rolling updates and rollbacks.

#q[Meaning of `replicas: 2`.] Two identical Pods must run at all times.

#q[What happens with 3?] Kubernetes sees two Pods for three desired and creates only the missing one. The existing Pods are not restarted, as Screenshot 15 shows.

#q[Kubernetes vs Docker.] Docker builds images and runs containers on one machine. Kubernetes does not build images: it decides where containers run on a cluster, and handles their number, network and recovery.

#q[Why an orchestration platform?] It automates the life of many containers: scheduling on nodes, scaling, replacement after a failure, load balancing and progressive updates.

= Part 6: The complete DevOps workflow

== Task 11: Role of each tool
#table(columns: (auto, 1fr),
  [*Tool*], [*Main responsibility*],
  [GitHub Actions], [Runs the CI/CD pipeline on each push: tests, image build, publication, and possibly deployment],
  [Docker], [Packages the application and its dependencies in an image and runs it as a container],
  [Terraform], [Creates, modifies and destroys the infrastructure from declarative files],
  [Ansible], [Configures existing machines: files, packages, services, operational tasks],
  [Kubernetes], [Runs containers on a cluster: scheduling, scaling, recovery, updates],
  [GHCR], [Stores and distributes the versioned Docker images],
)

== Comparison of the four tools
#table(columns: (auto, 1fr, 1fr, 1fr, 1fr),
  [], [*Terraform*], [*Ansible*], [*Docker*], [*Kubernetes*],
  [*Purpose*], [Provisioning], [Configuration], [Packaging, execution], [Orchestration],
  [*File*], [`main.tf` (HCL)], [`configure.yml` (YAML)], [`Dockerfile`], [`nginx-deployment.yaml`],
  [*Approach*], [Declarative], [Ordered tasks, idempotent modules], [Build instructions], [Declarative],
  [*State*], [`terraform.tfstate`], [None, checks the target at each run], [Local engine], [Stored in the cluster (etcd)],
  [*Corrects drift*], [At the next `apply`], [At the next run], [No (restart policy only)], [Continuously],
  [*In this TP*], [Network, image, two containers], [`deployment/` directory], [Flask image], [2 then 3 nginx Pods],
)

== Main commands
#table(columns: (auto, 1fr),
  [*Command*], [*Effect*],
  [`terraform init`], [Downloads the providers and prepares the directory],
  [`terraform validate`], [Checks the configuration without touching the infrastructure],
  [`terraform plan`], [Shows the actions that would be executed],
  [`terraform apply`], [Executes the plan after confirmation and updates the state],
  [`terraform state list` / `show`], [Lists the tracked resources / shows one in detail],
  [`terraform destroy`], [Deletes all the managed resources],
  [`ansible-playbook configure.yml`], [Runs the tasks of the playbook on the target hosts],
)

== Questions
#q[IaC vs container orchestration.] IaC describes the infrastructure in versioned files and acts when it is run. Orchestration manages the containers on this infrastructure and acts all the time: a deleted Pod is replaced without any command, whereas a deleted Terraform container only comes back at the next `apply`.

#q[Can Terraform replace Kubernetes?] No. Terraform can create a cluster and even declare Deployments in it, but it stops after `apply`. It does not monitor containers, restart Pods or balance traffic. The two are complementary.

#q[Can Ansible replace Terraform?] Partly. Ansible has modules to create cloud resources, but it has no state file, so it does not compute a global plan or know by itself what to delete. Terraform is better for the life cycle of infrastructure, Ansible for the configuration of machines.

#q[Role of Docker.] It provides the common unit of delivery: the same image is tested in CI, stored in GHCR and executed in production, by Docker or by Kubernetes.

#q[Where does CI/CD meet provisioning and deployment?] After the tests pass and the image is published. The delivery stage can then run `terraform plan` and `apply`, launch an Ansible playbook, and update the image version with `kubectl apply`. An approval is often required before production.

#q[How do TP7 and TP8 complement one another?] TP7 automates the path of the _application_: Git push, Pytest, image build, publication in GHCR. TP8 automates the _environment_ that receives it. Together they give the following chain:

#align(center, block(inset: 6pt, text(9pt)[
  Git push → GitHub Actions (tests, build) → GHCR (image) → Terraform (infrastructure) \ → Ansible (configuration) → Kubernetes (execution, scaling, recovery)
]))

= Cleanup
The Terraform resources were destroyed (Task 7), the Deployment was deleted and the local cluster was removed with `kind delete cluster`. No state file is included in the submission.

= Conclusion
Terraform describes infrastructure in files, shows the changes before making them, and remembers in its state what it manages: changing one port replaced one container and left the rest intact. Ansible automates configuration with repeatable tasks: the second run changed nothing. Kubernetes keeps the requested number of containers running, even after a Pod is lost. The three share the same idea: describe the desired result and let the tool reach it. They extend the TP7 pipeline, which stops at a tested and published image, up to an environment that is also versioned, reproducible and automated.
