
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
<img width="1920" height="1080" alt="Jenkins-01" src="https://github.com/user-attachments/assets/63d3d141-4d75-49ee-926e-755bf57f1740" />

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
<img width="952" height="960" alt="Jenkins-02" src="https://github.com/user-attachments/assets/4b1f311d-8acf-4887-a695-161b6eace834" />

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
<img width="937" height="638" alt="Jenkins-03" src="https://github.com/user-attachments/assets/0aa60b60-c9d8-4d62-8ecc-77340d83259a" />

## 7. Open and Configure Jenkins

Find the Jenkins server's EC2 public IP address and paste it into a browser URL along with port number `8080`.

```text
http://YOUR-PUBLIC-IP:8080
```
<img width="968" height="963" alt="Jenkins-04" src="https://github.com/user-attachments/assets/46df6cbb-f930-4e0d-a83f-45d9882cdd0c" />

Use the following command to retrieve the initial administrator password:

```bash
sudo cat /var/lib/jenkins/secrets/initialAdminPassword
```
<img width="937" height="141" alt="Jenkins-05" src="https://github.com/user-attachments/assets/0ee29a1b-de26-418b-9a8c-719f7b8a1630" />

<img width="965" height="962" alt="Jenkins-06" src="https://github.com/user-attachments/assets/f35ef31f-0453-4754-9b31-907f770584a4" />

Enter the password in Jenkins.

Configure Jenkins:

1. Create a username and password for the administrator account.
2. Install Suggested Plugins.
<img width="965" height="962" alt="Jenkins-07" src="https://github.com/user-attachments/assets/54547b7e-55ff-45d9-be8e-542b8fc286db" />

### Configure Build Executor Status

Navigate to:

`Build Executor Status → Configure Monitor → Free Temp space → Free Space threshold`

Change the threshold from `1GiB` to `250MiB`.

Save the settings.

<img width="961" height="404" alt="Jenkins-08" src="https://github.com/user-attachments/assets/62755069-8ad7-462f-8e29-ff0f5ac53d1c" />

<img width="961" height="419" alt="Jenkins-09" src="https://github.com/user-attachments/assets/1cb34f67-a0b6-4a60-8443-29cd42c98724" />

<img width="965" height="962" alt="Jenkins-10" src="https://github.com/user-attachments/assets/1eafcb3c-58b3-40a1-984c-4076329065c8" />

<img width="965" height="962" alt="Jenkins-11" src="https://github.com/user-attachments/assets/d8680a07-812f-42c4-b53e-2e3f42651b50" />

### Install SSH Agent Plugin

Navigate to:

`Plugins → Available Plugins`

Search for `ssh-agent` and install it.

Tick the restart option.

After Jenkins restarts, sign in using the administrator username and password.

<img width="966" height="428" alt="Jenkins-12" src="https://github.com/user-attachments/assets/017d6f8f-df4b-4d2c-811a-c3571e521ca3" />

<img width="965" height="962" alt="Jenkins-13" src="https://github.com/user-attachments/assets/eeabe5b1-534b-4b92-b64b-196baadb68a9" />

<img width="965" height="962" alt="Jenkins-14" src="https://github.com/user-attachments/assets/49fb95a3-0932-42e8-ac40-9827eabef558" />

<img width="965" height="962" alt="Jenkins-15" src="https://github.com/user-attachments/assets/f4caac07-0081-463d-84e2-bbfab8d3df0c" />

<img width="965" height="962" alt="Jenkins-16" src="https://github.com/user-attachments/assets/16c1586c-d9d0-494c-bd8c-702ac31475e8" />

## 8. Configure Jenkins Credentials

Navigate to:

`Homepage → Settings → Credentials → System → Global → Add Credentials`



<img width="965" height="962" alt="Jenkins-17" src="https://github.com/user-attachments/assets/5dc3efc7-9beb-4255-bacc-f28657b107b9" />

<img width="961" height="575" alt="Jenkins-18" src="https://github.com/user-attachments/assets/914760f9-32f4-48ed-90b0-a7df59eb7fb9" />

<img width="957" height="318" alt="Jenkins-19" src="https://github.com/user-attachments/assets/d6b23649-b01f-4956-9a8a-c72cf60ed865" />

<img width="947" height="412" alt="Jenkins-20" src="https://github.com/user-attachments/assets/a165afed-f9a5-4e83-975e-2d227d3b8b2c" />

### Add SSH Username with Private Key

Select the credential type:

`SSH Username with Private Key`

<img width="965" height="962" alt="Jenkins-21" src="https://github.com/user-attachments/assets/5c9aa332-a3c3-4842-9b74-e30146866906" />

Configure the following:

- Scope: Global
- Username: Ubuntu
- Private Key: Enter directly
- Paste the contents of the webserver's `key_pair.pem` file into the box.

**Note:** Use the webserver's key pair, not the Jenkins server's key pair.

Click Create.

<img width="965" height="962" alt="Jenkins-22" src="https://github.com/user-attachments/assets/c6f6f389-215c-4192-a0da-c4d00ab71272" />

### Add GitHub Username and Password

