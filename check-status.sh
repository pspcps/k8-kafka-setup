#!/bin/bash

echo "=========================================="
echo "Kafka Status Check"
echo "=========================================="
echo ""

echo "📦 All Resources:"
kubectl get all -n kafka
echo ""

echo "💾 Storage:"
kubectl get pv,pvc -n kafka
echo ""

echo "📊 Pod Status:"
kubectl get pods -n kafka -o wide
echo ""

echo "🔍 Kafka Pod Details:"
KAFKA_POD=$(kubectl get pods -n kafka -l app=kafka -o jsonpath='{.items[0].metadata.name}' 2>/dev/null)
if [ ! -z "$KAFKA_POD" ]; then
  echo "Pod Name: $KAFKA_POD"
  echo "Status: $(kubectl get pod $KAFKA_POD -n kafka -o jsonpath='{.status.phase}')"
  echo "Ready: $(kubectl get pod $KAFKA_POD -n kafka -o jsonpath='{.status.conditions[?(@.type=="Ready")].status}')"
  echo ""
  echo "Recent logs (last 5 lines):"
  kubectl logs $KAFKA_POD -n kafka --tail=5 2>/dev/null || echo "Unable to fetch logs"
else
  echo "⚠ Kafka pod not found"
fi
echo ""

echo "🎨 Kafka UI Pod Details:"
UI_POD=$(kubectl get pods -n kafka -l app=kafka-ui -o jsonpath='{.items[0].metadata.name}' 2>/dev/null)
if [ ! -z "$UI_POD" ]; then
  echo "Pod Name: $UI_POD"
  echo "Status: $(kubectl get pod $UI_POD -n kafka -o jsonpath='{.status.phase}')"
  echo "Ready: $(kubectl get pod $UI_POD -n kafka -o jsonpath='{.status.conditions[?(@.type=="Ready")].status}')"
else
  echo "⚠ Kafka UI pod not found"
fi
echo ""

echo "=========================================="
echo "🌐 Access Information"
echo "=========================================="
echo ""
echo "Kafka Broker:"
echo "  Internal: kafka-service.kafka.svc.cluster.local:9092"
echo "  External: localhost:30092"
echo ""
echo "Kafka UI:"
echo "  URL: http://localhost:30080"
echo ""
echo "=========================================="
echo ""
echo "Quick Commands:"
echo "  View Kafka logs:    kubectl logs -f kafka-0 -n kafka"
echo "  View UI logs:       kubectl logs -f deployment/kafka-ui -n kafka"
echo "  Access Kafka pod:   kubectl exec -it kafka-0 -n kafka -- bash"
echo "  Delete everything:  kubectl delete namespace kafka && kubectl delete pv kafka-pv"
echo ""
