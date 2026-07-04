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
        