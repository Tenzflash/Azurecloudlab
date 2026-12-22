# Azure Cloud Infrastructure Lab

A secure Linux web server on **Microsoft Azure**, provisioned entirely with **Terraform** (Infrastructure as Code) and bootstrapped with **cloud-init**.

![Website served from the VM](docs/images/02-website-live.png)

## Architecture
```
              Internet
     80/443 (anyone)   22 (one IP only)
                 │
       [ Network Security Group ]
                 │
   [ VNet 10.10.0.0/16 → Subnet 10.10.1.0/24 ]
                 │
   [ Ubuntu 24.04 VM ]  ← cloud-init: OS updates + Nginx
                 │
       [ Static public IP ]
```

## What it builds
| Resource | Purpose |
|---|---|
| Resource group `rg-cloudlab` | Container for the whole lab |
| Virtual network + subnet | Private network for the server |
| Network Security Group | Firewall: SSH from a single IP (`/32`), HTTP/HTTPS from the internet, all else denied |
| Static public IP + NIC | How the server is reached |
| Linux VM (Ubuntu 24.04) | SSH-key login only, password auth disabled |
| cloud-init | Patches the OS and installs Nginx on first boot |
| Auto-shutdown schedule | Powers the VM off nightly (23:00 WAT) for cost control |
| Tags | `project`, `environment`, `managed_by = terraform` on every resource |

## Proof it works
**Terraform apply**
![terraform apply](docs/images/01-terraform-apply.png)

**SSH into the VM (key-based) and services running**
![ssh login](docs/images/03a-ssh-login.png)
![cloud-init and nginx](docs/images/03b-cloud-init-nginx.png)

**Firewall test: SSH from a non-allowed IP times out**
![firewall blocked](docs/images/04-firewall-blocked.png)

**Resources in Azure**
![resources](docs/images/05-azure-resources.png)

**Network Security Group rules**
![nsg rules](docs/images/06-nsg-rules.png)

## Problems I solved
| Problem | What happened | Fix |
|---|---|---|
| `SkuNotAvailable` (capacity) | Free-tier VM sizes were out of capacity in UK South, then South Africa North | Checked availability with `az vm list-skus`, moved region, and scripted a loop that tries several sizes until one deploys |
| `DisallowedProvider` | The trial subscription blocks some resource providers that azurerm registers automatically | Set `resource_provider_registrations = "none"` and registered only the providers the lab needs (least privilege) |
| Inconsistent state | Changing the region mid-apply forced replacement of every resource and left the state out of sync | Destroyed, cleaned up with the Azure CLI, reset state, and re-applied from a clean slate |
| Ephemeral Cloud Shell | Session reset wiped local files, including Terraform state | Wrote `setup-cloudshell.sh` to rebuild the environment in one command |
| Pending kernel update | `System restart required` after cloud-init patched the OS | Rebooted the VM; it came back on the new kernel with Nginx auto-starting |

## Run it (Azure Cloud Shell)
```bash
bash setup-cloudshell.sh      # SSH key, providers, terraform.tfvars
cd terraform
terraform init
terraform plan
terraform apply
```

## Tear it down
```bash
terraform destroy
```
The lab is disposable: everything can be rebuilt with one command.

## Security notes
- No passwords: SSH keys only.
- SSH restricted to a single IP via the NSG.
- `terraform.tfvars`, state and plan files are git-ignored, so no secrets are committed.

## Next steps
- Server hardening with Ansible (UFW, fail2ban, unattended upgrades)
- Containerised app with Docker behind Nginx
- Monitoring and alerts
- CI/CD: `terraform fmt`/`validate`/`plan` on every pull request with GitHub Actions
