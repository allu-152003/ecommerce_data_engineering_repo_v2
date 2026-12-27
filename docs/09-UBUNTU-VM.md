# 09 — Deploy Metabase on an Ubuntu VM (Google Cloud Console + SSH)

Use this after Metabase works locally. A VM, persistent disk, static IP and network traffic can incur charges. Keep port 3000 private; access it through an SSH tunnel or put it behind HTTPS and an authenticated reverse proxy.

## A. Create the VM in Google Cloud Console

1. Select your project.
2. Open **Compute Engine → VM instances**.
3. If prompted, enable the Compute Engine API.
4. Click **Create instance**.
5. Name: `metabase-vm`.
6. Region/zone: `asia-south1` / a zone available to your project.
7. Machine type: start small for a learning workload (for example, 2 vCPU / 8 GB RAM if available and affordable). Adjust after measuring actual use.
8. Boot disk: Ubuntu LTS image, 30 GB or more depending on retention and logs.
9. Firewall: do not select HTTP/HTTPS exposure unless you have configured a secure reverse proxy and TLS. Do not open TCP 3000 to the public internet.
10. Under **Security and access → Service account**, select a VM service account with only the permissions needed for VM operations. Metabase's BigQuery connection uses its own dedicated JSON credential as described in [Metabase setup](../metabase/README.md).
11. Click **Create**.

## B. Install Docker Engine on Ubuntu

Open the VM's **SSH** button in the Console, then run:

```bash
sudo apt-get update
sudo apt-get install -y ca-certificates curl
sudo install -m 0755 -d /etc/apt/keyrings
sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg \
  -o /etc/apt/keyrings/docker.asc
sudo chmod a+r /etc/apt/keyrings/docker.asc

echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu \
  $(. /etc/os-release && echo "${UBUNTU_CODENAME:-$VERSION_CODENAME}") stable" | \
  sudo tee /etc/apt/sources.list.d/docker.list > /dev/null

sudo apt-get update
sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
sudo docker --version
sudo docker compose version
sudo docker run hello-world
```

## C. Copy the Metabase deployment files

Copy `metabase/docker-compose.yml` and `metabase/.env.example` to the VM using `git clone` or a secure file transfer. Create a local `.env` on the VM and set a strong PostgreSQL password. Do not commit `.env`.

The BigQuery service-account JSON file must be copied to the VM through a secure channel, stored outside the Git repository, and protected with `chmod 600`. Do not put the key in the Compose YAML or Git.

## D. Start Metabase

```bash
cd ~/ecommerce-data-engineering/metabase
cp .env.example .env
# Edit .env with a strong MB_DB_PASSWORD and any required settings.
sudo docker compose up -d
sudo docker compose ps
sudo docker compose logs -f metabase
```

## E. Open Metabase securely from Windows

From Windows PowerShell, create an SSH tunnel (replace VM name/zone/project):

```powershell
gcloud compute ssh metabase-vm --zone asia-south1-b --project YOUR_PROJECT_ID -- -L 3000:localhost:3000
```

Keep that terminal open and browse to `http://localhost:3000` on your PC. This forwards local port 3000 through SSH; the VM does not need public port 3000 access.

## F. Stop or delete resources when finished

- Stop the VM when not in use. Persistent disks and reserved external IPs can still incur charges.
- Delete the VM and release unused static IPs when the project is complete.
- Keep or delete the boot disk deliberately; deleting it removes the VM's local Metabase app database unless you backed it up.
- Back up PostgreSQL's application database and the Metabase configuration before upgrades.
