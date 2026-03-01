# Azure Static Website + CDN

A static website hosted on **Azure Blob Storage** with global delivery via **Azure CDN**, HTTPS enforcement, and automated deployment through **GitHub Actions**. Infrastructure provisioned with **Terraform**.

## Architecture

```
Developer
    │
    │ git push → main
    ▼
GitHub Actions
    │
    ├── az storage blob upload-batch → Azure Blob Storage ($web)
    └── az cdn endpoint purge        → Azure CDN (cache invalidation)
                                              │
                                   Edge PoP worldwide
                                    HTTPS enforced
                                    7-day cache TTL
```

## Features

- 🌍 **Global CDN** — content served from nearest Azure edge PoP
- 🔒 **HTTPS Enforced** — HTTP automatically redirected to HTTPS via CDN delivery rule
- 🚀 **Push-to-deploy** — GitHub Actions deploys on every push to `main`
- ♻️ **Cache Purge** — CDN cache automatically purged on each deploy
- 🏗️ **IaC** — entire infrastructure in Terraform

## Prerequisites

- Terraform >= 1.5
- Azure CLI (`az login`)
- GitHub account

## Deploy Infrastructure

```bash
cd terraform
terraform init
terraform plan
terraform apply
```

Note the outputs — you'll need them for GitHub Secrets.

## Configure GitHub Secrets

| Secret | Where to get it |
|--------|----------------|
| `AZURE_CREDENTIALS` | `az ad sp create-for-rbac --sdk-auth` |
| `STORAGE_ACCOUNT_NAME` | Terraform output: `storage_account_name` |
| `CDN_PROFILE_NAME` | Terraform output: `cdn_profile_name` |
| `CDN_ENDPOINT_NAME` | Terraform output: `cdn_endpoint_name` |
| `RESOURCE_GROUP` | The resource group name you set |

## Deploy Website

```bash
# Option 1: Push to main (triggers GitHub Actions automatically)
git push origin main

# Option 2: Manual upload via Azure CLI
az storage blob upload-batch \
  --account-name <STORAGE_ACCOUNT> \
  --destination '$web' \
  --source ./website \
  --overwrite true
```

## Project Structure

```
├── website/
│   ├── index.html      # Main page
│   ├── 404.html        # Custom error page
│   └── styles.css      # Styles
├── terraform/
│   ├── main.tf         # Storage Account, CDN Profile, CDN Endpoint
│   ├── variables.tf
│   └── outputs.tf
└── .github/workflows/
    └── deploy.yml      # Upload + cache purge on push
```

## Estimated Monthly Cost

| Resource | Est. Cost |
|----------|-----------|
| Storage Account (LRS) | ~$1 |
| Azure CDN (Standard Microsoft) | ~$5–15 depending on traffic |
| **Total** | **~$6–16/mo** |

> This is the most cost-effective project in the portfolio — great to deploy and leave running.

## Key Concepts Demonstrated

- Azure Blob Storage static website hosting
- Azure CDN with custom delivery rules (HTTPS redirect, caching)
- GitHub Actions for automated deployment
- Terraform for reproducible infrastructure
