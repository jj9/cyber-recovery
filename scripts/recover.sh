#!/bin/bash

echo "================================================="
echo "Phase 3: Cyber Recovery from Immutable Storage"
echo "================================================="

echo "Simulating fetching data from Object-Locked S3..."
echo "Verifying backup integrity..."
sleep 2

echo "Creating new namespace for clean recovery: 'demo-recovered'"
kubectl get namespace demo-recovered >/dev/null 2>&1 || kubectl create namespace demo-recovered
# Apply clean room label immediately so it boots up safely
kubectl label namespace demo-recovered environment=clean-room --overwrite

echo "Applying network isolation to the recovered namespace..."
kubectl apply -f ../manifests/network/k8s-default-deny.yaml -n demo-recovered

echo "Restoring stateful application..."
# In a real scenario, we would create a PVC from a VolumeSnapshot here.
# For the demo, we'll re-apply the app manifests into the new namespace.
kubectl apply -f ../demo-app/app.yaml -n demo-recovered

echo "Waiting for recovered application to come online in the clean room..."
kubectl wait --for=condition=ready pod -l app=postgres -n demo-recovered --timeout=120s
kubectl wait --for=condition=ready pod -l app=web-frontend -n demo-recovered --timeout=120s

echo "-------------------------------------------------"
echo "Recovery successful! The application is running in a fenced 'Clean Room' environment."
echo "Administrators can now verify the restored data without risking re-infection."
echo "Demo complete."
