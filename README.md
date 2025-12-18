# Kafka on Kubernetes (KRaft Mode - No ZooKeeper)

This setup deploys Apache Kafka in **KRaft mode** (without ZooKeeper) on Kubernetes with persistent storage.

## 📋 Prerequisites

- Docker Desktop with Kubernetes enabled
- kubectl installed and configured
- Basic understanding of Kubernetes concepts (don't worry, I'll guide you!)

## 🏗️ Architecture

- **Kafka in KRaft Mode**: Latest Kafka without ZooKeeper dependency
- **Kafka UI**: Web-based interface for managing Kafka (provectus/kafka-ui)
- **StatefulSet**: Ensures stable pod identity and ordered deployment
- **PersistentVolume**: Stores Kafka data so it survives pod restarts
- **Services**: Provides network access to Kafka and UI

## 📁 Files Overview

1. `namespace.yaml` - Creates a separate namespace for Kafka
2. `pv-pvc.yaml` - Defines storage (PersistentVolume & PersistentVolumeClaim)
3. `kafka-statefulset.yaml` - Main Kafka deployment configuration
4. `kafka-service.yaml` - Network services for accessing Kafka
5. `kafka-ui-deployment.yaml` - Kafka UI web interface deployment
6. `kafka-ui-service.yaml` - Service for accessing Kafka UI
7. `deploy-kafka.sh` - Automated deployment script

## 🚀 Quick Start

### Option 1: Automated Deployment (Recommended for Beginners)

```bash
# Navigate to the kafka-k8s directory
cd kafka-k8s

# Make the script executable
chmod +x deploy-kafka.sh

# Run the deployment script
./deploy-kafka.sh
```

### Option 2: Manual Step-by-Step Deployment

If you want to understand each step:

```bash
# Step 1: Create the namespace
kubectl apply -f namespace.yaml

# Step 2: Create storage resources
kubectl apply -f pv-pvc.yaml

# Step 3: Create services
kubectl apply -f kafka-service.yaml

# Step 4: Deploy Kafka
kubectl apply -f kafka-statefulset.yaml

# Step 5: Wait for Kafka to be ready
kubectl wait --for=condition=ready pod -l app=kafka -n kafka --timeout=300s

# Step 6: Deploy Kafka UI
kubectl apply -f kafka-ui-deployment.yaml
kubectl apply -f kafka-ui-service.yaml

# Step 7: Wait for Kafka UI to be ready
kubectl wait --for=condition=ready pod -l app=kafka-ui -n kafka --timeout=300s
```

## 🔍 Verify Installation

### Check all resources
```bash
kubectl get all -n kafka
```

Expected output:
```
NAME                           READY   STATUS    RESTARTS   AGE
pod/kafka-0                    1/1     Running   0          2m
pod/kafka-ui-xxxxxxxxxx-xxxxx  1/1     Running   0          1m

NAME                         TYPE        CLUSTER-IP      EXTERNAL-IP   PORT(S)             AGE
service/kafka-headless       ClusterIP   None            <none>        9092/TCP,9093/TCP   2m
service/kafka-service        NodePort    10.96.123.456   <none>        9092:30092/TCP      2m
service/kafka-ui-service     NodePort    10.96.123.457   <none>        8080:30080/TCP      1m

NAME                       READY   UP-TO-DATE   AVAILABLE   AGE
deployment.apps/kafka-ui   1/1     1            1           1m

NAME                     READY   AGE
statefulset.apps/kafka   1/1     2m
```

### Check pod status
```bash
kubectl get pods -n kafka
```

### View Kafka logs
```bash
kubectl logs -f kafka-0 -n kafka
```

### Check storage
```bash
kubectl get pv,pvc -n kafka
```

### View Kafka UI logs
```bash
kubectl logs -f deployment/kafka-ui -n kafka
```

## 🎨 Using Kafka UI (Recommended!)

### Access the UI
Open your browser and go to:
```
http://localhost:30080
```

