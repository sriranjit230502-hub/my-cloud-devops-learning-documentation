# Kubernetes on EC2 with Minikube: Deploy, Self-Heal, Expose, Update, Roll Back

A hands-on lab that runs a single-node Kubernetes cluster (Minikube) on an Ubuntu EC2 instance. I have deployed an app, watched Kubernetes heal itself, exposed the app with a Service, performed a rolling update, and a rollback.

## Prerequisites

- An Ubuntu EC2 instance (at least 2 vCPU and 4 GB RAM recommended).
- Log in as a normal user such as `ubuntu`, not root. Minikube's Docker driver refuses to run as root.

<img width="858" height="327" alt="K8s-01" src="https://github.com/user-attachments/assets/5f6dbd2b-98c9-49eb-a16d-bb0b369611e8" />

## Step 1: Install Tools

Install the utilities:

```bash
sudo apt-get update -y && sudo apt-get install -y zip unzip tree curl wget
```

<img width="984" height="315" alt="K8s-02" src="https://github.com/user-attachments/assets/95b9f59a-7a12-4093-a476-816545ccd777" />

Create the project directory:

```bash
sudo mkdir -p /opt/k8s-project

sudo chown $USER:$USER /opt/k8s-project

cd /opt/k8s-project
```

## Step 2: Install Docker

Docker is the container runtime that Minikube uses to build its node.

<img width="983" height="475" alt="K8s-03" src="https://github.com/user-attachments/assets/f0c48e12-863b-40aa-a5e4-6156057aaa5e" />

```bash
sudo apt-get update && sudo apt-get install -y docker.io

sudo usermod -aG docker $USER  # usermod -aG docker lets your user run Docker without sudo.

newgrp docker   # newgrp docker applies the new group in the current shell

docker run hello-world
```

<img width="973" height="393" alt="K8s-04" src="https://github.com/user-attachments/assets/1a0075c4-e61a-41b3-b641-e027d0040ec4" />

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

<img width="984" height="904" alt="K8s-05" src="https://github.com/user-attachments/assets/127f72c3-c2eb-43a9-a91b-6ea41e93b0cf" />

## Step 5: Access the Kubernetes Dashboard

**Tab 1: Start the dashboard.**

```bash
minikube dashboard --url

kubectl proxy --address=0.0.0.0 --port=8001 --accept-hosts='.*'
```

<img width="981" height="356" alt="K8s-06" src="https://github.com/user-attachments/assets/08fe7b60-cc84-4119-a2c5-7a74198cbd69" />

<img width="830" height="86" alt="K8s-07" src="https://github.com/user-attachments/assets/dfa21010-c79a-4ce2-898a-17062f34d676" />

**Open port 8001 in AWS:**

1. AWS Console → EC2 → Instances → select your instance.
2. Security tab → click the Security Group.
3. Edit inbound rules → Add rule.
4. Type: Custom TCP, Port: 8001, Source: My IP.
5. Save.
<img width="875" height="779" alt="K8s-08" src="https://github.com/user-attachments/assets/7933852c-1fd4-4ebc-8a9f-2844c279c9f6" />

Browse to:

```text
http://<EC2-PUBLIC-IP>:8001/api/v1/namespaces/kubernetes-dashboard/services/http:kubernetes-dashboard:/proxy/
```

> ⚠️ **Warning:** Keep the source as My IP. Never use `0.0.0.0/0` here, because the dashboard gives full cluster control.

<img width="1920" height="1050" alt="K8s-09" src="https://github.com/user-attachments/assets/85d5c33b-bfe1-41b5-8a00-e7c6ef777c30" />

## Step 6: Create the [Deployment](deployment.yaml) Manifest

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

<img width="855" height="529" alt="K8s-10" src="https://github.com/user-attachments/assets/a19cc709-354e-4419-9b31-9bbd88825208" />

## Step 7: Deploy

**Option A: Command line**

<img width="978" height="218" alt="K8s-11" src="https://github.com/user-attachments/assets/fa9beaa2-8089-4e93-a1a9-a7156d9054d9" />

```bash
kubectl apply -f deployment.yaml

kubectl get pods
```

<img width="695" height="146" alt="K8s-12" src="https://github.com/user-attachments/assets/14b4868b-2ee5-4e4e-92bb-96f81e8dbf93" />

**Option B: Dashboard**

