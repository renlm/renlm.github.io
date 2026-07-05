# REGISTRY

## 一键安装
	$ curl -sfL https://renlm.github.io/sh/docker-registry.sh | DOCKER_ROOT=/data DOCKER_IPTABLES=true sh
	
## 离线模式
	生成离线安装包
	$ curl -sfL https://renlm.github.io/sh/docker-registry.sh | MODE=PKG ARCH=x86_64 sh
	$ curl -sfL https://renlm.github.io/sh/docker-registry.sh | MODE=PKG ARCH=aarch64 sh
	
	上传离线安装包
	解压离线安装包
	$ tar -zxvf docker-registry.x86_64.tar.gz
	$ tar -zxvf docker-registry.aarch64.tar.gz
	
	离线安装
	$ cat docker-registry/install.sh | DOWNLOAD_SKIP=true DOCKER_ROOT=/data DOCKER_IPTABLES=true sh
	$ cat /data/deploy/registry/.auth_htpasswd
	$ docker login --username=registry@local http://registry.local:5000

## 导入离线镜像包
	$ wget https://renlm-github-io.oss-cn-beijing.aliyuncs.com/docker/images/rancher-images-v2.14.2.tar.gz
	$ tar -zxvf rancher-images-v2.14.2.tar.gz
	$ sh rancher-images-v2.14.2/docker-load-images.sh
	
## 生成离线镜像包
	$ curl -sfL https://renlm.github.io/sh/docker-save-images.sh | \
        PLATFORM=linux/amd64 sh -s - \
        -i registry:3.1.1 \
        -i httpd:2 \
        -o registry-3.1.1
	$ curl -sfL https://renlm.github.io/sh/docker-save-images.sh | \
        PLATFORM=linux/arm64 sh -s - \
        -i registry:3.1.1 \
        -i httpd:2 \
        -o registry-3.1.1
	
	$ curl -sfL https://renlm.github.io/sh/docker-save-images.sh | \
        PLATFORM=linux/amd64 sh -s - \
        -i moby/buildkit:buildx-stable-1 \
        -i nginx:1.31.2-alpine \
        -o tools
	$ curl -sfL https://renlm.github.io/sh/docker-save-images.sh | \
        PLATFORM=linux/arm64 sh -s - \
        -i moby/buildkit:buildx-stable-1 \
        -i nginx:1.31.2-alpine \
        -o tools
	
	https://renlm.github.io/install/rancher/2.14.2/install.ini
	$ curl -sfL https://renlm.github.io/sh/docker-save-images.sh | \
        sh -s - \
        --txt https://renlm.github.io/install/cert-manager/v1.20.2/cert-manager-images.txt \
        --txt https://renlm.github.io/install/rancher/2.14.2/rancher-images.txt \
        --txt https://renlm.github.io/install/istio/1.30.2/istio-images.txt \
        --output rancher-images-v2.14.2
        