### What You Can Do in Kafka UI:

#### 1. **Create Topics**
- Click on "Topics" in the sidebar
- Click "Add a Topic" button
- Enter topic name, partitions, and replication factor
- Click "Submit"

#### 2. **Produce Messages**
- Navigate to your topic
- Click "Produce Message" tab
- Select partition or use "All partitions"
- Enter your message content (supports JSON, Plain text, etc.)
- Click "Produce Message"

#### 3. **Consume Messages**
- Navigate to your topic
- Click "Messages" tab
- View all messages with timestamps
- Filter and search messages
- Download messages as JSON

#### 4. **Monitor Cluster**
- View broker status
- Check disk usage
- Monitor active connections
- View consumer groups and their lag

#### 5. **Manage Consumer Groups**
- View all consumer groups
- Check consumer lag
- Reset consumer offsets
- Delete consumer groups

## 🧪 Testing Kafka (Command Line)

**Note**: For most tasks, using the Kafka UI (http://localhost:30080) is much easier! These command-line instructions are for advanced users or automation.

### 1. Access Kafka Pod
```bash
kubectl exec -it kafka-0 -n kafka -- bash
```

### 2. Create a Test Topic
Inside the pod:
```bash
/opt/kafka/bin/kafka-topics.sh --create \
  --topic test-topic \
  --bootstrap-server localhost:9092 \
  --partitions 1 \
  --replication-factor 1
```

### 3. List Topics
```bash
/opt/kafka/bin/kafka-topics.sh --list \
  --bootstrap-server localhost:9092
```

### 4. Produce Messages
```bash
/opt/kafka/bin/kafka-console-producer.sh \
  --topic test-topic \
  --bootstrap-server localhost:9092
```
Type some messages and press Enter after each. Press Ctrl+C to exit.

### 5. Consume Messages
Open another terminal and exec into the pod again:
```bash
kubectl exec -it kafka-0 -n kafka -- bash
```

Then consume messages:
```bash
/opt/kafka/bin/kafka-console-consumer.sh \
  --topic test-topic \
  --bootstrap-server localhost:9092 \
  --from-beginning
```

## 🔌 Connecting to Kafka

### From Inside Kubernetes Cluster
Use this address in your applications:
```
kafka-service.kafka.svc.cluster.local:9092
```

### From Your Local Machine
Use this address:
```
localhost:30092
```

**Kafka UI Access**:
```
http://localhost:30080
```

Example with Node.js (kafkajs):
```javascript
const { Kafka } = require('kafkajs');

const kafka = new Kafka({
  clientId: 'my-app',
  brokers: ['localhost:30092']
});
```

## 🔄 Common Operations

### Restart Kafka
```bash
kubectl rollout restart statefulset kafka -n kafka
```

### Restart Kafka UI
```bash
kubectl rollout restart deployment kafka-ui -n kafka
```

### Scale Kafka (for multi-node clusters)
```bash
# Note: You'll need to adjust the StatefulSet config for multiple replicas
kubectl scale statefulset kafka --replicas=3 -n kafka
```

### View Kafka Configuration
```bash
kubectl describe statefulset kafka -n kafka
```

### View Kafka UI Configuration
```bash
kubectl describe deployment kafka-ui -n kafka
```

### Check Storage Usage
```bash
kubectl exec -it kafka-0 -n kafka -- df -h /var/lib/kafka/data
```

## 🧹 Cleanup

### Delete everything (including data)
```bash
kubectl delete -f kafka-ui-deployment.yaml
kubectl delete -f kafka-ui-service.yaml
kubectl delete -f kafka-statefulset.yaml
kubectl delete -f kafka-service.yaml
kubectl delete -f pv-pvc.yaml
kubectl delete -f namespace.yaml
```

### Quick cleanup (single command)
```bash
kubectl delete namespace kafka
kubectl delete pv kafka-pv
```

## 🐛 Troubleshooting

### Pod is not starting
```bash
# Check pod events
kubectl describe pod kafka-0 -n kafka

# Check logs
kubectl logs kafka-0 -n kafka
```

### Storage issues
```bash
# Check PVC status
kubectl get pvc -n kafka

# Check PV status
kubectl get pv
```

### Can't connect to Kafka
```bash
# Check if services are running
kubectl get svc -n kafka

# Test connectivity from another pod
kubectl run -it --rm debug --image=busybox --restart=Never -- telnet kafka-service.kafka.svc.cluster.local 9092
```

### Can't access Kafka UI
```bash
# Check if Kafka UI pod is running
kubectl get pods -n kafka -l app=kafka-ui

# Check Kafka UI logs
kubectl logs -f deployment/kafka-ui -n kafka

# Check if service is running
kubectl get svc kafka-ui-service -n kafka

# Port-forward if NodePort isn't working
kubectl port-forward -n kafka svc/kafka-ui-service 8080:8080
# Then access at http://localhost:8080
```

### Kafka is in CrashLoopBackOff
This usually means Kafka is having issues starting. Common causes:
1. Not enough resources (increase memory/CPU in statefulset.yaml)
2. Storage not available
3. Configuration errors

Check logs for specific error messages:
```bash
kubectl logs kafka-0 -n kafka --previous
```

## 📊 Resource Requirements

Current configuration:

**Kafka:**
- **Memory**: 512Mi request, 1Gi limit
- **CPU**: 500m request, 1000m limit
- **Storage**: 10Gi persistent volume

**Kafka UI:**
- **Memory**: 256Mi request, 512Mi limit
- **CPU**: 250m request, 500m limit

Adjust these in `kafka-statefulset.yaml` and `kafka-ui-deployment.yaml` based on your needs.

## 🔒 Data Persistence

Your Kafka data is stored in:
- **PersistentVolume path**: `/mnt/data/kafka` on your host machine
- **Pod mount path**: `/var/lib/kafka/data`

Even if the pod is deleted or crashes, your data remains safe in the PersistentVolume.

## 📚 Additional Resources

- [Apache Kafka KRaft Documentation](https://kafka.apache.org/documentation/#kraft)
- [Provectus Kafka UI GitHub](https://github.com/provectus/kafka-ui)
- [Kubernetes StatefulSets](https://kubernetes.io/docs/concepts/workloads/controllers/statefulset/)
- [Kubernetes Persistent Volumes](https://kubernetes.io/docs/concepts/storage/persistent-volumes/)

## ✅ What Makes This Setup Production-Ready?

1. ✅ **No ZooKeeper**: Using modern KRaft mode
2. ✅ **Web UI**: Easy management with Kafka UI
3. ✅ **Persistent Storage**: Data survives pod restarts
4. ✅ **StatefulSet**: Proper Kafka deployment pattern
5. ✅ **Resource Limits**: Prevents resource exhaustion
6. ✅ **Headless Service**: Enables proper StatefulSet networking
7. ✅ **NodePort Service**: Easy local access for development
8. ✅ **Health Checks**: Liveness and readiness probes for Kafka UI

## 🎓 Learning Notes

### What is a StatefulSet?
A StatefulSet is like a Deployment, but for applications that need:
- Stable, unique network identifiers
- Stable persistent storage
- Ordered deployment and scaling

Perfect for databases and message brokers like Kafka!

### What is a PersistentVolume (PV)?
Storage in Kubernetes that exists independently of pods. Think of it as a "hard drive" for your cluster.

### What is a PersistentVolumeClaim (PVC)?
A request for storage. Your pod says "I need 10GB of storage" through a PVC.

### What is KRaft Mode?
Kafka's new architecture that removes the dependency on ZooKeeper. It uses Kafka's own consensus protocol, making the setup simpler and more efficient.

---

**Need Help?** If something isn't working, check the Troubleshooting section or examine the logs using the commands provided above.
