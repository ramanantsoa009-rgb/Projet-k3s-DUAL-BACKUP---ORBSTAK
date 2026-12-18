# 06 - Applis de test (whoami, Umami)

## whoami (apps/whoami/)
- 2 copies (vps1 + vps2), anti-affinite, tolerances 30 s
- Ingress Traefik : whoami.localhost
- Sert a VOIR quel noeud repond (Hostname / IP 10.42.0.x = vps1, 10.42.2.x = vps2)

## Umami (apps/umami/)
- Image ghcr.io/umami-software/umami:3.0.3, 2 copies (vps1 + vps2)
- Base : utilisateur + base "umami" dans pg-main (14 tables creees par Umami)
- Secrets : projet Infisical "umami" (slug umami-gz-co, env dev)
  DATABASE_URL (vers pg-main-rw) et APP_SECRET -> Secret "umami-env"
- Annotation secrets.infisical.com/auto-reload : redemarrage auto si un secret change
- Ingress Traefik : umami.localhost
- Compte par defaut admin/umami REMPLACE des la premiere connexion
- Donnee de test : site "Site test bascule" (pour la simulation de panne)

## Acces dans le labo
Le port 80 n'est pas transfere par OrbStack : tunnel vers Traefik.
kubectl -n kube-system port-forward svc/traefik 8088:80
http://whoami.localhost:8088  et  http://umami.localhost:8088

## Lecons (a appliquer a toutes les applis BEFORMA)
1. Anti-affinite obligatoire + autant de copies que de noeuds disponibles
   => strategy RollingUpdate avec maxSurge: 0 et maxUnavailable: 1.
   Sinon la premiere mise a jour reste bloquee (3e copie Pending).
2. Next.js : forcer HOSTNAME=0.0.0.0 pour que Kubernetes joigne l'appli.
3. Tolerances not-ready / unreachable a 30 s pour une bascule rapide.
4. Toujours verifier le contexte avant de travailler :
   kubectl config current-context  -> k3s-lab
   (erreur rencontree : commandes lancees sur le Kubernetes integre d'OrbStack)

## A faire avant la production
- Migrer InfisicalSecret (deprecie) vers InfisicalStaticSecret
- Faire produire par Infisical le Secret basic-auth cote PostgreSQL
  (aujourd'hui cree a la main, doublon du mot de passe present dans DATABASE_URL)