# ryanchoy.dev

My personal site. It's a static page hosted on **Azure Static Web Apps (Free plan)**, with DNS on **Cloudflare**. Terraform provisions everything and **GitHub Actions** deploys it.

```
site/                  static site (index.html + SWA config)
infra/                 Terraform: resource group, Static Web App, custom domains, Cloudflare DNS
.github/workflows/     deploy on push to main, preview environments on PRs
```

## Architecture

```
Browser ──► Cloudflare DNS (DNS-only) ──► Azure Static Web Apps (global edge, free TLS)
                                                   ▲
GitHub (main) ──► GitHub Actions ──────────────────┘  (deployment token)
Terraform ──► Azure (RG, SWA, custom domains) + Cloudflare (CNAME, TXT)
```

## First-time setup

Prerequisites: Azure CLI, Terraform >= 1.6, the domain bought on Cloudflare.

1. **Cloudflare API token.** Go to My Profile → API Tokens → Create Token → "Edit zone DNS" template, and scope it to `ryanchoy.dev` only.
   ```bash
   export CLOUDFLARE_API_TOKEN="..."
   ```
2. **Azure login.**
   ```bash
   az login
   az account show --query id -o tsv   # your subscription_id
   ```
3. **Variables.**
   ```bash
   cd infra
   cp terraform.tfvars.example terraform.tfvars   # fill in subscription_id and cloudflare_zone_id
   ```
4. **Provision.**
   ```bash
   terraform init
   terraform plan    # read it: expect 1 RG, 1 SWA, 2 custom domains, 3 DNS records
   terraform apply
   ```
   Validating the custom domains can take several minutes, and the TXT check on the apex domain can take longer. [Likely]
5. **Connect GitHub Actions.**
   ```bash
   terraform output -raw deployment_token | gh secret set AZURE_STATIC_WEB_APPS_API_TOKEN
   ```
6. **Push to `main`.** The workflow deploys `site/`.

## Validation

```bash
dig +short www.ryanchoy.dev CNAME     # should return *.azurestaticapps.net
curl -sI https://www.ryanchoy.dev | head -n 5   # expect HTTP/2 200 and a valid cert
```

## Rollback

- **Site content:** revert the commit on `main`. The workflow then redeploys the previous version.
- **Infra:** `git revert` the Terraform change and run `terraform apply`. Nothing here holds data, so recreating the Static Web App is safe. You only need to re-set the GitHub secret, because the deployment token changes.

## Notes

- Keep the Cloudflare records **DNS-only (grey cloud)**. If the proxy is on, Azure can't validate the domain or renew its certificate.
- `terraform.tfvars` and the state files are git-ignored. Next step: move state to an Azure Storage backend.
- The Free plan has no SLA and includes 100 GB of bandwidth a month. That's plenty for a portfolio.
