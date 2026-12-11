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


