
# Docker - Build and Run a Containerized Flask Application

## Step 1: Configure Docker User Permissions

### Navigate to `/opt`.

```bash
cd /opt
```

### Add the current user to the Docker group.

```bash
sudo usermod -aG docker $USER
```

### Apply the group changes to the current terminal session.

```bash
newgrp docker
```
<img width="979" height="158" alt="Docker_01" src="https://github.com/user-attachments/assets/bcd78be8-2b32-42b7-9251-f492e993c0dc" />


### Verify the group membership.

```bash
groups
```
> Membership in the Docker group grants privileges equivalent to root access on the host. Only trusted users should be added to this group.

## Step 2: Create the Application Directory

### Create the application directory.

```bash
sudo mkdir -p /opt/sample-docker-app
```

### Change ownership of the directory to the current user.

```bash
sudo chown -R $USER:$USER /opt/sample-docker-app
```

### Navigate into the application directory.

```bash
cd /opt/sample-docker-app
```
<img width="983" height="166" alt="Docker_02" src="https://github.com/user-attachments/assets/0fd4e195-7e29-4548-91fa-ce6168fb4966" />


## Step 3: Create the Flask Application

### Create the Python application file.

```bash
touch app.py
```

#### Add the following code to [app.py](app.py).

```python
from flask import Flask

app = Flask(__name__)

@app.route("/")
def home():
    return "Hello from Docker!"

@app.route("/health")
def health():
    return {"status": "healthy"}, 200

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=8080)
```
<img width="979" height="341" alt="Docker_03" src="https://github.com/user-attachments/assets/1e01c2a6-49a7-4109-86c3-bc04dd33da3d" />


## Step 4: Create the Requirements File

### Create [requirements.txt](requirements.txt).

```bash
touch requirements.txt
```

#### Add the Flask dependency.

```text
flask==3.1.2
```

<img width="979" height="79" alt="Docker_04" src="https://github.com/user-attachments/assets/28e68e65-ba7c-4a90-9bd9-6159251d4c44" />


## Step 5: Create the Dockerfile

### Create a file named [Dockerfile](Dockerfile).

```bash
touch Dockerfile
```

#### Add the following instructions.

```dockerfile
FROM python:3.13-slim

WORKDIR /app

COPY requirements.txt .

RUN pip install --no-cache-dir -r requirements.txt

COPY app.py .

EXPOSE 8080

CMD ["python", "app.py"]
```

<img width="980" height="320" alt="Docker_05" src="https://github.com/user-attachments/assets/25327906-fa0d-4243-a5f7-0c42e47048ab" />


## Step 6: Build the Docker Image

### Build the Docker image using the Dockerfile.

```bash
docker build -t sample-docker-app .
```
<img width="981" height="645" alt="Docker_06" src="https://github.com/user-attachments/assets/6dd181e7-a6a3-43ff-ad2d-4c779acb66e0" />


### List the available Docker images.

```bash
docker images
```
<img width="979" height="81" alt="Docker_07" src="https://github.com/user-attachments/assets/febe69bf-8a9a-48e2-9b50-1b1c918933f0" />


## Step 7: Run the Docker Container

### Run the container in detached mode.

```bash
docker run -d --name sample-app -p 8080:8080 sample-docker-app
```

### Command breakdown:

- `-d`: Runs the container in the background.
- `--name sample-app`: Assigns a readable container name.
- `-p 8080:8080`: Maps host port `8080` to container port `8080`.
- `sample-docker-app`: Specifies the image to run.

<img width="979" height="61" alt="Docker_08" src="https://github.com/user-attachments/assets/beeaeb19-9a88-4a8e-8657-a60084b34ade" />


## Step 8: Verify the Container

### List running containers.

```bash
docker ps
```

### List all containers, including stopped containers.

```bash
docker ps -a
```
<img width="979" height="201" alt="Docker_09" src="https://github.com/user-attachments/assets/58d5470d-4c75-4c1c-90c1-5b7b514dbfb9" />


## Step 9: Verify the application


```bash
curl http://localhost:8080
```

#### Expected output:

```bash
Hello from Docker!
```
<img width="979" height="43" alt="Docker_10" src="https://github.com/user-attachments/assets/01490e0b-7514-4a88-9bd0-d72b6ebf9d2f" />

<img width="789" height="171" alt="Docker_15" src="https://github.com/user-attachments/assets/8658c009-9160-469e-a54b-ce5a4eaa50b2" />



### Check the health endpoint:

```bash
curl http://localhost:8080/health
```

#### Expected output:

```json
{"status":"healthy"}
```
<img width="983" height="61" alt="Docker_11" src="https://github.com/user-attachments/assets/d18c6fc5-ffe9-4b99-8c9e-93372879b91c" />


## Step 10: Stop the container


```bash
docker stop sample-app
```

### Verify the Application

```bash
curl http://localhost:8080
```
#### Expected Outcome

```bash
connection failure
```

## Step 11: Start the container

```bash
docker start sample-app
```

### Verify the Application

```bash
curl http://localhost:8080
```

#### Expected output:

```bash
Hello from Docker!
```

### Stop the container

```bash
docker stop sample-app
```

<img width="981" height="180" alt="Docker_12" src="https://github.com/user-attachments/assets/3a40c52c-1823-46da-8843-8aa52be4fc04" />

## Step 12: Remove the container

```bash
docker rm sample-app
```

## Step 13: Remove the Docker image

```bash
docker rmi sample-docker-app
```

<img width="983" height="102" alt="Docker_13" src="https://github.com/user-attachments/assets/eb73d5c7-5a30-4c1e-8616-26bf7e760144" />

## Step 14: Verify cleanup


```bash
docker ps -a
docker images
```

<img width="978" height="133" alt="Docker_14" src="https://github.com/user-attachments/assets/3561ac1a-d0d5-4a82-9187-18671e9eba91" />
