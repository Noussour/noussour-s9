# TP8: Infrastructure as Code, Automation and Container Orchestration

<p class="subtitle">Provisioning and Managing a Flask + Redis Application Using Terraform, Ansible and Kubernetes</p>

<p class="meta"><b>Student:</b> Mohamed Benalia &nbsp;·&nbsp; <b>Module:</b> DevOps and Cloud Computing &nbsp;·&nbsp; <b>Instructor:</b> Ameur Imane &nbsp;·&nbsp; USTHB, 5th Year Software Engineering, 2026/2027</p>

## Environment and notes

- **Tools:** Docker Engine, Terraform v1.17.3 with the `kreuzwerker/docker` provider v3.9.0, Ansible (ansible-core 2.22.1)
  and a local single-node Kubernetes cluster driven with `kubectl`. No cloud account is used: Terraform manages local
  Docker resources only.
- **Host ports:** ports 5000 and 8080 were already taken by other services on the workstation. The Flask container was
  therefore published on 5050 in Task 4 and moved to 8081 in Task 6 (`5050` to `8081`). The internal container port stays
  5000 throughout.
- **Redis DNS alias:** the application connects to the host name `redis`, but Terraform names the container `tp8-redis`.
  The attribute `aliases = ["redis"]` was added under `networks_advanced` of the Redis container so that Docker's
  embedded DNS resolves `redis` on `tp8-app-network` without changing `app.py`.
- **Listings:** the Docker host also runs unrelated projects, so listings are filtered with `--filter name=tp8`.
- **Student name:** the Flask container receives `STUDENT_NAME=Mohamed Benalia`.

## Part 1: Preparing the Project

### Task 1 and Task 2: Application verification and working directory

The Flask + Redis visit counter from TP6 was copied into a dedicated `tp8-iac/` directory with a `terraform/`
subdirectory. The Dockerfile exposes port 5000 and starts `app.py`, which connects to Redis with `host="redis"` on
port 6379.

@term logs/01_tree.txt | Final `tp8-iac/` project structure
@files tp8-iac/app.py, tp8-iac/requirements.txt ; tp8-iac/Dockerfile

The image was built locally and verified:

@term logs/02_build.txt | Building and verifying `flask-redis-iac:1.0`

@qa What is the role of the Dockerfile?
A Dockerfile is a declarative recipe of instructions (`FROM`, `WORKDIR`, `COPY`, `RUN`, `EXPOSE`, `CMD`) that Docker
executes to assemble a reproducible, self-contained image holding the runtime, the dependencies and the application code.
@end

@qa What is the difference between a Docker image and a container?
An **image** is an immutable, read-only layered template. A **container** is a running (or stopped) instance of an image:
Docker adds a thin writable layer and isolated process, filesystem and network namespaces. Several containers can run from
the same image.
@end

@qa Why does the Flask application use the hostname redis instead of localhost?
Every container has its own network namespace and loopback interface. Inside the Flask container, `localhost` is the
Flask container itself, where no Redis server listens. The name `redis` is resolved by Docker's embedded DNS on the
shared user-defined network to the IP address of the Redis container.
@end

@qa What is the purpose of a Docker network?
A Docker network gives containers isolated virtual networking, automatic name resolution by container name or alias, and
keeps back-end services such as Redis (port 6379) private instead of publishing them on the host.
@end

## Part 2: Infrastructure as Code with Terraform

### Task 3: Configuring the Docker provider

`main.tf` declares the `kreuzwerker/docker` provider (`~> 3.0`). `terraform init` downloads it and writes the lock file;
`terraform validate` checks the configuration.

@term logs/03_init.txt | `terraform init` and `terraform validate`

@qa What is a Terraform provider?
A provider is a plugin that translates Terraform's declarative resource blocks into API calls against a target platform
(a public cloud, Kubernetes or, here, the local Docker Engine through `kreuzwerker/docker`).
@end

