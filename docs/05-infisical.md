# 05 - Infisical (gestionnaire des secrets des applis)

## Architecture
- Infisical : chart infisical-standalone 1.12.19 (Infisical v0.167.29), 1 copie
  Fichier : clusters/lab/apps/infisical.yaml (espace "infisical")
  PostgreSQL et Redis integres DESACTIVES.
- Base : utilisateur + base "infisical" dans pg-main (replique, synchrone)
  platform/postgres/pg-main.yaml (managed.roles) + platform/postgres/db-infisical.yaml
- Cache : Valkey 8.1, sans volume, tolerances 30 s
  platform/valkey/valkey.yaml + clusters/lab/apps/valkey.yaml
- Operateur : chart secrets-operator 0.11.22 (espace "infisical-operator")
  clusters/lab/apps/infisical-operator.yaml

## Acces a l'interface (labo)
kubectl -n infisical port-forward svc/infisical-infisical-standalone-infisical 8081:8080
http://localhost:8081
Le PREMIER compte cree devient administrateur : le creer avant tout acces exterieur.

## Synchronisation des secrets vers le cluster
1. Projet Infisical (ex. "demo", slug demo-qy3-o), environnement (ex. "dev")
2. Identite machine "k8s-operator-lab" (Universal Auth), role Viewer sur le projet
3. Secret d'identite dans l'espace de l'appli (cree a la main) :
   kubectl -n demo create secret generic infisical-universal-auth \
     --from-literal=clientId=... --from-literal=clientSecret=...
4. Objet InfisicalSecret dans Git : apps/demo/infisical-secret.yaml
   -> l'operateur cree et tient a jour le Secret "demo-env" (toutes les 60 s)
Test realise : modification dans l'interface -> Secret mis a jour en moins d'une minute.

## Secrets de demarrage (hors Git, hors Infisical)
| Secret                         | Fichier (~/.k3s-lab/)       | Secret Kubernetes                 |
|--------------------------------|-----------------------------|-----------------------------------|
| Mot de passe PostgreSQL        | infisical-db-password       | db/pg-main-infisical              |
| Mot de passe Valkey            | valkey-password             | infisical/valkey-auth             |
| ENCRYPTION_KEY (CRITIQUE)      | infisical-encryption-key    | infisical/infisical-secrets       |
| AUTH_SECRET                    | infisical-auth-secret       | infisical/infisical-secrets       |
| Identite machine (ID + secret) | gestionnaire mots de passe  | demo/infisical-universal-auth     |
ENCRYPTION_KEY perdue = tous les secrets d'Infisical illisibles, definitivement.

## Regles de rangement du depot
- clusters/lab/apps/ : UNIQUEMENT des fichiers "Application" ArgoCD (pas de dossier)
- platform/<composant>/ : le socle (Traefik, CoreDNS, PostgreSQL, Valkey...)
- apps/<appli>/ : le contenu des applis (Deployment, InfisicalSecret...)