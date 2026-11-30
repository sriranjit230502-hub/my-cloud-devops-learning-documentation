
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

### Verify the group membership.

```bash
groups
```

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

## Step 3: Create the Flask Application

### Create the Python application file.

```bash
touch app.py
```

#### Add the following code to `app.py`.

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

## Step 4: Create the Requirements File

### Create `requirements.txt`.

```bash
touch requirements.txt
```

#### Add the Flask dependency.

```text
flask==3.1.2
```

## Step 5: Create the Dockerfile

### Create a file named `Dockerfile`.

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

## Step 6: Build the Docker Image

### Build the Docker image using the Dockerfile.

```bash
docker build -t sample-docker-app .
```

### List the available Docker images.

```bash
docker images
```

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


## Step 8: Verify the Container

### List running containers.

```bash
docker ps
```

### List all containers, including stopped containers.

```bash
docker ps -a
```

## Step 9: Verify the application


```bash
curl http://localhost:8080
```

#### Expected output:

```bash
Hello from Docker!
```


### Check the health endpoint:

```bash
curl http://localhost:8080/health
```

#### Expected output:

```bash
{"status":"healthy"}
```


## Step 10: Stop the container


```bash
docker stop sample-app
```

### Verify the Applicaion

```bash
curl http://localhost:8080
```
#### Expected Outcome

'nothing'

## Step 11: Start the container

```bash
docker start sample-app
```

### Verify the Applicaion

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

## Step 12: Remove the container

```bash
docker rm sample-app
```

## Step 13: Remove the Docker image

```bash
docker rmi sample-docker-app
```

## Step 14: Verify cleanup


```bash
docker ps -a
docker images
```
