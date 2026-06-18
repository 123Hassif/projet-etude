# Plateforme DevSecOps Azure — Mastère DevOps SUP DE VINCI 2025

Plateforme CI/CD complète permettant de livrer automatiquement des stacks hétérogènes (VMs traditionnelles et containers orchestrés) sur Azure, avec sécurité intégrée et monitoring centralisé.

Test

## Équipe

| Membre | Rôle |
|--------|------|
| Ewan / Adrien | Terraform — Provisioning Azure |
| Stanislas | Ansible — Configuration VMs + Kubernetes — Orchestration |
| Hassif | Monitoring — Prometheus + Grafana |

## Stack technique

| Domaine | Outil |
|---------|-------|
| Cloud | Azure |
| IaC | Terraform |
| Configuration | Ansible |
| Containers | Docker |
| Orchestration | K3s (Kubernetes léger) |
| CI/CD | GitHub Actions |
| Monitoring | Prometheus + Grafana |
| Sécurité | Trivy, GitLeaks, Ansible Vault, RBAC |

## Architecture

```
git push
    └── Pipeline GitHub Actions
            ├── CI (toutes branches, jobs parallèles)
            │   ├── YAML Lint + GitLeaks
            │   ├── Tests + Hadolint + K8s dry-run + healthz
            │   ├── Trivy FS scan
            │   ├── Terraform validate
            │   ├── Ansible lint + syntax check
            │   └── Docker build + Trivy image scan  [si stack_type ≠ vm]
            │
            ├── Terraform plan + apply (main uniquement, après succès CI)
            │   └── Provisionne les VMs sur Azure
            │
            └── Deploy (main uniquement, après Terraform)
                ├── Docker push → ghcr.io            [si stack_type ≠ vm]
                ├── Ansible — Configure les VMs      [continue-on-error]
                ├── Ansible — Déploie sur K3s        [si stack_type ≠ vm, continue-on-error]
                └── Health check                     [si stack_type ≠ vm et IP disponible, continue-on-error]
```

```
Azure
├── VM K3s Master  (IP publique)
│   ├── K3s (Kubernetes léger)
│   ├── Pods applicatifs
│   ├── HPA (autoscaling)
│   └── Ingress
├── VM K3s Worker  (IP privée)
└── VM Database    (IP privée)
        │
        └── Monitoring
            ├── Prometheus (métriques)
            └── Grafana (dashboards)
```

## Structure du repo

```
Project-ecole/
├── .github/workflows/
│   └── pipeline.yml         → Pipeline unique CI/CD
├── app/
│   └── Dockerfile           → Image de l'application
├── infra/
│   ├── ansible/             → Configuration des VMs
│   │   ├── ansible.cfg
│   │   ├── inventory/       → Inventaires dev + prod
│   │   ├── group_vars/      → Variables par environnement
│   │   ├── roles/
│   │   │   ├── common/      → SSH, UFW, fail2ban, sysctl
│   │   │   ├── docker/      → Docker Engine 26.1
│   │   │   ├── k3s/         → K3s master + worker + Helm
│   │   │   └── monitoring/  → Node-exporter via Helm
│   │   └── playbooks/
│   │       ├── site.yml         → Configuration complète des VMs
│   │       └── k3s-deploy.yml   → Déploiement Kubernetes
│   └── kubernetes/          → Manifests Kubernetes
│       ├── base/            → Commun dev + prod
│       │   ├── namespace.yaml
│       │   ├── configmap.yaml
│       │   ├── secrets.yaml
│       │   ├── rbac.yaml
│       │   ├── deployment.yaml
│       │   ├── hpa.yaml
│       │   └── service.yaml
│       └── overlays/
│           ├── dev/         → Surcharges environnement dev
│           └── prod/        → Surcharges environnement prod
└── terraform/               → Provisioning Azure
    ├── kubernetes/          → Infra cluster K3s
    ├── monitoring/          → Infra monitoring
    └── peering/             → Réseau inter-VMs
```

## Stratégie de branches

```
features/* → develop → main
```

- `main` : branche principale, déclenche le déploiement en production
- `develop` : branche d'intégration, reçoit les features avant main
- `features/*` : une branche par fonctionnalité, PR obligatoire vers develop

## Pipeline — Détail des jobs