@qa Why is terraform init executed before terraform plan or terraform apply?
`terraform init` prepares the working directory: it sets up the state backend, downloads the provider binaries into
`.terraform/` and pins their versions in `.terraform.lock.hcl`. Without the plugins, `plan` and `apply` cannot interpret
the resources.
@end

@qa What is the purpose of terraform validate?
It checks the configuration locally for syntax errors, unknown blocks or attributes, type mismatches and broken
references, without contacting Docker or reading state.
@end

### Task 4: Defining and provisioning the Docker infrastructure

Four resources were declared. The listing is the final state of the file: the first apply used `external = 5050`, and Task 6
changed it to 8081.

@files tp8-iac/terraform/main.tf ; tp8-iac/configure.yml

`terraform plan` previewed the four resources before anything changed in Docker:

@term logs/04_plan.txt | `terraform plan` previewing the four resources (condensed)
@term logs/05_apply.txt | `terraform apply` creating the network, the image and both containers
@term logs/06_ps.txt | Containers and network created by Terraform
@term logs/07_curl.txt | Repeated requests on port 5050 increment the Redis counter
@term logs/08_logs.txt | Flask container logs

@qa Which resources were declared in the Terraform configuration?
Four: `docker_network.app_network` (the `tp8-app-network` bridge), `docker_image.flask_image` (`flask-redis-iac:1.0`
built from the parent directory), `docker_container.redis` (`tp8-redis`, Redis 7 Alpine, alias `redis`) and
`docker_container.flask` (`tp8-flask`, receives `STUDENT_NAME` and publishes port 5000).
@end

@qa What is the role of docker_network.app_network?
It creates the dedicated bridge network shared by `tp8-flask` and `tp8-redis`. It isolates their traffic from the default
bridge and lets the name `redis` be resolved.
@end

@qa Why does the Flask container depend on the Redis container?
The route `/` calls `cache.incr("visits")` immediately. `depends_on = [docker_container.redis]` makes Terraform create
and start Redis first, and destroy Flask before Redis.
@end

@qa What is the purpose of the ports block?
It publishes the container port (`internal = 5000`, where Flask listens) on a host port (`external`) so that a browser
or `curl` on the host can reach it.
@end

@qa What is the difference between terraform plan and terraform apply?
`plan` is a read-only dry run: it refreshes the state, compares it with the configuration and prints the proposed
changes. `apply` executes the plan through the provider API and updates `terraform.tfstate`.
@end

@qa How can you verify that Terraform created the resources?
From Docker (`docker ps`, `docker network ls`, `docker logs tp8-flask`, the web page) and from Terraform
(`terraform state list` and `terraform state show`).
@end

## Part 3: Terraform Lifecycle and Infrastructure Management

### Task 5: Inspecting the state

After `apply`, Terraform wrote `terraform.tfstate` (about 11 KB of JSON) in the `terraform/` directory. The state lists the
exact container IDs, the image digest, the assigned IP address, the environment and the port binding.

@term logs/09_state.txt | Directory contents, `terraform state list` and `terraform state show docker_container.flask` (condensed)

Terraform keeps the state as its authoritative mapping between the resource addresses in the `.tf` files and the real
objects (container IDs, network ID), together with cached attributes and dependencies. Without it Terraform could not know
which objects it owns, compute a minimal difference or destroy them cleanly.

@qa What information does the Terraform state file maintain?
The state format version and serial, the mapping from each declared resource to its real provider ID, every resolved
attribute (IP addresses, image digests, environment variables, port mappings) and the dependency graph.
@end

@qa Why does Terraform need to compare the configuration with the current state?
To compute the exact difference between the desired state (the `.tf` files) and the known real state. That is what makes
Terraform declarative and idempotent: it creates only what is missing, changes or replaces only what differs and leaves
the rest alone.
@end

