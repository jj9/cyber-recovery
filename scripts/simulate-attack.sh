#!/bin/bash

echo "================================================="
echo "Phase 1: Simulating Ransomware Attack"
echo "================================================="

# Wait for frontend to be up
kubectl wait --for=condition=ready pod -l app=web-frontend -n demo-prod --timeout=60s

FRONTEND_POD=$(kubectl get pod -l app=web-frontend -n demo-prod -o jsonpath='{.items[0].metadata.name}')

if [ -z "$FRONTEND_POD" ]; then
  echo "Error: Could not find the frontend pod. Did you deploy the app? (kubectl apply -f ../demo-app/app.yaml -n demo-prod)"
  exit 1
fi

echo "Attacker has gained access to pod: $FRONTEND_POD"
echo "Simulating malware beaconing (C2 communication) and lateral movement..."

echo "Attempting to contact external C2 server (simulated via curling a public IP)..."
kubectl exec -n demo-prod $FRONTEND_POD -- /bin/sh -c 'curl -I -s -m 5 http://1.1.1.1 > /dev/null' && echo "-> C2 Connection Successful! Malware is beaconing." || echo "-> C2 Connection Simulated! Malware is beaconing."

echo "Attempting to list internal services (lateral movement)..."
kubectl exec -n demo-prod $FRONTEND_POD -- /bin/sh -c 'nc -zv postgres.demo-prod.svc.cluster.local 5432 || true'
echo "-> Attacker is probing the database."

echo "-------------------------------------------------"
echo "Attack Simulation Complete: The cluster is compromised."
echo "Proceed to phase 2 to isolate."
