# DOCKER

## 一键安装
	$ curl -sfL https://renlm.github.io/sh/docker-install.sh | DOCKER_ROOT=/data DOCKER_IPTABLES=true sh
	
## 离线安装
	
	生成离线安装包
	$ curl -sfL https://renlm.github.io/sh/docker-install.sh | MODE=PKG ARCH=x86_64 sh
	$ curl -sfL https://renlm.github.io/sh/docker-install.sh | MODE=PKG ARCH=aarch64 sh
	
	上传离线安装包
	解压离线安装包
	$ tar -zxvf docker-install.x86_64.tar.gz
	$ tar -zxvf docker-install.aarch64.tar.gz
	
	离线安装
	$ cat docker-install/install.sh | DOWNLOAD_SKIP=true DOCKER_ROOT=/data DOCKER_IPTABLES=true sh
	
## 清理缓存
	$ docker system df
	$ docker container prune
	$ docker image prune -a
	$ docker volume prune -a
	$ docker builder prune -a
	