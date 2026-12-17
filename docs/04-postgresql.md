# 04 - PostgreSQL en haute disponibilite (CloudNativePG)

## Architecture
- Operateur CloudNativePG : chart 0.30.0 (operateur 1.31.0), 2 copies
  (vps1 + vps2, une seule active : election d'un leader).
  Fichier : clusters/lab/apps/cnpg-operator.yaml
- Cluster "pg-main" (espace de noms "db") : platform/postgres/pg-main.yaml
  - 2 instances : primaire + replique, jamais sur le meme noeud
  - Replication SYNCHRONE (quorum, 1 replique), dataDurability: preferred
    -> aucune perte a la bascule ; si la replique est absente, la primaire
       continue d'ecrire sans attendre
  - PostgreSQL 18, base "app", utilisateur "app"
  - Mot de passe genere par l'operateur : Secret "pg-main-app" (jamais dans Git)
  - Protection : annotation Prune=false,Delete=false (ArgoCD ne supprime jamais la base)

## Adresses (services) pour les applis
| Service    | Cible                    | Usage                         |
|------------|--------------------------|-------------------------------|
| pg-main-rw | toujours la PRIMAIRE     | lecture/ecriture : les applis |
| pg-main-ro | la replique uniquement   | lecture seule                 |
| pg-main-r  | n'importe quelle instance| lecture                       |
Adresse complete : pg-main-rw.db.svc.cluster.local:5432

## Outil : plugin kubectl cnpg
brew install kubectl-cnpg
kubectl cnpg status pg-main -n db
A verifier : Sync State "quorum", lags a 00:00:00, LSN identiques.

## Tests realises
- Ecriture sur la primaire (vps1) -> lue sur la replique (vps2) : OK
- Ecriture sur la replique -> refusee (read-only) : OK
- Table de test conservee pour la simulation de panne : app.test_bascule

## A faire
- Sauvegardes continues (journaux + sauvegarde complete) vers vps3 :
  la replication protege d'une panne, PAS d'une erreur (DROP TABLE...).
- Note VS Code : ne pas nommer un fichier "cluster.yaml"
  (associe automatiquement au schema RKE -> fausses erreurs).