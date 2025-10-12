# Python Hello World on Docker + Minikube Kubernetes

This guide demonstrates building a Docker image for a Python app, resolving IPv4 issues in WSL2, running Kubernetes locally with Minikube, deploying pods and services, and performing deployment rollouts.

---

## Table of Contents

1. [Fixing Docker IPv4 Issue in WSL2](#fixing-docker-ipv4-issue-in-wsl2)  
2. [Installing Minikube](#installing-minikube)  
3. [Creating a Pod](#creating-a-pod)  
4. [Deployments & Scaling](#deployments--scaling)  
5. [Services](#services)  
6. [Rolling Out New Versions](#rolling-out-new-versions)  
7. [Summary of Commands](#summary-of-commands)  

---

## Fixing Docker IPv4 Issue in WSL2

Docker on WSL2 may prefer IPv6, causing image pull errors. The following steps force Docker to use IPv4.

### 1. JSON Changes in Docker Desktop
Configure the Docker daemon to disable IPv6 and use IPv4 DNS:

```json
{
  "builder": {
    "gc": {
      "defaultKeepStorage": "20GB",
      "enabled": true
    }
  },
  "dns": ["8.8.8.8"],
  "ipv6": false,
  "experimental": false
}
```

Click **Apply & Restart**.  
*Purpose:* Ensures Docker daemon uses IPv4.

---

### 2. Verify WSL2 IPv6 Addresses

```bash
ip addr | grep inet6
```

*Purpose:* Confirms WSL2 only has local/link-local IPv6 addresses.

---

### 3. Disable Auto DNS Generation in WSL2

```bash
sudo nano /etc/wsl.conf
```

Add:

```ini
[network]
generateResolvConf = false
```

*Purpose:* Prevent WSL2 from overwriting `/etc/resolv.conf`.

---

### 4. Configure IPv4 DNS in WSL2

Backup old resolv.conf:

```bash
sudo mv /etc/resolv.conf /etc/resolv.conf.backup
```

Create new file:

```bash
sudo nano /etc/resolv.conf
```

Add:

```
nameserver 8.8.8.8
nameserver 1.1.1.1
```

*Purpose:* Forces IPv4 DNS resolution.

---

### 5. Restart WSL2

```bash
wsl --shutdown
```

Reopen your WSL2 shell.

---

### 6. Verify Connectivity

```bash
curl -4 https://registry-1.docker.io/v2/
curl -6 https://registry-1.docker.io/v2/
```

*Purpose:* Ensure Docker uses IPv4 (`-4` succeeds) and IPv6 fails as expected.

---

### 7. Pull & Build Docker Image

```bash
docker pull python:3.8-alpine
docker build .
```

*Purpose:* Confirm Docker image pulls and builds successfully over IPv4.

---

## Installing Minikube

### Download & Install

```bash
curl -LO https://storage.googleapis.com/minikube/releases/latest/minikube-linux-amd64
sudo install minikube-linux-amd64 /usr/local/bin/minikube
```

### Verify Installation

```bash
minikube version
docker ps   # Ensure Docker is running
```

### Start Minikube

```bash
minikube start --driver=docker
```

*Purpose:* Minikube creates a local Kubernetes cluster.

---

## Creating a Pod

### Run a Pod from Docker Image

```bash
kubectl run python-hello-world --image=<repo_name>
```

### List Pods

```bash
kubectl get pods
```

### Describe a Pod

```bash
kubectl describe pod python-hello-world
```

### Delete a Pod

```bash
kubectl delete pod python-hello-world
```

*Purpose:* Manage individual pods for testing or troubleshooting.

---

## Deployments & Scaling

### Create a Deployment with Multiple Replicas

```bash
kubectl create deployment python-hello-world --image=<repo_name> --replicas=3
```

### Verify Deployment

```bash
kubectl get deployment
kubectl get pods
```

*Observation:* Kubernetes automatically maintains the desired number of replicas. Deleting a pod triggers a replacement automatically.

---

## Services

### Expose Deployment via NodePort

```bash
kubectl expose deployment python-hello-world --type=NodePort --port=5001
```

### List Services

```bash
kubectl get svc
```

### Get Node Information

```bash
kubectl get nodes -o wide
```

*Purpose:* Retrieve the internal IP to access your application.

---

## Rolling Out New Versions

### Build & Push New Image

```bash
docker build .
docker tag <image_hash> <repo_name>:v2
docker push <repo_name>:v2
```

### Update Deployment YAML

```yaml
spec:
  replicas: 3
  strategy:
    type: Recreate
  template:
    spec:
      containers:
        - name: python-hello-world
          image: <repo_name>:v2
```

### Apply Deployment

```bash
kubectl apply -f deployment.yaml
kubectl get pods
```

*Observation:* All old pods are replaced with new pods.

### Rollback Deployment (if needed)

```bash
kubectl rollout undo deployment python-hello-world
```

---

## Summary of Commands

```bash
# Docker
docker build .
docker tag <image_hash> <repo_name>
docker push <repo_name>

# Kubernetes
kubectl create deployment <name> --image=<repo_name> --replicas=3
kubectl get pods
kubectl get deployment
kubectl delete pod <pod_name>
kubectl expose deployment <name> --type=NodePort --port=5001
kubectl get svc
kubectl get nodes -o wide
kubectl apply -f deployment.yaml
kubectl rollout undo deployment <name>
kubectl delete deployment <name>
```

*Purpose:* Step-by-step commands to build, deploy, scale, expose, update, and rollback your Python app on Kubernetes with Minikube.
