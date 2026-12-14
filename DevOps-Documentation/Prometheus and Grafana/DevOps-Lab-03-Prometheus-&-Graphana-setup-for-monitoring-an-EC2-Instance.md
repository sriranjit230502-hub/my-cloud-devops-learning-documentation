
# Prometheus + Grafana + Loki Monitoring Setup

> A hands-on monitoring and logging setup using Prometheus, Node Exporter, Grafana, Loki and Promtail. Prometheus collects system metrics from the web application server, while Promtail forwards system logs to Loki. Grafana provides a centralized interface to visualize metrics and logs.

## Step 1: Monitoring Server – Install Prometheus

Update the package repositories and install the required utilities:

```bash
sudo apt-get update -y && sudo apt install zip unzip
```

<img width="893" height="941" alt="Grafana-01" src="https://github.com/user-attachments/assets/6f74c0c5-cfcb-4734-ab38-02bf35010728" />

Navigate to `/tmp` and download & extract Prometheus:

```bash
cd /tmp

wget https://github.com/prometheus/prometheus/releases/download/v3.0.1/prometheus-3.0.1.linux-amd64.tar.gz

tar xvf prometheus-3.0.1.linux-amd64.tar.gz

sudo mv prometheus-3.0.1.linux-amd64 /opt/prometheus
```

<img width="881" height="290" alt="Grafana-02" src="https://github.com/user-attachments/assets/ad98d1a6-4eba-4014-9cd1-660e6f460fd0" />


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

<img width="893" height="941" alt="Grafana-03" src="https://github.com/user-attachments/assets/cb8d0455-4a92-4550-b092-4be0d28df5fd" />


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

<img width="878" height="721" alt="Grafana-04" src="https://github.com/user-attachments/assets/71c72bed-97bb-45ec-bc97-aa8d258bd00a" />

### 2. Create user and directories

```bash
sudo useradd --system --no-create-home --shell /usr/sbin/nologin loki 2>/dev/null || true

sudo mkdir -p /opt/loki/data/{chunks,rules,wal,tsdb-index,tsdb-cache,compactor}
```

<img width="871" height="259" alt="Grafana-05" src="https://github.com/user-attachments/assets/d1d5fbcb-8a6c-4c65-b2a5-4ada1195b995" />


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

<img width="811" height="873" alt="Grafana-06" src="https://github.com/user-attachments/assets/cd28055d-b4c0-4272-9206-81e517e72484" />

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

<img width="811" height="873" alt="Grafana-07" src="https://github.com/user-attachments/assets/25b69d43-3ee9-4538-b6d2-b46d565cb732" />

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
<img width="893" height="873" alt="Grafana-08" src="https://github.com/user-attachments/assets/ec8e1b85-7383-43b8-9ade-1f7289d3dd74" />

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

<img width="877" height="377" alt="Grafana-09" src="https://github.com/user-attachments/assets/94ab1409-abf8-40d9-bd2e-3282b32efcb4" />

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

<img width="878" height="500" alt="Grafana-10" src="https://github.com/user-attachments/assets/0d0269fe-19f4-46b5-917d-266895f8023c" />

<img width="881" height="334" alt="Grafana-11" src="https://github.com/user-attachments/assets/fe5ba762-4718-4871-916f-6276bc026a82" />

## Step 4: Web Application Server – Install Node Exporter

- Download Node Exporter version 1.10.2:

```bash
cd /tmp

wget https://github.com/prometheus/node_exporter/releases/download/v1.10.2/node_exporter-1.10.2.linux-amd64.tar.gz

tar xvfz node_exporter-1.10.2.linux-amd64.tar.gz

sudo mv node_exporter-1.10.2.linux-amd64/node_exporter /usr/local/bin/

sudo chmod +x /usr/local/bin/node_exporter
```

<img width="876" height="238" alt="Grafana-12" src="https://github.com/user-attachments/assets/5f7c753e-dbc3-4c45-8ba2-c8f5a9cd286d" />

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

<img width="876" height="796" alt="Grafana-13" src="https://github.com/user-attachments/assets/2c8fd57f-d877-4d19-999f-213b458508a1" />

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

<img width="882" height="174" alt="Grafana-14" src="https://github.com/user-attachments/assets/1714ba7d-d99f-4f9f-9d94-db76bb9f353b" />

### 2. Create the user and directories

> The `adm` group allows Promtail to read `/var/log/syslog`.

```bash
sudo useradd --system --no-create-home --shell /usr/sbin/nologin -G adm promtail 2>/dev/null || true

sudo mkdir -p /opt/promtail

sudo chown -R promtail:promtail /opt/promtail
```

<img width="878" height="211" alt="Grafana-15" src="https://github.com/user-attachments/assets/d081b04c-6327-4019-ad2b-5b0f39f34c65" />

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

<img width="893" height="1040" alt="Grafana-16" src="https://github.com/user-attachments/assets/cc6aa55d-8f1d-43d0-beb4-efb328199888" />

## Step 6: Configure Grafana Data Sources

#### Open Grafana in your browser:

```text
http://MONITORING_SERVER_IP:3000
```

<img width="836" height="968" alt="Grafana-17" src="https://github.com/user-attachments/assets/a0c8295b-6d5f-458f-bad1-e2558b299f4c" />

### Add Prometheus as a data source

<img width="1542" height="968" alt="Grafana-18" src="https://github.com/user-attachments/assets/d96718d7-1a2c-4767-ada3-598481c59726" />

<img width="1542" height="968" alt="Grafana-19" src="https://github.com/user-attachments/assets/b630df77-aaec-4e38-bda2-83c79576234b" />

1. Navigate to **Connections → Data sources**.
2. Click **Add data source**.
3. Select **Prometheus**.
4. Enter the URL:

   ```text
   http://localhost:9090
   ```
<img width="1542" height="968" alt="Grafana-20" src="https://github.com/user-attachments/assets/33cdb968-a1ed-41b8-8640-287152b668d8" />

5. Click **Save & test**.

<img width="1542" height="968" alt="Grafana-21" src="https://github.com/user-attachments/assets/c75857e7-128e-4fd3-840e-278c3187250c" />

### Add Loki as a data source

<img width="1542" height="968" alt="Grafana-22" src="https://github.com/user-attachments/assets/6b8925b0-fa39-4588-9555-48cc9d14e302" />

<img width="1542" height="968" alt="Grafana-23" src="https://github.com/user-attachments/assets/f4eff731-a4df-43d2-b2f6-fffa95ee2599" />

1. Navigate to **Connections → Data sources**.
2. Click **Add data source**.
3. Select **Loki**.
4. Enter the URL:

   ```text
   http://localhost:3100
   ```
   
<img width="1542" height="968" alt="Grafana-24" src="https://github.com/user-attachments/assets/d49de5a0-437e-4731-8fe9-ace3f61b5402" />

5. Click **Save & test**.

<img width="1542" height="968" alt="Grafana-25" src="https://github.com/user-attachments/assets/70140abb-3260-4bfb-851a-77ff2f2e9460" />

***

***

<img width="1920" height="1050" alt="Grafana-26" src="https://github.com/user-attachments/assets/6b98568c-aba5-4e3a-9862-29e98c8d6368" />

***


