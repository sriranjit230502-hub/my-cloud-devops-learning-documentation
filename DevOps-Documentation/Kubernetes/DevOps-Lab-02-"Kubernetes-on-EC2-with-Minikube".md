# Kubernetes on EC2 with Minikube: Deploy, Self-Heal, Expose, Update, Roll Back

A hands-on lab that runs a single-node Kubernetes cluster (Minikube) on an Ubuntu EC2 instance. I have deployed an app, watched Kubernetes heal itself, exposed the app with a Service, performed a rolling update, and a rollback.

## Prerequisites

- An Ubuntu EC2 instance (at least 2 vCPU and 4 GB RAM recommended).
- Log in as a normal user such as `ubuntu`, not root. Minikube's Docker driver refuses to run as root.

## Step 1: Install Tools

Install the utilities:

```bash
sudo apt-get update -y && sudo apt-get install -y zip unzip tree curl wget
```

Create the project directory:

```bash
sudo mkdir -p /opt/k8s-project

sudo chown $USER:$USER /opt/k8s-project

cd /opt/k8s-project
```

## Step 2: Install Docker

Docker is the container runtime that Minikube uses to build its node.

```bash
sudo apt-get update && sudo apt-get install -y docker.io

sudo usermod -aG docker $USER  # usermod -aG docker lets your user run Docker without sudo.

newgrp docker   # newgrp docker applies the new group in the current shell

docker run hello-world
```

## Step 3: Install kubectl and Minikube

```bash
sudo snap install kubectl --classic

kubectl version --client

curl -LO https://storage.googleapis.com/minikube/releases/latest/minikube-linux-amd64

sudo install minikube-linux-amd64 /usr/local/bin/minikube

rm minikube-linux-amd64

minikube version
```

## Step 4: Start the Cluster

```bash
minikube start --driver=docker

kubectl get nodes  # The node should show Ready
```

## Step 5: Access the Kubernetes Dashboard

**Tab 1: Start the dashboard.**

```bash
minikube dashboard --url

kubectl proxy --address=0.0.0.0 --port=8001 --accept-hosts='.*'
```

**Open port 8001 in AWS:**

1. AWS Console → EC2 → Instances → select your instance.
2. Security tab → click the Security Group.
3. Edit inbound rules → Add rule.
4. Type: Custom TCP, Port: 8001, Source: My IP.
5. Save.

Browse to:

```text
http://<EC2-PUBLIC-IP>:8001/api/v1/namespaces/kubernetes-dashboard/services/http:kubernetes-dashboard:/proxy/
```

> ⚠️ **Warning:** Keep the source as My IP. Never use `0.0.0.0/0` here, because the dashboard gives full cluster control.

## Step 6: Create the Deployment Manifest

Go back to Tab 1:

```bash
cd /opt/k8s-project

cat > deployment.yaml << 'EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: hello-app
spec:
  replicas: 3
  selector:
    matchLabels:
      app: hello
  template:
    metadata:
      labels:
        app: hello
    spec:
      containers:
      - name: hello
        image: hashicorp/http-echo:1.0
        args: ["-text=Hello from v1"]
        ports:
        - containerPort: 5678
EOF
```

## Step 7: Deploy

**Option A: Command line**

```bash
kubectl apply -f deployment.yaml

kubectl get pods
```

**Option B: Dashboard**

1. Run `cat deployment.yaml` and copy the output.
2. Open the Dashboard and click the + icon (top right).
3. Choose Create from input and paste the YAML.
4. Click Upload.
5. Click Pods in the left menu. You should see 3 pods turn green (Running).

## Step 8: Self-Healing Test

A Deployment continuously reconciles actual state with desired state. If a pod dies, it creates a replacement.

```bash
kubectl get pods

kubectl delete pod <pod-name>      # e.g. hello-app-6d8f7c9b5-abcde

kubectl get pods
```

A new pod appears within seconds, so the count stays at 3.

## Step 9: Expose the App with a Service

```bash
cat > service.yaml << 'EOF'
apiVersion: v1
kind: Service
metadata:
  name: hello-service
spec:
  type: NodePort
  selector:
    app: hello
  ports:
  - port: 80
    targetPort: 5678
EOF

kubectl apply -f service.yaml

kubectl get services

minikube service hello-service --url  # prints something like http://192.168.49.2:31234. Leave it running.
```

## Step 10: Watch Traffic Live (Tab 3)

```bash
URL=http://(minikubeip):(kubectl get svc hello-service -o jsonpath='{.spec.ports[0].nodePort}')
echo $URL
while true; do curl -s $URL; sleep 1; done
```

You should see `Hello from v1` repeating.

## Step 11: Rolling Update to v2 (Tab 4)

A rolling update replaces pods gradually, so the app stays available with zero downtime.

```bash
cd /opt/k8s-project

sed -i 's/Hello from v1/Hello from v2/' deployment.yaml

kubectl apply -f deployment.yaml  # The output switches from v1 to v2 without any failed requests.

kubectl rollout status deployment/hello-app

kubectl rollout history deployment/hello-app
```

## Step 12: Rollback

```bash
kubectl rollout undo deployment/hello-app

kubectl rollout status deployment/hello-app
```

Tab 3 goes back to `Hello from v1`.

**Note:** `rollout undo` reverts the cluster, but `deployment.yaml` on disk still says v2.

## Step 13: Clean Up

```bash
cd /opt/k8s-project

kubectl delete -f service.yaml

kubectl delete -f deployment.yaml

minikube stop

minikube delete
```

## Troubleshooting Notes

- **Do not run as root.** Minikube with the Docker driver fails as root, so `sudo su` is not used.
- **File ownership.** Files are created with `cat >` instead of `sudo tee`, so they stay owned by your user and `sed -i` works in Step 11.
- **Service name.** The Service is `hello-service`, so use that name in `kubectl get svc`.
- **Project path.** Always use `/opt/k8s-project`, not `~/k8s-project`.
- **Security.** Keep port 8001 restricted to your IP.
