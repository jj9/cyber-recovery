#!/bin/bash

echo "================================================="
echo "Phase 2: Isolating the Compromised Workload"
echo "================================================="

echo "Labeling the 'demo-prod' namespace for isolation..."
kubectl label namespace demo-prod environment=clean-room --overwrite

echo "Applying strict network isolation policies (Clean Room Fencing)..."
# We apply the default k8s deny all policy to the namespace directly
kubectl apply -f ../manifests/network/k8s-default-deny.yaml -n demo-prod

echo "Isolation policies applied."
echo "Testing beaconing after isolation..."

FRONTEND_POD=$(kubectl get pod -l app=web-frontend -n demo-prod -o jsonpath='{.items[0].metadata.name}')

if [ -z "$FRONTEND_POD" ]; then
  echo "Error: Could not find the frontend pod."
  exit 1
fi

echo "Attempting to contact external C2 server again..."
# This should time out because of the network policy
kubectl exec -n demo-prod $FRONTEND_POD -- /bin/sh -c 'curl -I -s -m 3 http://1.1.1.1 > /dev/null && echo "Connection succeeded!" || echo "Connection blocked by policy!"'

echo "-------------------------------------------------"
echo "Workload is now isolated. Forensics can be performed safely."
echo "Proceed to phase 3 for recovery."
