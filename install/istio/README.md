# istio
	
	$ istioctl manifest generate > $HOME/generated-manifest.yaml
	$ cat $HOME/generated-manifest.yaml | grep -oP 'image:\s*\Kregistry\.istio\.io/.*'
    