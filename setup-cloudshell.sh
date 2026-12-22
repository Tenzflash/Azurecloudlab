#!/usr/bin/env bash
# One-time setup for Azure Cloud Shell: SSH key, resource providers and terraform.tfvars.
set -euo pipefail
cd "$(dirname "$0")"

# 1. SSH key (used to log in to the VM)
[ -f ~/.ssh/id_ed25519 ] || ssh-keygen -t ed25519 -f ~/.ssh/id_ed25519 -N "" -C "cloud-lab"

# 2. Register only the Azure resource providers this lab uses
for ns in Microsoft.Compute Microsoft.Network Microsoft.DevTestLab; do
  az provider register --namespace "$ns" --output none
done

# 3. Fill in terraform.tfvars automatically
SUB=$(az account show --query id -o tsv)
IP=$(curl -s ifconfig.me)
cat > terraform/terraform.tfvars <<VARS
subscription_id = "$SUB"
my_ip_cidr      = "$IP/32"
location        = "southafricanorth"
vm_size         = "Standard_B1s"
VARS

echo "Setup complete. terraform.tfvars:"
cat terraform/terraform.tfvars
