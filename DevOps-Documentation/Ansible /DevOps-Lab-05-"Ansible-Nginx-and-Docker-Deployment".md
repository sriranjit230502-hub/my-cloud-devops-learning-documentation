
# Ansible Nginx and Docker Deployment Lab

## 1. Launch 3 Servers

Launch the following three EC2 instances:

1. Ansible Server 2. Webserver-1 3. Webserver-2

### Server Configuration

- Use the same security group and key pair for all three servers.
- Instance specifications: 2 CPU and 2 GB RAM.
- Storage: 20 GB.
- Assign a public IP address to all three servers.

## 2. Ansible Server Setup

On the Ansible server, execute:

```bash
sudo apt update
sudo apt upgrade -y
sudo apt install tree ansible -y
ansible --version
```
<img width="1917" height="954" alt="Ansible-01" src="https://github.com/user-attachments/assets/a3ad6f41-c7c4-46c3-b368-4a1823444d76" />

<img width="713" height="659" alt="Ansible-02" src="https://github.com/user-attachments/assets/b23db4e2-5eba-4982-9dab-6ae918cb1cb0" />

<img width="935" height="630" alt="Ansible-03" src="https://github.com/user-attachments/assets/c3be4396-8ad6-44c5-abea-470ab99cd851" />

### Generate SSH Key

```bash
cd /opt
ssh-keygen -t ed25519 -f ~/.ssh/ansible_key -N ""
cat ~/.ssh/ansible_key.pub
```

Create the PEM file and set its permissions:

```bash
sudo nano web.pem
sudo chown -R $USER:$USER web.pem && chmod 600 web.pem
```
<img width="945" height="699" alt="Ansible-04" src="https://github.com/user-attachments/assets/5ceb0244-8a03-46d4-a363-2818382a69ea" />

Copy the generated public key to both webservers:

```bash
ssh -i /opt/web.pem ubuntu@65.2.80.196 "echo 'ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIA2Vz4oETPp+BzldBP94n916RHjPP5lcrWoRvQvm5/l/ ubuntu@ip-13-0-17-103' >> ~/.ssh/authorized_keys"
```

```bash
ssh -i /opt/web.pem ubuntu@13.201.190.107 "echo 'ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIA2Vz4oETPp+BzldBP94n916RHjPP5lcrWoRvQvm5/l/ ubuntu@ip-13-0-17-103' >> ~/.ssh/authorized_keys"
```

Verify the authorized keys:

```bash
ssh -i /opt/web.pem ubuntu@65.2.80.196 "cat ~/.ssh/authorized_keys"
ssh -i /opt/web.pem ubuntu@13.201.190.107 "cat ~/.ssh/authorized_keys"
```
<img width="938" height="428" alt="Ansible-05" src="https://github.com/user-attachments/assets/25676443-f63d-4bba-9ea6-4393bc107604" />

<img width="672" height="851" alt="Ansible-06" src="https://github.com/user-attachments/assets/a36d4b92-366a-4697-87fd-1afea02d0491" />

Configure SSH:

```bash
cat >> ~/.ssh/config << 'EOF'
Host 65.2.80.196
User ubuntu
IdentityFile ~/.ssh/ansible_key

Host 13.201.190.107
User ubuntu
IdentityFile ~/.ssh/ansible_key
EOF

chmod 600 ~/.ssh/config
```

Test the SSH connection:

```bash
ssh ubuntu@65.2.80.196
```
<img width="759" height="410" alt="Ansible-07" src="https://github.com/user-attachments/assets/ca29fe82-15fa-494c-9014-69641d425501" />

## 3. Control Machine Setup

Create the project directory structure:

```bash
mkdir -p projects/ansible-nginx-docker-lab/{group_vars,roles/{common,docker,app,nginx}/{tasks,handlers,templates}}

cd projects/ansible-nginx-docker-lab
```
<img width="937" height="440" alt="Ansible-08" src="https://github.com/user-attachments/assets/4ebfcc4d-a0ce-4d8f-bfa8-836bb710e743" />

Create the required files:

```bash
touch ansible.cfg
touch inventory.ini
touch requirements.yml
touch site.yml
touch group_vars/all.yml
touch roles/common/tasks/main.yml
touch roles/docker/tasks/main.yml
touch roles/app/tasks/main.yml
touch roles/nginx/tasks/main.yml
touch roles/nginx/handlers/main.yml
touch roles/nginx/templates/app.conf.j2
```
<img width="937" height="472" alt="Ansible-09" src="https://github.com/user-attachments/assets/b2bfdf19-f756-41e2-a4d8-9e70673d9f28" />

## 4. Create the Configuration Files

### ansible.cfg

