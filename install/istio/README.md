	https://istio.io/latest/docs/ambient/overview
	https://github.com/istio/istio/releases
	$ istioctl manifest generate > $HOME/generated-manifest.yaml
	$ cat $HOME/generated-manifest.yaml | grep -oP 'image:\s*\Kregistry\.istio\.io/.*'
    