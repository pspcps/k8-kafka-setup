#!/bin/bash

echo "=========================================="
echo "Kafka on Kubernetes - Deployment Script"
echo "=========================================="
echo ""

# Add --validate=false to avoid certificate issues with Docker Desktop
KUBECTL_FLAGS="--validate=false"

# Step 1: Create namespace
echo "Step 1: Creating Kafka namespace..."
kubectl apply $KUBECTL_FLAGS -f namespace.yaml
if [ $? -eq 0 ]; then
  echo "✓ Namespace created"
else
  echo "✗ Failed to create namespace"
  exit 1
fi
echo ""

# Wait a bit for namespace to be ready
sleep 2

# Step 2: Create PersistentVolume and PersistentVolumeClaim
echo "Step 2: Creating PersistentVolume and PersistentVolumeClaim..."
kubectl apply $KUBECTL_FLAGS -f pv-pvc.yaml
if [ $? -eq 0 ]; then
  echo "✓ Storage resources created"
else
  echo "✗ Failed to create storage resources"
  exit 1
fi
echo ""

# Wait for PVC to be bound
echo "Waiting for PVC to be bound..."
sleep 5

# Step 3: Create Services
echo "Step 3: Creating Kafka services..."
kubectl apply $KUBECTL_FLAGS -f kafka-service.yaml
if [ $? -eq 0 ]; then
  echo "✓ Services created"
else
  echo "✗ Failed to create services"
  exit 1
fi
echo ""

# Step 4: Deploy Kafka StatefulSet
echo "Step 4: Deploying Kafka StatefulSet..."
kubectl apply $KUBECTL_FLAGS -f kafka-statefulset.yaml
if [ $? -eq 0 ]; then
  echo "✓ Kafka StatefulSet deployed"
else
  echo "✗ Failed to deploy Kafka StatefulSet"
  exit 1
fi
echo ""

# Step 5: Wait for Kafka to be ready
echo "Step 5: Waiting for Kafka pod to be ready (this may take 2-3 minutes)..."
kubectl wait --for=condition=ready pod -l app=kafka -n kafka --timeout=300s 2>/dev/null
if [ $? -eq 0 ]; then
  echo "✓ Kafka is ready"
else
  echo "⚠ Kafka pod is taking longer than expected. Checking status..."
  kubectl get pods -n kafka
  echo ""
  echo "Continuing with UI deployment. Check Kafka logs with:"
  echo "  kubectl logs -f kafka-0 -n kafka"
fi

echo ""
echo "Step 6: Deploying Kafka UI..."
kubectl apply $KUBECTL_FLAGS -f kafka-ui-deployment.yaml
kubectl apply $KUBECTL_FLAGS -f kafka-ui-service.yaml
if [ $? -eq 0 ]; then
  echo "✓ Kafka UI deployed"
else
  echo "✗ Failed to deploy Kafka UI"
  exit 1
fi
echo ""

echo "Step 7: Waiting for Kafka UI to be ready (this may take 1-2 minutes)..."
kubectl wait --for=condition=ready pod -l app=kafka-ui -n kafka --timeout=300s 2>/dev/null
if [ $? -eq 0 ]; then
  echo "✓ Kafka UI is ready"
else
  echo "⚠ Kafka UI is still starting. Check status with: kubectl get pods -n kafka"
fi

echo ""
echo "=========================================="
echo "Deployment Complete!"
echo "=========================================="
echo ""
echo "Check status with:"
echo "  kubectl get all -n kafka"
echo ""
echo "View logs with:"
echo "  kubectl logs -f kafka-0 -n kafka"
echo ""
echo "Access Kafka from within the cluster at:"
echo "  kafka-service.kafka.svc.cluster.local:9092"
echo ""
echo "Access Kafka from your local machine at:"
echo "  localhost:30092"
echo ""
echo "🎨 Access Kafka UI at:"
echo "  http://localhost:30080"
echo ""
echo "With Kafka UI you can:"
echo "  ✓ Create and manage topics"
echo "  ✓ Produce and consume messages"
echo "  ✓ View consumer groups"
echo "  ✓ Monitor cluster health"
echo ""
