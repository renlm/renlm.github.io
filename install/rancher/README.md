# RANCHER
	$ export RANCHER_VERSION=2.14.2
	$ helm repo add rancher-stable https://releases.rancher.com/server-charts/stable
	$ helm fetch rancher-stable/rancher --version=${RANCHER_VERSION}
	
## <a href="/install/registry" target="_blank">部署registry</a> 
	私有镜像仓库
	解决镜像下载问题
	
## 镜像清单
	$ export RANCHER_VERSION=2.14.2
	$ wget -O rancher-images.txt \
        https://github.com/rancher/rancher/releases/download/v${RANCHER_VERSION}/rancher-images.txt \
        && sed -i \
             -e '/hardened/d' \
             -e '/harvester/d' \
             -e '/neuvector/d' \
             -e '/rke2/d' \
             -e '/cilium/d' \
             -e '/longhornio/d' \
             -e '/mirrored-sig-storage/d' \
             -e '/mirrored-cloud-provider-vsphere/d' \
             -e '/rancher\/aks/d' \
             -e '/rancher\/eks/d' \
             -e '/rancher\/gke/d' \
             -e '/rancher\/scc/d' \
             -e '/rancher\/appco/d' \
             -e '/rancher\/pushprox/d' \
             -e '/rancher\/mirrored-bci/d' \
             -e '/rancher\/mirrored-messagebird-sachet/d' \
             -e '/rancher\/compliance-operator/d' \
             -e '/rancher\/mirrored-sonobuoy-sonobuoy/d' \
             -e '/rancher\/mirrored-idealista-prom2teams/d' \
             -e '/rancher\/mirrored-jimmidyson-configmap-reload/d' \
             -e '/rancher\/mirrored-jkroepke-kube-webhook-certgen/d' \
             -e '/rancher\/supportability-review/d' \
             -e '/rancher\/mirrored-calico/d' \
             -e '/rancher\/rancher-csp-adapter/d' \
             -e '/rancher\/ui-plugin-catalog/d' \
             -e '/prometheus/d' \
             -e '/grafana/d' \
             -e '/elemental/d' \
             -e '/nginx/d' \
             -e '/-k3s/d' \
             rancher-images.txt
    
	https://renlm.github.io/install/rancher/2.14.2/install.ini
	$ curl -sfL https://renlm.github.io/sh/docker-save-images.sh | \
        sh -s - \
        --txt https://renlm.github.io/install/cert-manager/v1.20.2/cert-manager-images.txt \
        --txt https://renlm.github.io/install/rancher/2.14.2/rancher-images.txt \
        --txt https://renlm.github.io/install/istio/1.30.2/istio-images.txt \
        --output rancher-images-v2.14.2
		
## 在线安装
	锚定 rancher 版本
	$ export RANCHER_VERSION=2.14.2

### 在线 - k3s
	master 主节点
	$ curl -sfL https://renlm.github.io/sh/k3s-install.sh | sh -s - server --tls-san k3s-master.local --cluster-init
	
	master 从节点
	$ curl -sfL https://renlm.github.io/sh/k3s-install.sh | sh -s - server --server https://k3s-master.local:6443
	
	agent 节点
	$ curl -sfL https://renlm.github.io/sh/k3s-install.sh | sh -s - agent --server https://k3s-master.local:6443

```
重载命令行别名
$ source ~/.bashrc
$ helm version
$ kubectl get nodes
$ kubectl version --output=json
$ ctr -n k8s.io c ls
$ istioctl version
```

### 在线 - cert-manager
	$ kubectl -n cert-manager get deploy cert-manager
	$ helm install cert-manager /opt/k3s-install/cert-manager-${CERT_MANAGER_VERSION}.tgz \
        --namespace cert-manager --create-namespace \
        --set crds.enabled=true
        
