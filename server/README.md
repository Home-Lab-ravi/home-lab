# Homelab server

Sets up the Ubuntu Server 24.04 laptop. The salon stack and the services in
this repo run on it.

| Role               | What it does                                                            |
| ------------------ | ----------------------------------------------------------------------- |
| `hardening`        | ssh keys only, ufw, fail2ban, automatic updates, `deploy` user          |
| `laptop`           | stays on with the lid closed, limits battery charge                     |
| `tailscale`        | installs Tailscale for admin access                                     |
| `docker`           | Docker Engine and Compose, published ports only on 127.0.0.1 by default |
| `docker_isolation` | blocks the music networks from the lan, tailnet and other containers    |
| `deploy_tools`     | cosign, sops and age, pinned by checksum                                |

## By hand first

- Install Ubuntu Server with OpenSSH and connect it to the network
- Add your public key to `~/.ssh/authorized_keys` on the server
- `sudo apt install python3-debian` on the server, `--check` needs it
- Add a `homelab` entry to `~/.ssh/config` on your machine
- After the first run: `sudo tailscale up`

## Run

Needs Linux or WSL, Python 3.12 and this folder as the working directory.

```bash
python3 -m venv ~/.venvs/homelab
source ~/.venvs/homelab/bin/activate
pip install --require-hashes -r requirements.txt
ansible-galaxy collection install -r requirements.yml

ansible-playbook site.yml -K --check --diff   # show what would change
ansible-playbook site.yml -K
```

One role only: add `--tags docker`.

On WSL keep the clone in the Linux home folder. Ansible ignores `ansible.cfg`
under `/mnt/c` because every file there is world-writable.
