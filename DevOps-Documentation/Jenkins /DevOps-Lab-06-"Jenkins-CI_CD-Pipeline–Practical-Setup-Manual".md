
# Jenkins CI/CD Pipeline – Practical Setup Manual

## 1. Connect to the Jenkins Server

Connect to the Jenkins EC2 instance from the local machine:

```bash
sudo ssh -i "/path/to/key.pem" ubuntu@<pub-ip>
```

## 2. Update Ubuntu and Install Java 21

Update the Ubuntu packages and install Java 21:

```bash
sudo apt update && sudo apt upgrade
sudo apt install fontconfig openjdk-21-jre -y
```

## 3. Check Java and Add Jenkins Repository Key

Check the installed Java version:

```bash
java --version
```

The Jenkins repository signing key was updated for current Jenkins releases, so use the 2026 key rather than older `jenkins.io-2023.key` instructions.

Create the keyrings directory:

```bash
sudo mkdir -p /etc/apt/keyrings
```

Download the Jenkins repository signing key:

```bash
sudo wget -O /etc/apt/keyrings/jenkins-keyring.asc \
https://pkg.jenkins.io/debian-stable/jenkins.io-2026.key
```

## 4. Add Jenkins LTS Repository and Install Jenkins

Add the Jenkins LTS repository:

```bash
echo "deb [signed-by=/etc/apt/keyrings/jenkins-keyring.asc] https://pkg.jenkins.io/debian-stable binary/" | \
sudo tee /etc/apt/sources.list.d/jenkins.list > /dev/null
```

Update the package list and install Jenkins:

```bash
sudo apt update && sudo apt install jenkins -y
```

## 5. Check Jenkins Status and Enable at Boot

Check Jenkins service status:

```bash
sudo systemctl status jenkins
```

Start Jenkins:

```bash
sudo systemctl start jenkins
```

Enable Jenkins at boot:

```bash
sudo systemctl enable jenkins
```

## 6. Check Port 8080

Verify that Jenkins is listening on port 8080:

```bash
sudo ss -tlnp | grep 8080
```

## 7. Open and Configure Jenkins

Find the Jenkins server's EC2 public IP address and paste it into a browser URL along with port number `8080`.

```text
http://YOUR-PUBLIC-IP:8080
```

Use the following command to retrieve the initial administrator password:

```bash
sudo cat /var/lib/jenkins/secrets/initialAdminPassword
```

Enter the password in Jenkins.

Configure Jenkins:

1. Create a username and password for the administrator account.
2. Install Suggested Plugins.

### Configure Build Executor Status

Navigate to:

`Build Executor Status → Configure Monitor → Free Temp space → Free Space threshold`

Change the threshold from `1GiB` to `250MiB`.

Save the settings.

### Install SSH Agent Plugin

Navigate to:

`Plugins → Available Plugins`

Search for `ssh-agent` and install it.

Tick the restart option.

After Jenkins restarts, sign in using the administrator username and password.

## 8. Configure Jenkins Credentials

Navigate to:

`Homepage → Settings → Credentials → System → Global → Add Credentials`

### Add SSH Username with Private Key

Select the credential type:

`SSH Username with Private Key`

Configure the following:

- Scope: Global
- Username: Ubuntu
- Private Key: Enter directly
- Paste the contents of the webserver's `key_pair.pem` file into the box.

**Note:** Use the webserver's key pair, not the Jenkins server's key pair.

Click Create.

### Add GitHub Username and Password

Select the credential type:

`Username with password`

Configure the following:

- Scope: Global
- Username: GitHub username
- Password: Valid GitHub PAT token generated from GitHub.

Click Create.

## 9. Create a Jenkins Pipeline

Navigate back to the Jenkins homepage.

1. Click `+ New Item`.
2. Item Name: `python-pipeline`.
3. Select item type: `Pipeline`.
4. Click OK.

### Configure Pipeline

Navigate to:

`Configure → Pipeline`

Set the following:

- Definition: Pipeline script from SCM
- SCM: Git
- Repository URL: Application GitHub repository URL
- Credentials: Select the corresponding GitHub credential.

Click Save.

## 10. Install Docker on the Webserver

On the webserver, connect through SSH from the local machine.

Update Ubuntu and install Docker:

```bash
sudo apt update && sudo apt upgrade
sudo apt install -y docker.io
```

Check the Docker version and enable the Docker service:

```bash
docker --version
sudo systemctl enable --now docker
```

## 11. Install Docker on the Jenkins Server

On the Jenkins server, execute:

```bash
sudo apt update
sudo apt install -y docker.io
```

Add the Jenkins user to the Docker group:

```bash
sudo usermod -aG docker jenkins
```

Restart Jenkins:

```bash
sudo systemctl restart jenkins
```

Verify Docker access as the Jenkins user:

```bash
sudo -u jenkins docker ps
```

## 12. Run the Jenkins Pipeline

Navigate to:

`Jenkins → python-pipeline → Build Now`

Verify that the build completes successfully.

Paste the webserver's public IP address along with port number `5000` into the browser to view the application output.

## 13. Configure GitHub Webhook and Jenkins Pipeline Trigger

### Configure Jenkins Trigger

Navigate to:

`Jenkins → python-pipeline → Configure → Triggers`

Enable:

`GitHub hook trigger for GITScm polling`

Ensure the pipeline configuration is:

- Definition: Pipeline script from SCM
- SCM: Git

Click Save.

### Configure GitHub Webhook

Navigate to:

`GitHub → Application Repository → Repository Settings → Webhooks → Add Webhook`

Configure the webhook:

- Payload URL: `http://PUBLIC-IP-OF-WEB-SERVER:8080/github-webhook/`
- Content type: `application/json`
- Event: Just the push event.
- Active: Enabled.

Click Add webhook.

## 14. Test the GitHub Webhook and Pipeline Trigger

Edit the application output in both `app.py` and `test_app.py`.

Verify the changes by refreshing the webserver's public IP page in the browser.

Navigate to:

`Jenkins → python-pipeline → Build Now`

Verify that the build completes successfully.****