@qa Why should terraform.tfstate not be committed to a public Git repository?
The state stores full resource attributes in plain JSON, which often includes passwords, keys, tokens and internal network
details. Teams keep it in an encrypted remote backend and list it in `.gitignore`. This repository ignores it for that reason.
@end

### Task 6: Modifying the infrastructure

The external port of the Flask container was changed from 5050 to 8081 in `main.tf` (8081 instead of 8080 because 8080 was
already used on the workstation). `ports.external` cannot be changed on a running container, so the plan marks the
container for replacement (`-/+`, `# forces replacement`). Terraform also replaced `tp8-redis` because the Docker daemon
adds default log options that Terraform reads as a difference from the declared resource. As a result the in-memory
Redis counter restarted at 1. The network and the image were not touched.

@term logs/10_port.txt | Port update 5050 to 8081: plan, apply, `docker ps` and `curl`

@qa Why is the internal container port still 5000?
The application inside the container still listens on 5000 (`app.run(host="0.0.0.0", port=5000)`). Only the host-side
forwarding changed (`0.0.0.0:8081->5000/tcp`).
@end

@qa What changed in the infrastructure after applying the new configuration?
The old `tp8-flask` container (`9abe497b0dc4`, port 5050) was destroyed and replaced by a new one (`7d79a7a63073`) published
on 8081. The network `tp8-app-network` and the image `flask-redis-iac:1.0` were unchanged.
@end

@qa What is the advantage of describing the desired state in a configuration file?
Changes are version-controlled, reviewable, repeatable on other machines and previewable with `terraform plan`. This replaces
manual imperative steps and avoids configuration drift.
@end

### Task 7: Destroying the infrastructure

`terraform destroy` removed the four resources in reverse dependency order. Afterwards no `tp8` container or network
remained.

@term logs/11_destroy.txt | `terraform destroy` and verification that the resources are gone

@qa What is the purpose of terraform destroy?
It removes every resource tracked in the state, in safe reverse dependency order, so an environment can be torn down
cleanly without orphaned resources or unnecessary cost.
@end

@qa Does terraform destroy remove the local application source files?
No. It deletes only the provisioned resources (containers, built image, network). `app.py`, the Dockerfile and `main.tf`
stay on disk.
@end

@qa Why is it important to understand the impact of destroy before confirming it?
`destroy` is irreversible. Aimed at the wrong workspace or environment it permanently deletes databases, volumes or
servers, causing downtime and data loss, so the plan must be read before typing `yes`.
@end

## Part 4: Configuration Management with Ansible

### Task 8: A simple Ansible playbook

`configure.yml` (shown above next to `main.tf`) runs on the local machine (`hosts: localhost`, `connection: local`) and
has two idempotent tasks: create `./deployment` with mode 0755 (`ansible.builtin.file`) and write `deployment/README.txt`
(`ansible.builtin.copy`).

@term logs/12_ansible.txt | `ansible-playbook configure.yml` and the created `deployment/` directory

@qa What is an Ansible playbook?
A declarative YAML file made of plays, each an ordered list of idempotent tasks (modules such as `file`, `copy`, `apt`,
`service`) applied to target hosts to bring them to a desired configuration.
@end

@qa What is the purpose of hosts: localhost?
It targets the control machine itself instead of remote servers over SSH. Together with `connection: local`, Ansible runs
the modules directly on the workstation with no SSH setup.
@end

@qa What is the role of the file module?
`ansible.builtin.file` manages the state of paths: it creates or removes directories, links and files, and enforces mode,
owner and timestamps idempotently.
@end

@qa What is the difference between Terraform provisioning and Ansible configuration management?
Terraform **provisions** infrastructure (networks, machines, clusters, containers) from a declarative description and a
state file. Ansible **configures** and operates what already exists (packages, files, users, services), agentless and
without a state file.
@end

## Part 5: Introduction to Container Orchestration with Kubernetes

### Task 9: Verifying the Kubernetes environment

@term logs/13_k8s_cluster.txt | Ready node and control plane of the local cluster

