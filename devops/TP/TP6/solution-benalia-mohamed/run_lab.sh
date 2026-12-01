#!/usr/bin/env bash
# Runs every TP6 step on this machine and saves the real outputs in logs/ (no screenshots, the logs are the captures).
cd "$(dirname "$0")"
ID=mohamed-benalia
NAME="Mohamed Benalia"
L=logs
mkdir -p $L
export TMP='H:\tmp-build' TEMP='H:\tmp-build'

run() { echo "\$ $*"; "$@" 2>&1; echo; }          # print the command like a prompt, then its output

# fresh start: remove what earlier attempts left behind
docker rm -f $ID-hello $ID-ubuntu $ID-flask-web $ID-flask-env $ID-volume-test $ID-volume-test2 $ID-web-nginx >/dev/null 2>&1
docker rmi -f $ID-flask-demo:1.0 $ID-web >/dev/null 2>&1
docker volume rm $ID-lab-data >/dev/null 2>&1
docker network rm $ID-app-net >/dev/null 2>&1

# ---- Part 1
run docker --version | tee $L/01_version.txt
run docker info | tee $L/02_info.txt
head -30 $L/02_info.txt | tee $L/x_info.txt
run docker run --name $ID-hello hello-world | tee $L/03_hello.txt
run docker images | tee $L/04_images.txt
run docker ps --filter name=$ID | tee $L/05_ps.txt
run docker ps -a --filter name=$ID | tee $L/06_ps_a.txt
{ echo "\$ docker run -i --name $ID-ubuntu ubuntu bash"
  echo "root@container:/# cat /etc/os-release"
  printf 'cat /etc/os-release\necho "root@container:/# exit"\nexit\n' | docker run -i --name $ID-ubuntu ubuntu bash 2>&1
  echo; run docker ps -a --filter name=$ID-ubuntu; } | tee $L/07_ubuntu.txt

# ---- Part 2
cd $ID-docker-flask-lab
run docker build --progress=plain -t $ID-flask-demo:1.0 . | tee ../$L/08_build.txt
cd ..
grep -E '^\$|^#[0-9]+ \[|naming to|DONE|Successfully installed' $L/08_build.txt | grep -v 'CACHED' | tee $L/x_build.txt
run docker images $ID-flask-demo | tee $L/09_images_flask.txt
run docker image inspect $ID-flask-demo:1.0 | tee $L/10_inspect_image.txt
{ echo "\$ docker image inspect $ID-flask-demo:1.0   (excerpt)"
  docker image inspect $ID-flask-demo:1.0 --format '{"Id": "{{.Id}}",
"RepoTags": {{json .RepoTags}},
"Created": "{{.Created}}",
"Os/Architecture": "{{.Os}}/{{.Architecture}}",
"Size": {{.Size}},
"Config.ExposedPorts": {{json .Config.ExposedPorts}},
"Config.WorkingDir": "{{.Config.WorkingDir}}",
"Config.Cmd": {{json .Config.Cmd}},
"RootFS.Layers": {{len .RootFS.Layers}} layers}'; } | tee $L/x_inspect_image.txt

