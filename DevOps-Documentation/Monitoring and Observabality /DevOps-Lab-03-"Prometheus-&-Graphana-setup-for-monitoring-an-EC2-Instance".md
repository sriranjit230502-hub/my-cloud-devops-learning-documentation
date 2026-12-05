
# Prometheus + Grafana + Loki Monitoring Setup

> A hands-on monitoring and logging setup using Prometheus, Node Exporter, Grafana, Loki and Promtail. Prometheus collects system metrics from the web application server, while Promtail forwards system logs to Loki. Grafana provides a centralized interface to visualize metrics and logs.

## Step 1: Monitoring Server – Install Prometheus

Update the package repositories and install the required utilities:

```bash
sudo apt-get update -y && sudo apt install zip unzip
```

Navigate to `/tmp` and download & extract Prometheus:

```bash
cd /tmp

wget https://github.com/prometheus/prometheus/releases/download/v3.0.1/prometheus-3.0.1.linux-amd64.tar.gz

tar xvf prometheus-3.0.1.linux-amd64.tar.gz

sudo mv prometheus-3.0.1.linux-amd64 /opt/prometheus
```

### Configure Prometheus

> Point Prometheus to the target server's IP address by replacing `TARGET_SERVER_IP` with the appropriate IP address.

Create the configuration file:

```bash
cat <<EOF | sudo tee /opt/prometheus/prometheus.yml
global:
  scrape_interval: 15s

scrape_configs:
  - job_name: "prometheus"
    static_configs:
      - targets: ["localhost:9090"]

  - job_name: "node_exporter"
    static_configs:
      - targets: ["65.2.5.140:9100"]
EOF
```

### Run Prometheus

```bash
cd /opt/prometheus

./prometheus --config.file=prometheus.yml
```

> Run Prometheus in the background and redirect its output to a log file:

```bash
nohup ./prometheus --config.file=prometheus.yml > /tmp/prometheus.log 2>&1 &

cat /tmp/prometheus.log
```

## Step 2: Monitoring Server – Install Loki

### 1. Download and install the binary

```bash
cd /tmp

sudo apt-get update && sudo apt-get install -y unzip curl

wget https://github.com/grafana/loki/releases/download/v3.3.2/loki-linux-amd64.zip

unzip -o loki-linux-amd64.zip

sudo mv loki-linux-amd64 /usr/local/bin/loki

sudo chmod +x /usr/local/bin/loki
```

### 2. Create user and directories

```bash
sudo useradd --system --no-create-home --shell /usr/sbin/nologin loki 2>/dev/null || true

sudo mkdir -p /opt/loki/data/{chunks,rules,wal,tsdb-index,tsdb-cache,compactor}
```

### 3. Configure Loki

```bash
sudo tee /opt/loki/loki-config.yml > /dev/null << 'EOF'
auth_enabled: false

server:
  http_listen_port: 3100
  grpc_listen_port: 9095

common:
  instance_addr: 127.0.0.1
  path_prefix: /opt/loki/data
  storage:
    filesystem:
      chunks_directory: /opt/loki/data/chunks
      rules_directory: /opt/loki/data/rules
  replication_factor: 1
  ring:
    kvstore:
      store: inmemory

ingester:
  wal:
    dir: /opt/loki/data/wal

storage_config:
  tsdb_shipper:
    active_index_directory: /opt/loki/data/tsdb-index
    cache_location: /opt/loki/data/tsdb-cache

compactor:
  working_directory: /opt/loki/data/compactor

schema_config:
  configs:
    - from: 2024-01-01
      store: tsdb
      object_store: filesystem
      schema: v13
      index:
        prefix: index_
        period: 24h
EOF
```

#### Set ownership:

```bash
sudo chown -R loki:loki /opt/loki
```

### 4. Validate the configuration

```bash
sudo -u loki /usr/local/bin/loki -config.file=/opt/loki/loki-config.yml -verify-config
```

### 5. Create the systemd service

```bash
sudo tee /etc/systemd/system/loki.service > /dev/null << 'EOF'
[Unit]
Description=Grafana Loki
After=network-online.target
Wants=network-online.target

[Service]
User=loki
Group=loki
Type=simple
ExecStart=/usr/local/bin/loki -config.file=/opt/loki/loki-config.yml
Restart=on-failure
RestartSec=5

[Install]
WantedBy=multi-user.target
EOF
```

### 6. Start Loki

```bash
sudo systemctl daemon-reload

sudo systemctl enable --now loki

sleep 20

sudo systemctl status loki --no-pager

curl -s localhost:3100/ready
```

#### View live logs:

```bash
journalctl -u loki -f
```

#### Restart Loki after configuration changes:

```bash
sudo systemctl restart loki
```

#### Confirm the metrics endpoint:

```bash
curl -s localhost:3100/metrics | head
```

#### Run Loki in the background:

```bash
cd /opt/loki

nohup loki -config.file=/opt/loki/loki-config.yml > /tmp/loki.log 2>&1 &
```

> Loki does not provide a visual dashboard by itself. Grafana is used to view the collected logs. Loki is ready when it responds at:

```text
http://localhost:3100/ready
```

## Step 3: Monitoring Server – Install Grafana

### 1. Add the Grafana key and repository