`ansible.cfg` is the main configuration file for Ansible. It tells Ansible how to behave when you run commands or execute playbooks.

Without this file, Ansible uses its default settings. By creating `ansible.cfg`, we can customize Ansible for our project.

```ini
[defaults]
inventory = inventory.ini
remote_user = ubuntu
host_key_checking = False
retry_files_enabled = False
roles_path = roles
deprecation_warnings = False

[privilege_escalation]
become = True
become_method = sudo
become_ask_pass = False
```

### inventory.ini

Ansible uses an inventory file to identify the remote servers it needs to manage.

For our Ansible Nginx and Docker project, we have two AWS EC2 instances.

The inventory file tells Ansible:
- Which servers to connect to.
- The IP addresses of the servers.
- The SSH username.
- Which SSH private key to use.
- Which servers belong to a particular group.

```ini
[web]
web1 ansible_host=65.2.80.196 ansible_user=ubuntu ansible_ssh_private_key_file=~/.ssh/ansible_key
web2 ansible_host=13.201.190.107 ansible_user=ubuntu ansible_ssh_private_key_file=~/.ssh/ansible_key

[web:vars]
ansible_python_interpreter=/usr/bin/python3
```

### requirements.yml

```yaml
---
collections:
  - name: community.docker
  - name: community.general
```
<img width="938" height="599" alt="Ansible-10" src="https://github.com/user-attachments/assets/56801770-8c3f-4cf3-96c7-b1c9690ada94" />

### site.yml

```yaml
---
- name: Configure web host with Docker, Nginx and a demo app
  hosts: web
  become: true
  roles:
    - role: common
      tags: [common]
    - role: docker
      tags: [docker]
    - role: app
      tags: [app]
    - role: nginx
      tags: [nginx]
```

## 5. group_vars/all.yml

In Ansible, `group_vars` is a directory used to store variables for groups of servers.

The `all.yml` file contains variables that are available to all servers in the Ansible inventory.

Instead of defining the same variables repeatedly in different playbooks and roles, we can define them in one place.

Create the required directories:

```bash
mkdir -p group_vars host_vars roles/common/tasks roles/docker/tasks roles/app/tasks roles/nginx/tasks roles/nginx/handlers roles/nginx/templates
```

Create the variables file:

```yaml
---
app_name: demo-app
app_image: "nginxdemos/hello:latest"
app_container_port: 8080
app_internal_port: 80
nginx_server_name: "_"
nginx_listen_port: 80
```

Check the variable:

```bash
ansible web -m debug -a "var=app_image"
```
<img width="936" height="757" alt="Ansible-11" src="https://github.com/user-attachments/assets/e1cbe4e3-c140-4f01-acd9-35dd56729496" />

## 6. Common Role

Create `roles/common/tasks/main.yml`:

```yaml
---
- name: Update apt package cache
  ansible.builtin.apt:
    update_cache: true
    cache_valid_time: 3600
  when: ansible_facts['os_family'] == "Debian"

- name: Install base utility packages
  ansible.builtin.apt:
    name:
      - ca-certificates
      - curl
      - gnupg
      - lsb-release
      - python3-pip
    state: present
  when: ansible_facts['os_family'] == "Debian"
```
<img width="930" height="420" alt="Ansible-12" src="https://github.com/user-attachments/assets/31006ce7-60c6-4420-9abe-7c660150f52c" />

## 7. Docker Role

Create `roles/docker/tasks/main.yml`:

```yaml
---
- name: Ensure /etc/apt/keyrings directory exists
  ansible.builtin.file:
    path: /etc/apt/keyrings
    state: directory
    mode: "0755"

- name: Add Docker's official GPG key
  ansible.builtin.get_url:
    url: https://download.docker.com/linux/ubuntu/gpg
    dest: /etc/apt/keyrings/docker.asc
    mode: "0644"
  register: docker_key

- name: Add Docker apt repository
  ansible.builtin.apt_repository:
    repo: >-
      deb [arch={{ 'amd64' if ansible_facts['architecture'] == 'x86_64' else ansible_facts['architecture'] }}
      signed-by=/etc/apt/keyrings/docker.asc]
      https://download.docker.com/linux/ubuntu {{ ansible_facts['distribution_release'] }} stable
    state: present
    filename: docker

- name: Install Docker Engine and CLI tools
  ansible.builtin.apt:
    name:
      - docker-ce
      - docker-ce-cli
      - containerd.io
      - docker-compose-plugin
    state: present
    update_cache: true

- name: Ensure Docker service is running and enabled
  ansible.builtin.service:
    name: docker
    state: started
    enabled: true

- name: Add remote_user to the docker group
  ansible.builtin.user:
    name: "{{ ansible_user }}"
    groups: docker
    append: true

- name: Install Docker SDK for Python
  ansible.builtin.apt:
    name: python3-docker
    state: present
```
<img width="799" height="857" alt="Ansible-13" src="https://github.com/user-attachments/assets/60dc90ef-2353-46f8-bd64-02c86a962eab" />

