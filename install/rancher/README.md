# rancher

## 离线资源
	$ export RANCHER_VERSION=2.14.2
	$ helm repo add rancher-stable https://releases.rancher.com/server-charts/stable
	$ helm fetch rancher-stable/rancher --version=${RANCHER_VERSION}
	
	轻量化镜像清单
	$ rm -f rancher-images.txt \
        && wget https://github.com/rancher/rancher/releases/download/v${RANCHER_VERSION}/rancher-images.txt \
        && sed -i '/hardened/d' rancher-images.txt \
        && sed -i '/harvester/d' rancher-images.txt \
        && sed -i '/neuvector/d' rancher-images.txt \
        && sed -i '/rke2/d' rancher-images.txt \
        && sed -i '/cilium/d' rancher-images.txt \
        && sed -i '/longhornio/d' rancher-images.txt \
        && sed -i '/mirrored-sig-storage/d' rancher-images.txt \
        && sed -i '/mirrored-cloud-provider-vsphere/d' rancher-images.txt \
        && sed -i '/rancher\/aks/d' rancher-images.txt \
        && sed -i '/rancher\/eks/d' rancher-images.txt \
        && sed -i '/rancher\/gke/d' rancher-images.txt \
        && sed -i '/rancher\/scc/d' rancher-images.txt \
        && sed -i '/rancher\/appco/d' rancher-images.txt \
        && sed -i '/rancher\/pushprox/d' rancher-images.txt \
        && sed -i '/rancher\/mirrored-bci/d' rancher-images.txt \
        && sed -i '/rancher\/mirrored-messagebird-sachet/d' rancher-images.txt \
        && sed -i '/rancher\/compliance-operator/d' rancher-images.txt \
        && sed -i '/rancher\/mirrored-sonobuoy-sonobuoy/d' rancher-images.txt \
        && sed -i '/rancher\/mirrored-idealista-prom2teams/d' rancher-images.txt \
        && sed -i '/rancher\/mirrored-jimmidyson-configmap-reload/d' rancher-images.txt \
        && sed -i '/rancher\/mirrored-jkroepke-kube-webhook-certgen/d' rancher-images.txt \
        && sed -i '/rancher\/supportability-review/d' rancher-images.txt \
        && sed -i '/rancher\/mirrored-calico/d' rancher-images.txt \
        && sed -i '/rancher\/rancher-csp-adapter/d' rancher-images.txt \
        && sed -i '/rancher\/ui-plugin-catalog/d' rancher-images.txt \
        && sed -i '/prometheus/d' rancher-images.txt \
        && sed -i '/grafana/d' rancher-images.txt \
        && sed -i '/elemental/d' rancher-images.txt \
        && sed -i '/nginx/d' rancher-images.txt \
        && sed -i '/-k3s/d' rancher-images.txt
        
## 一键安装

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
	$ kubectl -n cattle-system rollout status deploy/rancher
	$ helm install rancher /opt/k3s-install/rancher-${RANCHER_VERSION}.tgz \
        --namespace cattle-system --create-namespace \
        --set hostname=rancher.renlm.cn \
        --set ingress.tls.source=letsEncrypt \
        --set letsEncrypt.email=renlm@21cn.com \
        --set letsEncrypt.ingress.class=traefik \
        --set replicas=3
        