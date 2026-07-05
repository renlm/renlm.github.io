# REGISTRY

## 一键安装
	$ curl -sfL https://renlm.github.io/sh/docker-registry.sh | DOCKER_ROOT=/data DOCKER_IPTABLES=true sh
	
## 离线安装
	生成离线安装包
	$ curl -sfL https://renlm.github.io/sh/docker-registry.sh | MODE=PKG ARCH=x86_64 sh
	$ curl -sfL https://renlm.github.io/sh/docker-registry.sh | MODE=PKG ARCH=aarch64 sh
	
	上传离线安装包
	解压离线安装包
	$ tar -zxvf docker-registry.x86_64.tar.gz
	$ tar -zxvf docker-registry.aarch64.tar.gz
	
	离线安装
	$ cat docker-registry/install.sh | DOWNLOAD_SKIP=true DOCKER_ROOT=/data DOCKER_IPTABLES=true sh
	