Select the credential type:

`Username with password`

<img width="965" height="962" alt="Jenkins-23" src="https://github.com/user-attachments/assets/d7014d34-89f4-4302-a22b-0665641c60a6" />

Configure the following:

- Scope: Global
- Username: GitHub username
- Password: Valid GitHub PAT token generated from GitHub.

Click Create.

<img width="965" height="962" alt="Jenkins-24" src="https://github.com/user-attachments/assets/192fd1c2-9399-431e-9bad-c2d666812ba8" />

## 9. Create a Jenkins Pipeline

Navigate back to the Jenkins homepage.

1. Click `+ New Item`.
2. Item Name: `python-pipeline`.
3. Select item type: `Pipeline`.
4. Click OK.

<img width="965" height="962" alt="Jenkins-25" src="https://github.com/user-attachments/assets/3ce2bb60-8f52-4210-94c5-de553984377e" />

<img width="965" height="962" alt="Jenkins-26" src="https://github.com/user-attachments/assets/148c04a8-9c0a-49c3-8365-7e3124147f24" />

### Configure Pipeline

Navigate to:

`Configure → Pipeline`

Set the following:

- Definition: Pipeline script from SCM
- SCM: Git
- Repository URL: Application GitHub repository URL
- Credentials: Select the corresponding GitHub credential.

Click Save.

<img width="965" height="962" alt="Jenkins-27" src="https://github.com/user-attachments/assets/59daa9cf-b3d3-4317-8136-5baeee6933ab" />

<img width="965" height="962" alt="Jenkins-28" src="https://github.com/user-attachments/assets/4f36ea42-7563-4bae-82a7-445c5e11c976" />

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
<img width="950" height="960" alt="Jenklns-29" src="https://github.com/user-attachments/assets/1473b016-cfc5-4f5f-8941-4daddf47c891" />

<img width="950" height="460" alt="Jenkins-31" src="https://github.com/user-attachments/assets/662e2f28-6fbf-4210-acac-01f1174921c3" />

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
<img width="950" height="624" alt="Jenkins-30" src="https://github.com/user-attachments/assets/20ecbe0a-8054-48e1-9e3f-d5666ff6d8ad" />

## 12. Run the Jenkins Pipeline

Navigate to:

`Jenkins → python-pipeline → Build Now`

Verify that the build completes successfully.

<img width="965" height="962" alt="Jenkins-32" src="https://github.com/user-attachments/assets/e34ebb58-43c6-4495-a8ee-71afdbff22d4" />

<img width="965" height="962" alt="Jenkins-33" src="https://github.com/user-attachments/assets/ea94d8cb-30c1-4b64-bf68-2e365450ad3c" />

Paste the webserver's public IP address along with port number `5000` into the browser to view the application output.

<img width="965" height="962" alt="Jenkins-34" src="https://github.com/user-attachments/assets/71b5ada3-b0bc-4736-a64c-4b0d4e7b8902" />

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

<img width="965" height="962" alt="Jenkins-35" src="https://github.com/user-attachments/assets/1dc41624-ba8d-4240-a087-9964641977fb" />

### Configure GitHub Webhook

Navigate to:

`GitHub → Application Repository → Repository Settings → Webhooks → Add Webhook`

<img width="968" height="971" alt="Jenkins-36" src="https://github.com/user-attachments/assets/c23a9a29-2af2-478e-b04c-b8b9779563cc" />

<img width="968" height="971" alt="Jenkins-37" src="https://github.com/user-attachments/assets/4a704d6c-4f48-4cf4-a024-3ada0aad8cdd" />

Configure the webhook:

- Payload URL: `http://PUBLIC-IP-OF-WEB-SERVER:8080/github-webhook/`
- Content type: `application/json`
- Event: Just the push event.
- Active: Enabled.

Click Add webhook.

<img width="968" height="971" alt="Jenkins-38" src="https://github.com/user-attachments/assets/03ccedbd-9164-4dc9-aafa-42bbd8ec34c3" />

## 14. Test the GitHub Webhook and Pipeline Trigger

Edit the application output in both `app.py` and `test_app.py`.

<img width="968" height="971" alt="Jenkins-39" src="https://github.com/user-attachments/assets/cd6fca95-bdcf-466c-87d3-d1b2b7103660" />

<img width="968" height="971" alt="Jenkins-40" src="https://github.com/user-attachments/assets/b3e3ca3a-8890-4700-bb99-f51cb11663b7" />

<img width="968" height="971" alt="Jenkins-41" src="https://github.com/user-attachments/assets/e31ee056-4c42-4458-8494-1f13b693f53b" />

Verify the changes by refreshing the webserver's public IP page in the browser.

<img width="956" height="962" alt="Jenkins-42" src="https://github.com/user-attachments/assets/be6c3657-bc4a-4d81-a7ff-cb16e58a4daf" />

Navigate to:

`Jenkins → python-pipeline → Build Now`

Verify that the build completes successfully.

<img width="956" height="962" alt="Jenkins-43" src="https://github.com/user-attachments/assets/67c7d7e5-93d4-4408-9a6e-0ea0f80346b4" />