### 在线 - rancher
	域名证书自动化
	$ kubectl -n cattle-system rollout status deploy/rancher
	$ helm install rancher /opt/k3s-install/rancher-${RANCHER_VERSION}.tgz \
        --namespace cattle-system --create-namespace \
        --set hostname=rancher.renlm.cn \
        --set ingress.tls.source=letsEncrypt \
        --set letsEncrypt.email=renlm@21cn.com \
        --set letsEncrypt.ingress.class=traefik \
        --set replicas=3
        
## 离线安装
	禁用 traefik
	锚定 rancher 版本
	$ export RANCHER_VERSION=2.14.2
	
### 离线 - k3s
	生成离线安装包
	$ curl -sfL https://renlm.github.io/sh/k3s-install.sh | MODE=PKG ARCH=x86_64 sh
	$ curl -sfL https://renlm.github.io/sh/k3s-install.sh | MODE=PKG ARCH=aarch64 sh
	
	上传离线安装包
	解压离线安装包
	$ tar -zxvf k3s-install.x86_64.tar.gz
	$ tar -zxvf k3s-install.aarch64.tar.gz
	
	master 主节点
	$ cat k3s-install/install.sh | DOWNLOAD_SKIP=true sh -s - server --disable=traefik --tls-san k3s-master.local --cluster-init
	
	master 从节点
	$ cat k3s-install/install.sh | DOWNLOAD_SKIP=true sh -s - server --disable=traefik --server https://k3s-master.local:6443
	
	agent 节点
	$ cat k3s-install/install.sh | DOWNLOAD_SKIP=true sh -s - agent --disable=traefik --server https://k3s-master.local:6443

```
重载命令行别名
$ source ~/.bashrc
$ helm version
$ kubectl get nodes
$ kubectl version --output=json
$ ctr -n k8s.io c ls
$ istioctl version
```

### 离线 - cert-manager
	$ kubectl -n cert-manager get deploy cert-manager
	$ helm install cert-manager k3s-install/cert-manager-${CERT_MANAGER_VERSION}.tgz \
        --namespace cert-manager --create-namespace \
        --set crds.enabled=true
        
### 离线 - rancher
	$ kubectl -n cattle-system rollout status deploy/rancher
	$ helm install rancher k3s-install/rancher-${RANCHER_VERSION}.tgz \
        --namespace cattle-system --create-namespace \
        --set hostname=rancher.renlm.cn \
        --set ingress.enabled=false \
        --set replicas=1
        
	外部 Nginx 代理 Rancher
	以 NodePort 映射 Rancher 服务到 30080 端口
	Rancher 服务的 80 端口默认会进行 302 重定向，当 X-Forwarded-Proto 为 https 时停止
	$ kubectl apply -f k3s-install/rancher.yaml
	$ curl -i -HX-Forwarded-Proto:https http://localhost:30080/dashboard/
	
	卸载 Rancher
	$ helm uninstall rancher -n cattle-system
	
### 离线 - istio
	https://istio.io/latest/docs/ambient/install/istioctl
	$ kubectl apply --server-side -f k3s-install/istio/gateway-api/${KUBERNETES_SIGS_GATEWAY_API_VERSION}/experimental-install.yaml
	$ istioctl install -y --set profile=ambient --set values.global.platform=k3s
	
	【可选】代理访问 Rancher, 并自动申请域名证书
	$ kubectl create namespace istio-ingress
	$ istioctl install -y -f k3s-install/istio.yaml
	【备注】注意替换域名为自己的
	$ sed -i "s|rancher.renlm.cn|xxx.com|g" k3s-install/istio/rancher.yaml
	$ kubectl apply -f k3s-install/istio/rancher.yaml
	【参考】证书申请失败，删除certificate手动重试
	$ kubectl describe certificate -n istio-ingress
	$ kubectl describe challenges --all-namespaces
	$ kubectl delete certificate istio-gateway -n istio-ingress
	$ kubectl apply -f k3s-install/istio/rancher.yaml
	
	【参考】修改 IstioOperator 配置后重启
	$ kubectl get deploy -A
	$ kubectl rollout restart deploy/istio-ingressgateway -n istio-system
	