### Task 10: Creating, scaling and deleting a Deployment

`nginx-deployment.yaml` defines the Deployment `tp8-nginx` running `nginx:1.27`. It was applied with `replicas: 2` and
re-applied with `replicas: 3` (the version listed in the project files). Kubernetes added one Pod and kept the two
running ones. `kubectl delete -f` removed the Deployment and terminated its Pods.

@files tp8-iac/nginx-deployment.yaml ; tp8-iac/deployment/README.txt
@term logs/14_k8s_apply.txt | Applying the Deployment with two replicas
@term logs/15_k8s_scale.txt | Scaling to three replicas: one new Pod appears
@term logs/16_k8s_delete.txt | Deleting the Deployment

@qa What is a Kubernetes cluster?
A set of machines (nodes) running containerized workloads: a control plane (API server, scheduler, controller manager,
etcd) that takes scheduling and reconciliation decisions, and worker nodes that run the kubelet and a container runtime.
@end

@qa What is a Pod?
The smallest deployable unit in Kubernetes: one container, or a few tightly coupled ones, sharing one IP address, one
port space and optional volumes.
@end

@qa What is the role of a Deployment?
It declaratively manages a set of identical stateless Pods through a ReplicaSet: scaling, rolling updates, rollbacks and
self-healing when a Pod or node fails.
@end

@qa What does replicas: 2 mean?
The Deployment controller must keep exactly two healthy Pods matching the template (`app: tp8-nginx`).
@end

@qa What happens when the desired number of replicas is changed to 3?
After `kubectl apply`, the control plane sees a difference between the desired state (3) and the observed state (2) and
creates one more Pod, without restarting the two that already run.
@end

@qa How is Kubernetes different from Docker?
Docker builds images and runs containers on one host. Kubernetes works a level higher: it schedules, load-balances,
scales and heals containers across a cluster of nodes, using a container runtime underneath.
@end

@qa Why is Kubernetes described as a container orchestration platform?
It automates the whole operational life of containers at scale: placement across nodes, service discovery, scaling, rolling
updates, configuration injection and continuous self-healing through control loops.
@end

## Part 6: Understanding the Complete DevOps Workflow

### Task 11: Role of each tool

| Tool | Main responsibility |
| --- | --- |
| GitHub Actions | Automates the CI/CD pipeline: triggers on pushes and pull requests, runs the tests, builds and publishes the Docker image and can start the deployment jobs |
| Docker | Packages the Flask application and its dependencies into a portable, reproducible image and runs isolated containers |
| Terraform | Declaratively provisions and manages the infrastructure lifecycle (networks, compute, clusters, local Docker resources) with state tracking |
| Ansible | Automates configuration and operational tasks on hosts (directories, files, packages, services) through agentless YAML playbooks |
| Kubernetes | Orchestrates containers on a cluster: schedules Pods, keeps the replica count, rolls out updates, discovers services and self-heals |
| GHCR | GitHub Container Registry: stores, versions and distributes the built images so Terraform, Ansible or Kubernetes can pull them |

### Comparison of Docker, Terraform, Ansible and Kubernetes

| | Docker | Terraform | Ansible | Kubernetes |
| --- | --- | --- | --- | --- |
| Category | Containerization and packaging | Infrastructure as Code (provisioning) | Configuration management and automation | Container orchestration |
| Main unit | Image and container | Resource and state (`*.tf`, `tfstate`) | Playbook, play, task, module (`*.yml`) | Pod, Deployment, Service (`*.yaml`) |
| State model | Runtime state of the local engine | Explicit state file | No state file: each run checks the live host | Continuous reconciliation loop (etcd) |
| Main strength | Reproducible application packaging | Creating, changing and destroying infrastructure | Configuring systems, files and applications | Scaling, rolling updates, self-healing |

### Main commands used

