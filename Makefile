kube-bench: dhall-variables
	KUBERNETES_VERSION=$$(jq -r '.kubernetes_config_version' variables.json); \
	ssh core@192.168.100.2 \
	  'docker run \
		--pid=host \
		--rm \
		-e KUBECONFIG=/.kube/config \
		-v $$(which kubectl):/usr/local/mount-from-host/bin/kubectl \
		-v /etc:/etc:ro \
		-v /usr/share/baselayout/passwd:/etc/passwd:ro \
		-v /usr/share/baselayout/group:/etc/group:ro \
		-v /var:/var:ro \
		-v ~/.kube:/.kube \
		-t docker.io/aquasec/kube-bench:latest run --version' "$${KUBERNETES_VERSION}"
.PHONY: kube-bench
