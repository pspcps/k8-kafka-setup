# 🎨 Kafka UI Quick Start Guide

## Access the UI

After running the deployment script, open your browser:

```
http://localhost:30080
```

## 📝 Common Tasks

### 1️⃣ Create a Topic

1. Click **"Topics"** in the left sidebar
2. Click **"Add a Topic"** button (top right)
3. Fill in the details:
   - **Topic Name**: e.g., `my-first-topic`
   - **Number of Partitions**: `1` (for testing)
   - **Replication Factor**: `1` (we have 1 broker)
   - **Min In Sync Replicas**: `1`
4. Click **"Submit"**

✅ Your topic is created!

---

### 2️⃣ Produce Messages (Send Data)

1. Click on your topic name from the Topics list
2. Click the **"Produce Message"** tab
3. Select **"All partitions"** or a specific partition
4. In the **"Content"** field, enter your message:
   ```json
   {
     "name": "John Doe",
     "email": "john@example.com",
     "timestamp": "2025-12-18T10:30:00Z"
   }
   ```
5. Click **"Produce Message"**

✅ Message sent to Kafka!

**Tips:**
- Use **JSON** format for structured data
- Use **Plain text** for simple messages
- You can add **Headers** and **Keys** for advanced scenarios

---

### 3️⃣ Consume Messages (Read Data)

1. Click on your topic name
2. Click the **"Messages"** tab
3. View all messages with:
   - Timestamp
   - Partition
   - Offset
   - Key
   - Content

**Filter Options:**
- Search by content
- Filter by partition
- Filter by timestamp
- Jump to specific offset

**Download:**
- Click **"Download"** to export messages as JSON

---

### 4️⃣ View Topic Details

Click on any topic to see:
- **Overview**: Partitions, replication, size
- **Messages**: All messages in the topic
- **Consumers**: Active consumer groups
- **Settings**: Configuration parameters
- **Statistics**: Throughput, message rate

---

### 5️⃣ Monitor Cluster Health

1. Click **"Brokers"** in the sidebar
2. View:
   - Broker status (online/offline)
   - Disk usage
   - Number of partitions
   - Leader/replica distribution

---

### 6️⃣ Manage Consumer Groups

1. Click **"Consumers"** in the sidebar
2. View all consumer groups
3. For each group, see:
   - **Consumer Lag**: How far behind consumers are
   - **Active Members**: Connected consumers
   - **Topics**: Which topics they're consuming

**Reset Offsets:**
- Click on a consumer group
- Click **"Reset Offset"**
- Choose offset position (beginning, end, specific)

---

## 🎯 Real-World Example

### E-Commerce Order Processing

**Step 1: Create Topic**
```
Topic Name: orders
Partitions: 3
Replication: 1
```

**Step 2: Produce Order Message**
```json
{
  "orderId": "ORD-12345",
  "customerId": "CUST-789",
  "items": [
    {"productId": "PROD-001", "quantity": 2, "price": 29.99},
    {"productId": "PROD-002", "quantity": 1, "price": 49.99}
  ],
  "total": 109.97,
  "status": "pending",
  "timestamp": "2025-12-18T10:30:00Z"
}
```

**Step 3: View Messages**
- Click on "orders" topic
- See all orders in real-time
- Filter by status or time

**Step 4: Monitor Processing**
- Check consumer groups to see if orders are being processed
- Monitor lag to ensure no backlog

---

## 🔧 Advanced Features

### Schema Registry Integration
- If you add a schema registry, Kafka UI will:
  - Validate messages against schemas
  - Show schema versions
  - Allow schema browsing

### ACL Management
- Configure Access Control Lists
- Manage user permissions
- Set topic-level security

### KSQL Support
- Write KSQL queries
- Create streams and tables
- Process data in real-time

---

## 📊 Dashboard Overview

When you open Kafka UI, you'll see:

**Left Sidebar:**
- 🏠 Dashboard - Cluster overview
- 📁 Topics - Manage topics
- 👥 Consumers - Consumer groups
- 🖥️ Brokers - Broker status
- ⚙️ Schema Registry - (if configured)

**Main Area:**
- Cluster health metrics
- Recent topics
- Broker statistics
- Quick actions

---

## 💡 Pro Tips

1. **Use JSON for Messages**: Easier to read and parse
2. **Monitor Consumer Lag**: High lag = processing bottleneck
3. **Partition Strategy**: More partitions = more parallelism
4. **Key Your Messages**: Messages with same key go to same partition
5. **Regular Cleanup**: Delete old test topics to keep it clean

---

## 🎓 Terminology

- **Topic**: Category/channel where messages are published
- **Partition**: Subdivision of a topic for parallelism
- **Producer**: Application that sends messages
- **Consumer**: Application that reads messages
- **Offset**: Position of a message in a partition
- **Consumer Group**: Set of consumers working together
- **Lag**: How far behind a consumer is from the latest message

---

## 🆘 Troubleshooting UI

### Can't Access UI
```bash
# Check if pod is running
kubectl get pods -n kafka -l app=kafka-ui

# Check logs
kubectl logs -f deployment/kafka-ui -n kafka

# Port forward (alternative access)
kubectl port-forward -n kafka svc/kafka-ui-service 8080:8080
# Then access at http://localhost:8080
```

### UI Shows "Connection Failed"
- Wait 1-2 minutes after deployment for Kafka to be fully ready
- Check if Kafka pod is running: `kubectl get pods -n kafka`
- Restart Kafka UI: `kubectl rollout restart deployment kafka-ui -n kafka`

### Changes Not Appearing
- Refresh the browser (Cmd+R or Ctrl+R)
- Clear browser cache
- Check if your operation succeeded in the logs

---

## 🚀 Next Steps

1. **Integrate Your Application**: Connect your app to Kafka at `localhost:30092`
2. **Test Message Flow**: Create producer and consumer applications
3. **Monitor Performance**: Use Kafka UI to track throughput and lag
4. **Explore Advanced Features**: Try out consumer groups, schemas, etc.

---

**Happy Kafka-ing! 🎉**

For more details, check the main [README.md](./README.md) file.