| Job | Branche | Description |
|-----|---------|-------------|
| `lint` | toutes | YAML lint + GitLeaks (détection de secrets) |
| `tests` | toutes | Hadolint + K8s dry-run + intégration container healthz |
| `scan-fs` | toutes | Trivy scan du filesystem (dépendances) |
| `tf-validate` | toutes | Terraform fmt + validate (sans backend) |
| `ansible-lint` | toutes | Ansible lint + syntax check des playbooks |
| `docker-build` | toutes | Build Docker + Trivy scan de l'image (ignoré si `stack_type=vm`) |
| `tf-apply` | main | Terraform init + plan + apply sur Azure |
| `deploy` | main | Docker push + Ansible + K3s deploy + health check |

## Secrets GitHub requis

| Secret | Description |
|--------|-------------|
| `ARM_CLIENT_ID` | Service principal Azure |
| `ARM_CLIENT_SECRET` | Secret du service principal |
| `ARM_SUBSCRIPTION_ID` | ID de la souscription Azure |
| `ARM_TENANT_ID` | ID du tenant Azure |
| `TF_VAR_ssh_public_key` | Clé SSH publique pour l'accès aux VMs |
| `SSH_PRIVATE_KEY` | Clé SSH pour Ansible |
| `ANSIBLE_VAULT_PASSWORD` | Mot de passe Ansible Vault |

## État d'avancement

### Fait
- [x] Architecture & structure du repo
- [x] Pipeline CI/CD GitHub Actions (8 jobs, reusable workflow)
- [x] Terraform — modules kubernetes, monitoring, peering
- [x] Ansible — rôles common, docker, k3s, monitoring
- [x] Kubernetes — manifests complets avec overlays Kustomize dev/prod
- [x] Sécurité — GitLeaks, Trivy FS + image, Ansible Vault, RBAC K8s
- [x] Autoscaling — HPA (CPU > 70%, RAM > 80%)
- [x] Rolling update zéro downtime
- [x] Health check automatique (IP récupérée depuis output Terraform)

### En cours / À faire
- [ ] Credentials Azure configurés dans GitHub Secrets
- [x] Backend remote Terraform (Azure Storage — automatique via pipeline)
- [x] Monitoring — Prometheus + Grafana + Loki + AlertManager (Docker Compose, déployé via Ansible)
- [x] Environments GitHub (dev/prod) — approbation requise pour prod

## Utiliser le reusable workflow

Depuis n'importe quel repo, créer `.github/workflows/deploy.yml` :

```yaml
jobs:
  pipeline:
    uses: Adrien137/Project-ecole/.github/workflows/pipeline.yml@main
    with:
      app_name: mon-app
      dockerfile_path: ./Dockerfile
      env: dev
      stack_type: container
      vm_size: Standard_B2s
      vm_count: 1
    secrets: inherit
```

### Inputs disponibles

| Input | Obligatoire | Défaut | Description |
|-------|-------------|--------|-------------|
| `app_name` | non | `projet-devsecops` | Nom de l'app (tag Docker) |
| `dockerfile_path` | non | `./Dockerfile` | Chemin vers le Dockerfile |
| `env` | non | `dev` | Environnement : `dev` ou `prod` |
| `stack_type` | non | `container` | Type de stack : `container` (K3s) ou `vm` |
| `vm_size` | non | `Standard_B2s` | Taille des VMs Azure |
| `vm_count` | non | `1` | Nombre de VMs à provisionner |

### Secrets requis dans le repo appelant

Le repo appelant doit avoir configuré les mêmes secrets GitHub que la plateforme (voir section [Secrets GitHub requis](#secrets-github-requis)). L'option `secrets: inherit` les transmet automatiquement.

## Contrat applicatif

Toute application déployée sur cette plateforme doit respecter les contraintes suivantes dans son Dockerfile :

- Exposer le port **8080**
- Exposer la route **GET /healthz** (retourne 200)
- Tourner en **non-root** (UID 1000)
- Utiliser une image **Alpine** (Green IT)
- **Multi-stage build** recommandé

Exemple minimal :

```dockerfile
FROM node:20-alpine AS builder
WORKDIR /app
COPY package*.json ./
RUN npm ci --only=production

FROM node:20-alpine
RUN adduser -D -u 1000 appuser
WORKDIR /app
COPY --from=builder /app/node_modules ./node_modules
COPY . .
USER appuser
EXPOSE 8080
CMD ["node", "server.js"]
```