## 8. Application Role

Create `roles/app/tasks/main.yml`:

```yaml
---
- name: Pull the demo application image
  community.docker.docker_image:
    name: "{{ app_image }}"
    source: pull

- name: Run the demo application container
  community.docker.docker_container:
    name: "{{ app_name }}"
    image: "{{ app_image }}"
    state: started
    restart_policy: unless-stopped
    published_ports:
      - "127.0.0.1:{{ app_container_port }}:{{ app_internal_port }}"
```
<img width="748" height="337" alt="Ansible-14" src="https://github.com/user-attachments/assets/07f85e30-5352-4de1-a36e-f20f942d7e4c" />

## 9. Nginx Role - Tasks

Create `roles/nginx/tasks/main.yml`:

```yaml
---
- name: Install nginx
  ansible.builtin.apt:
    name: nginx
    state: present
    update_cache: true

- name: Ensure nginx service is running and enabled
  ansible.builtin.service:
    name: nginx
    state: started
    enabled: true

- name: Remove the default nginx site
  ansible.builtin.file:
    path: /etc/nginx/sites-enabled/default
    state: absent
  notify: Reload nginx

- name: Deploy reverse-proxy site config
  ansible.builtin.template:
    src: app.conf.j2
    dest: /etc/nginx/sites-available/{{ app_name }}.conf
    mode: "0644"
  notify: Reload nginx

- name: Enable the site
  ansible.builtin.file:
    src: /etc/nginx/sites-available/{{ app_name }}.conf
    dest: /etc/nginx/sites-enabled/{{ app_name }}.conf
    state: link
  notify: Reload nginx

- name: Allow HTTP through ufw (if ufw is active)
  community.general.ufw:
    rule: allow
    port: "{{ nginx_listen_port }}"
    proto: tcp
  when: ansible_facts['services'] is defined and 'ufw.service' in ansible_facts['services']
  ignore_errors: true
```
<img width="841" height="851" alt="Ansible-15" src="https://github.com/user-attachments/assets/7e589407-2976-4a47-a4e1-f460d0ec6ca9" />

## 10. Nginx Role - Handler

Create `roles/nginx/handlers/main.yml`:

```yaml
---
- name: Reload nginx
  ansible.builtin.service:
    name: nginx
    state: reloaded
```

## 11. Nginx Role - Template

Create `roles/nginx/templates/app.conf.j2`:

```nginx
server {
    listen {{ nginx_listen_port }};
    server_name {{ nginx_server_name }};

    location / {
        proxy_pass http://127.0.0.1:{{ app_container_port }};
        proxy_http_version 1.1;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
```
<img width="726" height="439" alt="Ansible-16" src="https://github.com/user-attachments/assets/741bd82d-141a-450f-bc4f-b04dad667c0f" />

## 12. Install Collections and Test

Install the required Ansible collections:

```bash
ansible-galaxy collection install -r requirements.yml
```

Check playbook syntax:

```bash
ansible-playbook site.yml --syntax-check
```

Check changed Ansible configuration:

```bash
ansible-config dump --only-changed
```
<img width="938" height="440" alt="Ansible-17" src="https://github.com/user-attachments/assets/df706c7c-36db-4661-aaa5-6c4597c7717b" />

List inventory:

```bash
ansible-inventory --list
```

Test connectivity to the webservers:

```bash
ansible web -m ping
```
<img width="566" height="755" alt="Ansible-18" src="https://github.com/user-attachments/assets/f6fda611-44cd-4798-9be5-dda4986bb49b" />

<img width="838" height="841" alt="Ansible-19" src="https://github.com/user-attachments/assets/2802ae07-275e-4148-a94f-20698f99dadb" />

## 13. Run the Playbook

Execute the playbook:

```bash
ansible-playbook site.yml
```
<img width="838" height="841" alt="Ansible-19" src="https://github.com/user-attachments/assets/06949a41-eea7-40e2-9d91-170ae03d2ea8" />

<img width="863" height="793" alt="Ansible-20" src="https://github.com/user-attachments/assets/a45ecb8f-3edc-450f-b820-8ff06a75ed83" />

## 14. Verify the Deployment

Paste the public IP addresses of the managed nodes (webservers) into the browser's URL address bar to verify the setup and configuration.

<img width="1920" height="1080" alt="Ansible-21" src="https://github.com/user-attachments/assets/0927ea2c-c911-401d-b6a9-6a5b832d78f2" />

