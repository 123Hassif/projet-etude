# Ansible — Configuration automatisée (Phase 3 & 5)

## Vue d'ensemble

Ce répertoire contient la configuration Ansible pour transformer les VMs Azure créées par Terraform en serveurs opérationnels, et déployer les stacks containerisées sur K3s.

```
ansible/
├── ansible.cfg                    # Configuration globale
├── inventory/
│   ├── dev/hosts.ini              # IPs dev (générées par Terraform)
│   ├── staging/hosts.ini
│   └── prod/hosts.ini
├── group_vars/
│   ├── all/main.yml               # Variables communes (versions, ports…)
│   ├── dev/main.yml               # Surcharges dev
│   └── prod/main.yml              # Surcharges prod
├── roles/
│   ├── common/                    # SSH + sécurité + UFW + fail2ban
│   ├── docker/                    # Docker Engine + daemon config
│   ├── k3s/                       # K3s master + worker + Helm
│   └── monitoring/                # Node-exporter via Helm
└── playbooks/
    ├── site.yml                   # Playbook principal (Phases 3)
    └── k3s-deploy.yml             # Déploiement manifests K8s (Phase 5)
```

## Prérequis

```bash
pip install ansible ansible-lint
ansible-galaxy collection install community.general ansible.posix
```

## Usage

### Phase 3 — Configuration initiale des VMs

```bash
# Dev
ansible-playbook -i inventory/dev playbooks/site.yml

# Prod
ansible-playbook -i inventory/prod playbooks/site.yml

# Avec vault (secrets chiffrés)
ansible-playbook -i inventory/prod playbooks/site.yml --ask-vault-pass

# Dry-run (vérification sans appliquer)
ansible-playbook -i inventory/dev playbooks/site.yml --check --diff

# Tags disponibles : common, docker, k3s, monitoring, ssh, security, verify
ansible-playbook -i inventory/dev playbooks/site.yml --tags docker,k3s
```

### Phase 5 — Déploiement K3s

```bash
# Dev
ansible-playbook -i inventory/dev playbooks/k3s-deploy.yml \
  -e "env=dev image_tag=abc123"

# Prod
ansible-playbook -i inventory/prod playbooks/k3s-deploy.yml \
  -e "env=prod image_tag=v1.2.0" \
  --ask-vault-pass

# Rollback manuel
kubectl rollout undo deployment/app --namespace app
```

## Secrets avec Ansible Vault

```bash
# Chiffrer un fichier de secrets
ansible-vault encrypt group_vars/prod/secrets.yml

# Editer les secrets chiffrés
ansible-vault edit group_vars/prod/secrets.yml

# Contenu attendu de secrets.yml
# vault_db_password: "..."
# vault_secret_key: "..."
# vault_db_host: "..."
# vault_registry_user: "..."
# vault_registry_token: "..."
```

## Intégration CI/CD (GitHub Actions — step 10-11)

Le pipeline appelle ces playbooks dans cet ordre :

```yaml
# Step 10 : Configuration VM
- run: ansible-playbook -i inventory/${{ env.ENV }} playbooks/site.yml
        --private-key ${{ secrets.SSH_PRIVATE_KEY }}

# Step 11 : Déploiement K3s
- run: ansible-playbook -i inventory/${{ env.ENV }} playbooks/k3s-deploy.yml
        -e "env=${{ env.ENV }} image_tag=${{ github.sha }}"
        --vault-password-file .vault_pass
```

## Rollback

```bash
# Rollback Kubernetes (dernière version stable)
kubectl rollout undo deployment/app --namespace app

# Vérifier l'historique des déploiements
kubectl rollout history deployment/app --namespace app

# Rollback vers une révision spécifique
kubectl rollout undo deployment/app --namespace app --to-revision=2
```
