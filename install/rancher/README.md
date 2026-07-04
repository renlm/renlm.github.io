# rancher

## 离线资源
	$ export RANCHER_VERSION=2.14.2
	$ helm repo add rancher-stable https://releases.rancher.com/server-charts/stable
	$ helm fetch rancher-stable/rancher --version=${RANCHER_VERSION}
	
	轻量化镜像清单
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
			 
## 一键安装
	锚定 rancher 版本
	$ export RANCHER_VERSION=2.14.2

### k3s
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

### cert-manager
	$ kubectl -n cert-manager get deploy cert-manager
	$ helm install cert-manager /opt/k3s-install/cert-manager-${CERT_MANAGER_VERSION}.tgz \
        --namespace cert-manager --create-namespace \
        --set crds.enabled=true
        
### rancher
	域名证书自动化
	$ kubectl -n cattle-system rollout status deploy/rancher
	$ helm install rancher /opt/k3s-install/rancher-${RANCHER_VERSION}.tgz \
        --namespace cattle-system --create-namespace \
        --set hostname=rancher.renlm.cn \
        --set ingress.tls.source=letsEncrypt \
        --set letsEncrypt.email=renlm@21cn.com \
        --set letsEncrypt.ingress.class=traefik \
        --set replicas=3
        