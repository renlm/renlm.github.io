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
	
## Nginx代理访问
	[ {{LOCAL_IP}} ] 内置变量: 宿主机Ip
	$ curl -sfL https://renlm.github.io/sh/nginx-install.sh | \
        sh -s - \
        --acme registry.renlm.cn=http://{{LOCAL_IP}}:5000 \
        --acme istio.renlm.cn=http://{{LOCAL_IP}}:5000 \
        --acme rancher.renlm.cn=http://{{LOCAL_IP}}:30080

## 导入离线镜像包
	$ wget https://oss.renlm.cn/docker/images/rancher-images-all-v2.14.2.tar.gz
	$ tar -zxvf rancher-images-all-v2.14.2.tar.gz
	$ TAG_ENABLE=true INSECURE_REGISTRY=true TAG_REGISTRY=registry.local:5000 sh rancher-images-all-v2.14.2/docker-load-images.sh
	
## 生成离线镜像包

```
$ curl -sfL https://renlm.github.io/sh/docker-save-images.sh | PLATFORM=linux/amd64 sh -s - -i registry:3.1.1 -i httpd:2 -o registry-3.1.1
$ ossutil cp registry-3.1.1-amd64.tar.gz oss://renlm-github-io/docker/images/
$ wget https://oss.renlm.cn/docker/images/registry-3.1.1-amd64.tar.gz
$ tar -zxvf registry-3.1.1-amd64.tar.gz
$ sh registry-3.1.1-amd64/docker-load-images.sh

$ curl -sfL https://renlm.github.io/sh/docker-save-images.sh | PLATFORM=linux/arm64 sh -s - -i registry:3.1.1 -i httpd:2 -o registry-3.1.1
$ ossutil cp registry-3.1.1-arm64.tar.gz oss://renlm-github-io/docker/images/
$ wget https://oss.renlm.cn/docker/images/registry-3.1.1-arm64.tar.gz
$ tar -zxvf registry-3.1.1-arm64.tar.gz
$ sh registry-3.1.1-arm64/docker-load-images.sh
```

```
$ curl -sfL https://renlm.github.io/sh/docker-save-images.sh | PLATFORM=linux/amd64 sh -s - -i moby/buildkit:buildx-stable-1 -i nginx:1.31.2-alpine -o tools
$ ossutil cp tools-amd64.tar.gz oss://renlm-github-io/docker/images/
$ wget https://oss.renlm.cn/docker/images/tools-amd64.tar.gz
$ tar -zxvf tools-amd64.tar.gz
$ sh tools-amd64/docker-load-images.sh

$ curl -sfL https://renlm.github.io/sh/docker-save-images.sh | PLATFORM=linux/arm64 sh -s - -i moby/buildkit:buildx-stable-1 -i nginx:1.31.2-alpine -o tools
$ ossutil cp tools-arm64.tar.gz oss://renlm-github-io/docker/images/
$ wget https://oss.renlm.cn/docker/images/tools-arm64.tar.gz
$ tar -zxvf tools-arm64.tar.gz
$ sh tools-arm64/docker-load-images.sh
```

```
https://renlm.github.io/install/rancher/2.14.2/install.ini
https://oss.renlm.cn/docker/images/cert-manager-v1.20.2.tar.gz
$ curl -sfL https://renlm.github.io/sh/docker-save-images.sh | \
    sh -s - \
    --txt https://renlm.github.io/install/cert-manager/v1.20.2/cert-manager-images.txt \
    --output cert-manager-v1.20.2
```

```
https://renlm.github.io/install/rancher/2.14.2/install.ini
https://oss.renlm.cn/docker/images/istio-1.30.2.tar.gz
$ curl -sfL https://renlm.github.io/sh/docker-save-images.sh | \
    sh -s - \
    --txt https://renlm.github.io/install/istio/1.30.2/istio-images.txt \
    --output istio-1.30.2
```

```
https://renlm.github.io/install/rancher/2.14.2/install.ini
https://oss.renlm.cn/docker/images/rancher-images-v2.14.2.tar.gz
$ curl -sfL https://renlm.github.io/sh/docker-save-images.sh | \
    sh -s - \
    --txt https://renlm.github.io/install/rancher/2.14.2/rancher-images.txt \
    --output rancher-images-v2.14.2
```
