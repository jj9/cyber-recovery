# KCD Session: Kubernetes Cyber Recovery

This repository contains the presentation outline and working prototype for the Kubernetes Community Day session: **Air-Gapped, Immutable, and Isolated: Surviving Ransomware in a Cloud-Native Ecosystem**.

## Structure

*   `presentation/`: Contains the Markdown outline for the 20-minute dual presentation.
*   `manifests/`: Kubernetes manifests for mocking the immutable storage (MinIO with Object Lock) and network policies.
*   `demo-app/`: A sample stateful application (PostgreSQL + Nginx) that serves as the target of our ransomware simulation.
*   `scripts/`: Bash scripts to automate the cluster setup and the demo phases (attack, isolate, recover).

## Prerequisites

To run this demo locally, you need the following installed:

1.  [Docker](https://docs.docker.com/get-docker/) (must be running)
2.  [kind](https://kind.sigs.k8s.io/docs/user/quick-start/) (Kubernetes in Docker)
3.  [kubectl](https://kubernetes.io/docs/tasks/tools/)

## Running the Demo

### 1. Cluster Setup

Create the local `kind` cluster with Antrea CNI and Snapshot controllers:

```bash
cd scripts
./setup-cluster.sh
```

### 2. Deploy Infrastructure and Demo App

Deploy the mock immutable storage and the vulnerable demo application:

```bash
# Go back to the root of the project
cd ..

# Deploy mock storage (MinIO)
kubectl apply -f manifests/storage/minio-mock.yaml
kubectl apply -f manifests/storage/snapshot-class.yaml

# Wait for MinIO to be ready
kubectl wait --for=condition=ready pod -l app=minio -n backup-system --timeout=120s

# Deploy the demo app (create the namespace first, then deploy the app)
kubectl create namespace demo-prod
kubectl apply -f demo-app/app.yaml -n demo-prod
```

### 3. Demo Walkthrough

The demo is split into three phases corresponding to the presentation.

**Phase 1: Infection**
Simulates a ransomware attack beaconing to an external Command & Control server.
```bash
cd scripts
./simulate-attack.sh
```

**Phase 2: Isolation (The Clean Room)**
Quarantines the compromised namespace using strict NetworkPolicies.
```bash
./isolate-workload.sh
```

**Phase 3: Cyber Recovery**
Simulates restoring the application from immutable storage into a brand new, fenced "Clean Room" namespace.
```bash
./recover.sh
```

## Teardown

To clean up the environment and delete the cluster:

```bash
kind delete cluster --name kcd-cyber-recovery
```