1. Run `cat deployment.yaml` and copy the output.
2. Open the Dashboard and click the + icon (top right).
3. Choose Create from input and paste the YAML.
4. Click Upload.
5. Click Pods in the left menu. You should see 3 pods turn green (Running).

<img width="1340" height="897" alt="K8s-13" src="https://github.com/user-attachments/assets/7170446f-9719-4338-ae2a-a8743b2c20dd" />

<img width="1174" height="808" alt="K8s-14" src="https://github.com/user-attachments/assets/646b8306-6bb6-4935-90ca-314a6d0a937e" />

<img width="1182" height="903" alt="K8s-15" src="https://github.com/user-attachments/assets/7e9649b0-4bae-48c9-8348-4c43c530796d" />

<img width="1158" height="610" alt="K8s-16" src="https://github.com/user-attachments/assets/a6a35368-7bf2-4cc2-96fd-2086ec075f43" />

## Step 8: Self-Healing Test

A Deployment continuously reconciles actual state with desired state. If a pod dies, it creates a replacement.

```bash
kubectl get pods

kubectl delete pod <pod-name>      # e.g. hello-app-6d8f7c9b5-abcde

kubectl get pods
```

<img width="656" height="241" alt="K8s-17" src="https://github.com/user-attachments/assets/48e5d2a7-1b54-4d83-be9e-65d652e6f2b1" />

A new pod appears within seconds, so the count stays at 3.

## Step 9: Expose the App with a [Service](service.yaml)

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

<img width="912" height="592" alt="K8s-18" src="https://github.com/user-attachments/assets/f6afacad-55c0-4167-b3d0-a340a9879a61" />

## Step 10: Watch Traffic Live (Tab 3)

```bash
URL=http://(minikubeip):(kubectl get svc hello-service -o jsonpath='{.spec.ports[0].nodePort}')
echo $URL
while true; do curl -s $URL; sleep 1; done
```

<img width="912" height="657" alt="K8s-19" src="https://github.com/user-attachments/assets/967fea97-ed80-4911-8622-92e8ecb0ca25" />

You should see `Hello from v1` repeating.

## Step 11: Rolling Update to v2 (Tab 4)

A rolling update replaces pods gradually, so the app stays available with zero downtime.

<img width="908" height="186" alt="K8s-20" src="https://github.com/user-attachments/assets/17a8d562-ba3a-4535-af2e-9dbc741dc3c1" />

<img width="930" height="969" alt="K8s-21" src="https://github.com/user-attachments/assets/bb5ebcd5-276f-4787-aea5-0ec874c6f939" />

```bash
cd /opt/k8s-project

sed -i 's/Hello from v1/Hello from v2/' deployment.yaml

kubectl apply -f deployment.yaml  # The output switches from v1 to v2 without any failed requests.

kubectl rollout status deployment/hello-app

kubectl rollout history deployment/hello-app
```

<img width="782" height="176" alt="K8s-22" src="https://github.com/user-attachments/assets/51033920-e592-41cb-89e1-c3f022a0e638" />

## Step 12: Rollback

```bash
kubectl rollout undo deployment/hello-app

kubectl rollout status deployment/hello-app
```
<img width="778" height="105" alt="K8s-23" src="https://github.com/user-attachments/assets/7b61dc97-2181-4415-b17a-15d29e7aa40f" />

<img width="930" height="969" alt="K8s-24" src="https://github.com/user-attachments/assets/ce30bfcb-9ecd-46cb-9767-893543ba14e2" />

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

<img width="722" height="308" alt="K8s-25" src="https://github.com/user-attachments/assets/434a81f6-f3ad-412a-953a-379899bc516e" />

<img width="886" height="968" alt="K8s-26" src="https://github.com/user-attachments/assets/3aeccb5b-44d4-4f4c-b4fa-226cb3328320" />


## Troubleshooting Notes

- **Do not run as root.** Minikube with the Docker driver fails as root, so `sudo su` is not used.
- **File ownership.** Files are created with `cat >` instead of `sudo tee`, so they stay owned by your user and `sed -i` works in Step 11.
- **Service name.** The Service is `hello-service`, so use that name after `kubectl get`.
- **Project path.** Always use `/opt/k8s-project`, not `~/k8s-project` in ubuntu instances.
- **Security.** Keep port 8001 restricted to "My IP".