| Command | Purpose |
| --- | --- |
| `terraform init` | Initialises the directory, downloads the provider and writes `.terraform.lock.hcl` |
| `terraform validate` | Checks syntax and internal consistency without contacting Docker or the state |
| `terraform plan` | Refreshes the state and previews additions (`+`), changes (`~`), replacements (`-/+`) and deletions (`-`) |
| `terraform apply` | Executes the planned changes and updates `terraform.tfstate` |
| `terraform state list` / `show` | Lists the tracked resources and shows every attribute of one |
| `terraform destroy` | Removes all managed resources in reverse dependency order |
| `ansible-playbook configure.yml` | Runs the plays and idempotent tasks of the playbook against `localhost` |
| `kubectl apply -f` / `delete -f` | Creates or updates, and removes, the objects described in a YAML file |

@qa What is the difference between Infrastructure as Code and container orchestration?
IaC (Terraform) defines and provisions the underlying infrastructure (compute, network, storage, clusters) before or
around the deployment. Orchestration (Kubernetes) runs on top of it and continuously schedules, scales, routes traffic to
and heals the application containers.
@end

@qa Can Terraform replace Kubernetes?
No. Terraform acts when invoked (`terraform apply`) and exits. It does not watch running containers, reschedule crashed Pods,
perform health-checked rolling updates or autoscale. In practice Terraform can provision the cluster and Kubernetes
orchestrates the workloads inside it.
@end

@qa Can Ansible replace Terraform?
Not effectively for the whole infrastructure lifecycle. Ansible has cloud modules, but no state tracking, dependency graph or
drift-aware `plan` and `destroy`. Terraform in turn is not meant for fine-grained configuration inside servers. They
complement each other: Terraform creates, Ansible configures.
@end

@qa What is the role of Docker in this workflow?
Docker produces the standard, immutable delivery artifact, the container image, so the Flask application runs identically
on a laptop, a CI runner and a Kubernetes node.
@end

@qa At which stage does CI/CD interact with infrastructure provisioning and application deployment?
After a push and passing tests. Continuous integration runs the tests, builds the image and pushes it to GHCR. Continuous
delivery then runs `terraform plan` and `apply` to make sure the infrastructure exists, Ansible if hosts need
configuration, and `kubectl apply` (or a GitOps sync) to roll out the new image tag.
@end

@qa Explain how the tools studied in TP7 and TP8 complement one another.
TP7 covers code to artifact: GitHub stores the source, GitHub Actions tests and builds the image and GHCR publishes the
versioned image. TP8 covers artifact to running service: Terraform provisions the infrastructure, Ansible prepares the
configuration and Kubernetes pulls the image from GHCR to run, scale and heal the application.
@end

## Cleanup

- `terraform destroy` removed `tp8-flask`, `tp8-redis`, `flask-redis-iac:1.0` and `tp8-app-network`, verified with an empty
  `docker ps -a --filter name=tp8` and `docker network ls --filter name=tp8`.
- `kubectl delete -f nginx-deployment.yaml` removed the `tp8-nginx` Deployment and its Pods, and the local cluster was stopped.
- `terraform.tfstate` and its backup were deleted after the state inspection, so no state file is shipped. All source and
  configuration files of `tp8-iac/` were kept.

## Conclusion

This practical work separated three jobs that DevOps handles with specialised declarative tools.

- **Terraform** describes the infrastructure in HCL, previews every change with `terraform plan`, tracks the live resources
  in its state, handles a change (`5050` to `8081`) by replacing only what must be replaced and removes everything with
  `terraform destroy`.
- **Ansible** automates repeatable, idempotent configuration tasks (`file`, `copy`) with plain YAML playbooks, without
  agents or a state file.
- **Kubernetes** keeps the declared number of replicas (`2` to `3`), schedules Pods and heals failures.
- **Extending TP7:** TP7 automated testing, building and publishing the image to GHCR with GitHub Actions. TP8 supplies the
  target environment: Terraform provisions it, Ansible configures it and Kubernetes deploys and operates the published
  containers.