- Install the required packages:

```bash
sudo apt-get install -y apt-transport-https wget gpg

sudo mkdir -p /etc/apt/keyrings
```

- Download and add the Grafana GPG key:

```bash
wget -q -O - https://apt.grafana.com/gpg.key | gpg --dearmor | sudo tee /etc/apt/keyrings/grafana.gpg > /dev/null
```

- Add the Grafana repository:

```bash
echo "deb [signed-by=/etc/apt/keyrings/grafana.gpg] https://apt.grafana.com stable main" | sudo tee /etc/apt/sources.list.d/grafana.list
```

### 2. Install and start Grafana

```bash
sudo apt-get update

sudo apt-get install -y grafana

sudo systemctl daemon-reload

sudo systemctl enable --now grafana-server

systemctl status grafana-server
```

## Step 4: Web Application Server – Install Node Exporter

- Download Node Exporter version 1.10.2:

```bash
cd /tmp

wget https://github.com/prometheus/node_exporter/releases/download/v1.10.2/node_exporter-1.10.2.linux-amd64.tar.gz

tar xvfz node_exporter-1.10.2.linux-amd64.tar.gz

sudo mv node_exporter-1.10.2.linux-amd64/node_exporter /usr/local/bin/

sudo chmod +x /usr/local/bin/node_exporter
```

### 1. Create the service user

```bash
sudo useradd -rs /bin/false node_exporter 2>/dev/null || true
```

### 2. Create the systemd service

```bash
sudo tee /etc/systemd/system/node_exporter.service > /dev/null << 'EOF'
[Unit]
Description=Prometheus Node Exporter
After=network-online.target
Wants=network-online.target

[Service]
User=node_exporter
Group=node_exporter
Type=simple
ExecStart=/usr/local/bin/node_exporter
Restart=on-failure
RestartSec=5

[Install]
WantedBy=multi-user.target
EOF
```

### 3. Start the service and enable it on boot

```bash
sudo systemctl daemon-reload

sudo systemctl enable --now node_exporter

sudo systemctl status node_exporter --no-pager
```

### 4. Verify

```bash
curl -s localhost:9100/metrics | head
```

#### View live logs:

```bash
journalctl -u node_exporter -f
```

#### Restart Node Exporter:

```bash
sudo systemctl restart node_exporter
```

#### Stop Node Exporter:

```bash
sudo systemctl stop node_exporter
```

## Step 5: Web Application Server – Install Promtail

### 1. Install the binary

- Download Promtail version 3.3.2:

```bash
cd /tmp

wget https://github.com/grafana/loki/releases/download/v3.3.2/promtail-linux-amd64.zip

unzip -o promtail-linux-amd64.zip

sudo mv promtail-linux-amd64 /usr/local/bin/promtail

sudo chmod +x /usr/local/bin/promtail
```

### 2. Create the user and directories

> The `adm` group allows Promtail to read `/var/log/syslog`.

```bash
sudo useradd --system --no-create-home --shell /usr/sbin/nologin -G adm promtail 2>/dev/null || true

sudo mkdir -p /opt/promtail

sudo chown -R promtail:promtail /opt/promtail
```

### 3. Create the Promtail configuration

```bash
sudo tee /opt/promtail/promtail-config.yml > /dev/null << 'EOF'
server:
  http_listen_port: 9080
  grpc_listen_port: 0

positions:
  filename: /opt/promtail/positions.yaml

clients:
  - url: http://LOKI_IP:3100/loki/api/v1/push

scrape_configs:
  - job_name: syslog
    static_configs:
      - targets:
          - localhost
        labels:
          job: syslog
          host: ${HOSTNAME}
          __path__: /var/log/syslog
EOF
```

> Replace `LOKI_IP` with the private IP address of the monitoring server.

```bash
sudo sed -i 's/LOKI_IP/13.0.28.154/' /opt/promtail/promtail-config.yml
```

### 4. Create the Promtail systemd service

```bash
sudo tee /etc/systemd/system/promtail.service > /dev/null << 'EOF'
[Unit]
Description=Promtail
After=network-online.target
Wants=network-online.target

[Service]
User=promtail
Group=promtail
Type=simple
ExecStart=/usr/local/bin/promtail -config.file=/opt/promtail/promtail-config.yml -config.expand-env=true
Environment=HOSTNAME=%H
Restart=on-failure
RestartSec=5

[Install]
WantedBy=multi-user.target
EOF
```

### 5. Start Promtail

```bash
sudo systemctl daemon-reload

sudo systemctl enable --now promtail

sudo systemctl status promtail --no-pager
```

## Step 6: Configure Grafana Data Sources

#### Open Grafana in your browser:

```text
http://MONITORING_SERVER_IP:3000
```

### Add Prometheus as a data source

1. Navigate to **Connections → Data sources**.
2. Click **Add data source**.
3. Select **Prometheus**.
4. Enter the URL:

   ```text
   http://localhost:9090
   ```

5. Click **Save & test**.

### Add Loki as a data source

1. Navigate to **Connections → Data sources**.
2. Click **Add data source**.
3. Select **Loki**.
4. Enter the URL:

   ```text
   http://localhost:3100
   ```

5. Click **Save & test**.
