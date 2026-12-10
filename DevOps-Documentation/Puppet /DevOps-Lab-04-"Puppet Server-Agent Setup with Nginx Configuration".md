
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

## Step 2: Agent 1 & 2 Servers

#### Install Puppet Agent:

```bash
sudo apt update

sudo apt install puppet-agent -y

puppet --version
```

#### Configure Puppet:

```bash
sudo nano /etc/puppet/puppet.conf

sudo systemctl enable --now puppet

sudo systemctl status puppet
```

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

## Step 3: Sign Agent Certificates (Puppet Server)

- From the main Puppet Server, list the certificate requests:

```bash
sudo puppetserver ca list
```

- Sign the Agent 1 certificate:

```bash
sudo puppetserver ca sign --certname ip-34-0-3-118.ap-south-2.compute.internal
```

#### Check the Puppet Server configuration:

```bash
sudo puppet config print server
```

#### Run the Puppet Agent:

```bash
sudo puppet agent --test
```

> Repeat the same process for `puppet-agent-23`.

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

## Step 5: Final Output Validation (Agent 1 & 2)

#### Execute the following command on both agents:

```bash
sudo puppet agent --test
```
