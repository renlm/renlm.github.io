# REGISTRY

## 一键安装
	$ curl -sfL https://renlm.github.io/sh/docker-registry.sh | DOCKER_ROOT=/data DOCKER_IPTABLES=true sh
	$ curl -sfL https://renlm.github.io/sh/docker-registry.sh | DOCKER_ROOT=/data DOCKER_IPTABLES=true REGISTRY_STORAGE=s3 sh
	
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
        --acme rancher.renlm.cn=http://{{LOCAL_IP}}:30080
        
    手动触发配置变更
	默认配置目录: /data/deploy/nginx/conf.d
	$ docker exec nginx /docker-entrypoint.d/init.sh
	$ docker exec nginx nginx -s reload
	
## 导入离线镜像包
	锚定 Rancher 版本
	https://renlm.github.io/install/rancher/2.14.2/install.ini
	$ wget https://oss.renlm.cn/docker/images/cert-manager-v1.20.2.tar.gz
	$ wget https://oss.renlm.cn/docker/images/istio-1.30.2.tar.gz
	$ wget https://oss.renlm.cn/docker/images/rancher-2.14.2.tar.gz
	$ tar -zxvf cert-manager-v1.20.2.tar.gz
	$ tar -zxvf istio-1.30.2.tar.gz
	$ tar -zxvf rancher-2.14.2.tar.gz
	$ TAG_ENABLE=true INSECURE_REGISTRY=true TAG_REGISTRY=registry.local:5000 sh cert-manager-v1.20.2/docker-load-images.sh
	$ TAG_ENABLE=true INSECURE_REGISTRY=true TAG_REGISTRY=registry.local:5000 sh istio-1.30.2/docker-load-images.sh
	$ TAG_ENABLE=true INSECURE_REGISTRY=true TAG_REGISTRY=registry.local:5000 sh rancher-2.14.2/docker-load-images.sh
	
## 生成离线镜像包

```
$ ossutil cp cert-manager-v1.20.2.tar.gz oss://renlm-github-io/docker/images/
$ curl -sfL https://renlm.github.io/sh/docker-save-images.sh | \
    sh -s - \
    --txt https://renlm.github.io/install/cert-manager/v1.20.2/cert-manager-images.txt \
    --output cert-manager-v1.20.2
```

```
$ ossutil cp istio-1.30.2.tar.gz oss://renlm-github-io/docker/images/
$ curl -sfL https://renlm.github.io/sh/docker-save-images.sh | \
    sh -s - \
    --txt https://renlm.github.io/install/istio/1.30.2/istio-images.txt \
    --output istio-1.30.2
```

```
$ ossutil cp rancher-2.14.2.tar.gz oss://renlm-github-io/docker/images/
$ curl -sfL https://renlm.github.io/sh/docker-save-images.sh | \
    sh -s - \
    --txt https://renlm.github.io/install/rancher/2.14.2/rancher-images.txt \
    --output rancher-2.14.2
```
