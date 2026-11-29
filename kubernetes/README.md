# Kubernetes Container Orchestration & Deployment Automation

This folder contains Kubernetes manifests and instructions for deploying the repository's Node.js demo application.

## What this project demonstrates

- Container orchestration with Kubernetes Deployments and Pods.
- Desired-state management with declarative YAML manifests.
- Service discovery and in-cluster networking with a ClusterIP Service.
- Readiness and liveness probes using the application's `/health` endpoint.
- Replica management and rolling updates through Kubernetes Deployments.
- Automated smoke testing in a temporary Kind cluster through GitHub Actions.

## Repository files

- `namespace.yaml` — creates an isolated `kubernetes-demo` namespace.
- `deployment.yaml` — runs two application replicas and configures health probes.
- `service.yaml` — exposes the application internally on port 3000.

## Run locally

Prerequisites: Docker, kubectl, and a running Kubernetes cluster (for example, Kind or Minikube).

From the repository root:

```bash
docker build -t nodejs-app:latest .
```

For a local Kind cluster, load the image:

```bash
kind load docker-image nodejs-app:latest
```

Apply the manifests:

```bash
kubectl apply -f kubernetes/namespace.yaml
kubectl apply -f kubernetes/deployment.yaml
kubectl apply -f kubernetes/service.yaml
kubectl -n kubernetes-demo rollout status deployment/nodejs-app
kubectl -n kubernetes-demo get deployments,pods,services
```

Check the application through port forwarding:

```bash
kubectl -n kubernetes-demo port-forward service/nodejs-app 8080:3000
```

Then open `http://localhost:8080/health`.

Clean up:

```bash
kubectl delete namespace kubernetes-demo
```

## Automated verification evidence

The repository also contains a GitHub Actions Kubernetes smoke test that creates a temporary Kind cluster, builds and loads the application image, deploys two replicas, and checks the Service health endpoint.

- [Kubernetes smoke test workflow](../.github/workflows/kubernetes-smoke-test.yml)
- [Successful Kubernetes Kind smoke test run](https://github.com/swarajsalve042/devops-cicd-aws-infrastructure/actions/runs/45363355524)

The CI test uses a temporary cluster that is removed after the workflow. This project does **not** claim that a persistent Kubernetes or AWS EKS production cluster is running.

## Cost and security

The local/Kind workflow does not require AWS resources. Do not add credentials, kubeconfig files, tokens, or secrets to this repository. Review manifests and image sources before applying them to any shared or production cluster.
