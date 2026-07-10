```
https://istio.io/latest/docs/ambient/overview
https://github.com/istio/istio/releases
$ istioctl manifest generate > $HOME/generated-manifest.yaml \
    && cat $HOME/generated-manifest.yaml | grep -oP 'image:\s*"*\K[^"]*' | grep -v "{" > .istio-images.txt \
    && cat $ISTIO_PATH/samples/addons/grafana.yaml | grep -oP 'image:\s*"*\K[^"]*' >> .istio-images.txt \
    && cat $ISTIO_PATH/samples/addons/jaeger.yaml | grep -oP 'image:\s*"*\K[^"]*' >> .istio-images.txt \
    && cat $ISTIO_PATH/samples/addons/kiali.yaml | grep -oP 'image:\s*"*\K[^"]*' >> .istio-images.txt \
    && cat $ISTIO_PATH/samples/addons/loki.yaml | grep -oP 'image:\s*"*\K[^"]*' >> .istio-images.txt \
    && cat $ISTIO_PATH/samples/addons/prometheus.yaml | grep -oP 'image:\s*"*\K[^"]*' >> .istio-images.txt \
    && cat $ISTIO_PATH/samples/addons/prometheus.yaml | grep -oP 'image:\s*"*\K[^"]*' >> .istio-images.txt \
    && cat $ISTIO_PATH/samples/addons/extras/skywalking.yaml | grep -oP 'image:\s*"*\K[^"]*' >> .istio-images.txt \
    && cat $ISTIO_PATH/samples/addons/extras/zipkin.yaml | grep -oP 'image:\s*"*\K[^"]*' >> .istio-images.txt \
    && cat $ISTIO_PATH/samples/bookinfo/platform/kube/bookinfo.yaml | grep -oP 'image:\s*"*\K[^"]*' >> .istio-images.txt \
    && cat $ISTIO_PATH/samples/open-telemetry/otel.yaml | grep -oP 'image:\s*"*\K[^"]*' >> .istio-images.txt \
    && cat $ISTIO_PATH/samples/open-telemetry/loki/otel.yaml | grep -oP 'image:\s*"*\K[^"]*' >> .istio-images.txt \
    && echo "registry.istio.io/release/ztunnel:${ISTIO_VERSION}" >> .istio-images.txt \
    && echo "registry.istio.io/release/ztunnel:${ISTIO_VERSION}-distroless" >> .istio-images.txt \
    && echo "registry.istio.io/release/install-cni:${ISTIO_VERSION}" >> .istio-images.txt \
    && echo "registry.istio.io/release/install-cni:${ISTIO_VERSION}-distroless" >> .istio-images.txt \
    && echo "registry.istio.io/release/pilot:${ISTIO_VERSION}" >> .istio-images.txt \
    && echo "registry.istio.io/release/pilot:${ISTIO_VERSION}-distroless" >> .istio-images.txt \
    && echo "registry.istio.io/release/proxyv2:${ISTIO_VERSION}" >> .istio-images.txt \
    && echo "registry.istio.io/release/proxyv2:${ISTIO_VERSION}-distroless" >> .istio-images.txt \
    && sort .istio-images.txt | uniq > istio-images.txt
```
