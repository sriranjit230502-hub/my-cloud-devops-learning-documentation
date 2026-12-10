
# Puppet Server-Agent Setup with Nginx Configuration

## Step 1: Main Server (Puppet Server)

**Server capacity:** 4 CPU and 8 GB RAM.

#### Install Puppet Server:

```bash
sudo apt update

sudo apt install puppetserver -y

puppetserver --version

sudo systemctl enable --now puppetserver

sudo systemctl status puppetserver

hostname -I
```

<img width="1920" height="1080" alt="Puppet-A-01" src="https://github.com/user-attachments/assets/c5b6452b-ec10-4a85-b297-6c8d5be69949" />

<img width="952" height="957" alt="Puppet-A-02" src="https://github.com/user-attachments/assets/21fc780f-728b-4f09-b600-18248fd95b79" />

#### Configure the hosts file:

```bash
sudo nano /etc/hosts

getent hosts puppet

ping -c 2 puppet
```

- Check the Certificate Authority:

```bash
sudo puppetserver ca list --all
```

<img width="952" height="957" alt="Puppet-A-03" src="https://github.com/user-attachments/assets/1fb04b86-4804-45c2-842d-4dc31d8fc977" />

## Step 2: Agent 1 & 2 Servers

#### Install Puppet Agent:

```bash
sudo apt update

sudo apt install puppet-agent -y

puppet --version
```
<img width="952" height="957" alt="Puppet-B-01" src="https://github.com/user-attachments/assets/00d543aa-82ae-4d3c-b8f8-3bf0704897ea" />

#### Configure Puppet:

```bash
sudo nano /etc/puppet/puppet.conf

sudo systemctl enable --now puppet

sudo systemctl status puppet
```
<img width="952" height="957" alt="Puppet-B-02" src="https://github.com/user-attachments/assets/d683c0bc-dd49-4699-8e00-55cb233e41f9" />

#### Configure the hosts file:

```bash
sudo nano /etc/hosts

getent hosts puppet

ping -c 2 puppet
```

- Run the Puppet Agent:

```bash
sudo /usr/bin/puppet agent --test

sudo puppet agent --test
```
<img width="936" height="877" alt="Puppet-B-03" src="https://github.com/user-attachments/assets/c7a304e6-8610-4a51-a7e1-50b70d6e4221" />

## Step 3: Sign Agent Certificates (Puppet Server)

- From the main Puppet Server, list the certificate requests:

```bash
sudo puppetserver ca list
```

- Sign the Agent 1 certificate:

```bash
sudo puppetserver ca sign --certname ip-34-0-3-118.ap-south-2.compute.internal
```
<img width="939" height="182" alt="Puppet-B-04" src="https://github.com/user-attachments/assets/42b18d6d-4699-4d02-bed5-1d1aea8a4fad" />

#### Check the Puppet Server configuration:

```bash
sudo puppet config print server
```

#### Run the Puppet Agent:

```bash
sudo puppet agent --test
```
<img width="939" height="488" alt="Puppet-B-05" src="https://github.com/user-attachments/assets/ea3cc834-5807-4dcd-9700-3d7b7cb5538e" />

> Repeat the same process for `puppet-agent-23`.

<img width="935" height="594" alt="Puppet-C-01" src="https://github.com/user-attachments/assets/9c23e46f-fcbe-4d86-8c8b-279f51335690" />

<img width="932" height="207" alt="Puppet-C-02" src="https://github.com/user-attachments/assets/da8742df-cd52-41c5-81bf-50e60a780e60" />

<img width="932" height="504" alt="Puppet-C-03" src="https://github.com/user-attachments/assets/50360b65-e7ad-4919-9ee1-adb7b52b9f0d" />

## Step 4: Create the Puppet Manifest (Main Server)

#### Create the production manifests directory:

```bash
sudo mkdir -p /etc/puppet/code/environments/production/manifests

ls -R /etc/puppet/code
```

#### Create the `site.pp` manifest:

```bash
sudo nano /etc/puppet/code/environments/production/manifests/site.pp
```

#### Add the following configuration:

```puppet
package { 'nginx':
  ensure => installed,
}

service { 'nginx':
  ensure => running,
  enable => true,
}

file { '/var/www/html/index.html':
  ensure  => file,
  content => "<h1>Hello from Puppet</h1>\n",
}
```

#### Validate the manifest:

```bash
sudo puppet parser validate /etc/puppet/code/environments/production/manifests/site.pp
```

- Check the Puppet configuration paths:

```bash
sudo puppet config print codedir

sudo puppet config print environmentpath
```
<img width="952" height="957" alt="Puppet-D-01" src="https://github.com/user-attachments/assets/858aed9d-4a8d-4e02-b375-f4a3fd3faa33" />

## Step 5: Final Output Validation (Agent 1 & 2)

#### Execute the following command on both agents:

```bash
sudo puppet agent --test
```

<img width="952" height="363" alt="Puppet-D-03" src="https://github.com/user-attachments/assets/6176c68c-6310-4e5f-a9bb-ac9393dfa946" />

<img width="952" height="360" alt="Puppet-D-02" src="https://github.com/user-attachments/assets/d70a9a81-ccfe-42a5-95d9-c7d511e2f4dc" />

***

<img width="968" height="963" alt="Puppet-E-01" src="https://github.com/user-attachments/assets/bcf3afc0-44a2-477d-b7dd-d8132ff22cad" />

***