{ run docker run -d --name $ID-flask-web -p 5000:5000 -e STUDENT_NAME="$NAME" $ID-flask-demo:1.0
  sleep 3
  run curl -s http://localhost:5000/; echo
  run curl -s http://localhost:5000/info; echo; } | tee $L/11_run.txt
run docker ps --filter name=$ID-flask-web | tee $L/12_ps.txt
run docker logs $ID-flask-web | tee $L/13_logs.txt
run docker inspect $ID-flask-web | tee $L/14_inspect.txt
{ echo "\$ docker inspect $ID-flask-web   (excerpt)"
  docker inspect $ID-flask-web --format '{"Name": "{{.Name}}",
"Image": "{{.Config.Image}}",
"State": {"Status": "{{.State.Status}}", "StartedAt": "{{.State.StartedAt}}"},
"Env": {{json .Config.Env}},
"IPAddress": "{{.NetworkSettings.IPAddress}}",
"Ports": {{json .NetworkSettings.Ports}}}'; } | tee $L/x_inspect_cont.txt
{ run docker stop $ID-flask-web
  run docker ps -a --filter name=$ID
  run docker start $ID-flask-web
  run docker ps --filter name=$ID-flask-web
  run docker rm -f $ID-flask-web; } | tee $L/15_lifecycle.txt

{ run docker run -d --name $ID-flask-env -p 5001:5000 -e STUDENT_NAME="$NAME" -e APP_ENV=development $ID-flask-demo:1.0
  sleep 3
  run curl -s http://localhost:5001/info; echo; } | tee $L/20_env.txt
run docker rm -f $ID-flask-env | tee $L/21_env_rm.txt

# ---- Part 3
{ run docker volume create $ID-lab-data
  run docker volume ls --filter name=$ID
  run docker volume inspect $ID-lab-data
  echo "\$ docker run -i --name $ID-volume-test -v $ID-lab-data:/data ubuntu bash"
  printf 'echo "root@container:/# echo \\"Docker volume test\\" > /data/message.txt"\necho "Docker volume test" > /data/message.txt\necho "root@container:/# cat /data/message.txt"\ncat /data/message.txt\necho "root@container:/# exit"\nexit\n' \
    | docker run -i --name $ID-volume-test -v $ID-lab-data:/data ubuntu bash 2>&1
  echo; run docker rm $ID-volume-test
  echo "\$ docker run -i --name $ID-volume-test2 -v $ID-lab-data:/data ubuntu bash"
  printf 'echo "root@container:/# cat /data/message.txt"\ncat /data/message.txt\necho "root@container:/# exit"\nexit\n' \
    | docker run -i --name $ID-volume-test2 -v $ID-lab-data:/data ubuntu bash 2>&1; } | tee $L/30_volume.txt

{ run docker network create $ID-app-net
  run docker run -d --name $ID-web-nginx --network $ID-app-net nginx:alpine
  run docker run --rm --network $ID-app-net busybox ping -c 4 $ID-web-nginx
  run docker network ls
  run docker network inspect $ID-app-net; } | tee $L/40_network.txt
{ sed -n '1,/^\$ docker network ls/p' $L/40_network.txt | sed '$d'
  run docker network ls --filter name=$ID
  echo "\$ docker network inspect $ID-app-net   (excerpt)"
  docker network inspect $ID-app-net --format '{"Name": "{{.Name}}", "Driver": "{{.Driver}}",
"Subnet": "{{(index .IPAM.Config 0).Subnet}}", "Gateway": "{{(index .IPAM.Config 0).Gateway}}",
"Containers": {{range .Containers}}{"{{.Name}}": "{{.IPv4Address}}"}{{end}}}'; } | tee $L/x_network.txt
{ run docker rm -f $ID-web-nginx
  run docker network rm $ID-app-net; } | tee $L/41_network_cleanup.txt

# ---- Part 4
cd $ID-compose-demo
run docker compose -p $ID up --build -d | tee ../$L/50_compose_up.txt
cd ..
grep -v -E '^#[0-9]+ (sha256|extracting|resolve|transferring|\[internal\])|^ *[0-9a-f]{12} (Pull|Download|Extract|Verif|Waiting)' $L/50_compose_up.txt | grep -E '^\$|Container|Network|Built|Pulled|naming to' | tee $L/x_compose_up.txt
sleep 3
cd $ID-compose-demo
run docker compose -p $ID ps | tee ../$L/51_compose_ps.txt
{ echo "\$ for i in 1 2 3 4 5; do curl -s http://localhost:5000/; echo; done"
  for i in 1 2 3 4 5; do curl -s http://localhost:5000/; echo; done; } | tee ../$L/53_compose_curl.txt
cd ..
cd $ID-compose-demo
run docker compose -p $ID logs | tee ../$L/52_compose_logs.txt
run docker compose -p $ID down | tee ../$L/54_compose_down.txt
cd ..

# ---- Cleanup
{ run docker compose -p $ID down
  run docker rm -f $ID-volume-test2
  run docker volume rm $ID-lab-data
  run docker rm -f $ID-hello $ID-ubuntu
  run docker ps -a --filter name=$ID
  run docker volume ls --filter name=$ID; } | tee $L/60_cleanup.txt
echo done
