# 03 - ArgoCD (GitOps)

## Principe
Le depot GitHub est la reference. ArgoCD compare Git et le cluster
et applique Git (synchronisation automatique, auto-reparation).

## Installation (une seule fois, a la main)
helm repo add argo https://argoproj.github.io/argo-helm
helm repo update
helm install argocd argo/argo-cd -n argocd --create-namespace \
  -f platform/argocd/values.yaml
Versions du labo : chart argo-cd-10.20.12, ArgoCD v3.6.6

## Acces a l'interface (labo)
kubectl -n argocd port-forward svc/argocd-server 8080:443
https://localhost:8080 - compte admin
Mot de passe initial :
kubectl -n argocd get secret argocd-initial-admin-secret \
  -o jsonpath='{.data.password}' | base64 -d

## Acces au depot (cle de deploiement, lecture seule)
1. ssh-keygen -t ed25519 -N "" -C "argocd-lab" -f ~/.k3s-lab/argocd-deploy-key
2. GitHub > Settings > Deploy keys > cle PUBLIQUE, "Allow write access" decoche
3. kubectl -n argocd create secret generic repo-lab \
     --from-literal=type=git \
     --from-literal=url=git@github.com:<compte>/<depot>.git \
     --from-file=sshPrivateKey="$HOME/.k3s-lab/argocd-deploy-key"
   kubectl -n argocd label secret repo-lab argocd.argoproj.io/secret-type=repository

## App of apps
- clusters/lab/root.yaml : appliquee une fois (kubectl apply)
- clusters/lab/apps/*.yaml : une Application ArgoCD par fichier
- Ajouter un composant = ajouter un fichier + git push
- Relecture immediate : bouton REFRESH, ou
  kubectl -n argocd annotate application root argocd.argoproj.io/refresh=normal --overwrite

## Applications en place
- traefik-config : platform/traefik (HelmChartConfig)
- coredns-config : platform/coredns (uniquement pdb.yaml)

## Secrets de demarrage (hors Git, hors Infisical)
| Secret                      | Emplacement                       | Copie de secours           |
|-----------------------------|-----------------------------------|----------------------------|
| Jeton k3s                   | ~/.k3s-lab/k3s-token              | gestionnaire mots de passe |
| kubeconfig admin            | ~/.k3s-lab/kubeconfig             | regenerable depuis un noeud|
| Cle de deploiement ArgoCD   | ~/.k3s-lab/argocd-deploy-key      | gestionnaire mots de passe |
| Mot de passe admin ArgoCD   | Secret argocd-initial-admin-secret| gestionnaire mots de passe |
Raison : ils sont necessaires pour reconstruire le cluster
AVANT qu'Infisical existe (probleme de l'oeuf et de la poule).