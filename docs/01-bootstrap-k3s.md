# 01 - Bootstrap du cluster k3s (3 noeuds)

## Resultat
Cluster k3s en haute disponibilite, etcd integre sur 3 noeuds :

| Noeud | Role      | IP labo         | Zone        | Applis |
|-------|-----------|-----------------|-------------|--------|
| vps1  | principal | 192.168.139.29  | hebergeur-1 | oui    |
| vps2  | secours   | 192.168.139.125 | hebergeur-2 | oui    |
| vps3  | arbitre   | 192.168.139.94  | hebergeur-3 | non (taint NoSchedule) |

## Versions
- k3s : v1.37.3+k3s1 (fixee dans bootstrap/install-k3s.sh)
- OS : Ubuntu 26.04.1 LTS (a reprendre a l'identique sur les VPS)
- Reseau des pods : flannel wireguard-native (chiffre)

## Procedure
1. Generer le jeton, hors du depot (une seule fois) :
   mkdir -p ~/.k3s-lab && chmod 700 ~/.k3s-lab
   openssl rand -hex 32 > ~/.k3s-lab/k3s-token && chmod 600 ~/.k3s-lab/k3s-token
2. Depuis la racine du depot :
   export K3S_TOKEN="$(cat ~/.k3s-lab/k3s-token)"
   REPO="$(pwd)"
3. Installer dans l'ordre, en verifiant "Ready" entre chaque noeud :
   orb -m vps1 sudo env K3S_TOKEN="$K3S_TOKEN" bash "$REPO/bootstrap/install-k3s.sh" vps1 lab
   orb -m vps2 sudo env K3S_TOKEN="$K3S_TOKEN" bash "$REPO/bootstrap/install-k3s.sh" vps2 lab
   orb -m vps3 sudo env K3S_TOKEN="$K3S_TOKEN" bash "$REPO/bootstrap/install-k3s.sh" vps3 lab
4. Verifier :
   sudo k3s kubectl get nodes -o wide
   sudo k3s kubectl describe node vps3 | grep -i taints

## Regles
- cluster-init uniquement sur vps1, une seule fois
- meme version de k3s et meme flannel-backend sur les 3 noeuds
- avec 2 noeuds seulement, la perte d'un noeud bloque etcd : toujours viser 3
- jamais 2 noeuds arretes en meme temps (perte du quorum)

## Points a corriger (etapes suivantes)
- svclb-traefik tourne sur vps3 : limiter l'entree web a vps1 et vps2
- coredns et traefik en 1 seule copie sur vps1 : passer a 2 copies

## Corrections appliquees
- Etape 1.6 : ServiceLB (ports 80/443) limite a vps1 et vps2
  via l'etiquette svccontroller.k3s.cattle.io/enablelb=true.
  Sur un cluster existant : kubectl label node <noeud> svccontroller.k3s.cattle.io/enablelb=true
  Sur une nouvelle installation : etiquette deja presente dans config-vps1/2.yaml

- Etape 1.7 : Traefik en 2 copies (une sur vps1, une sur vps2)
  Fichier : platform/traefik/helmchartconfig.yaml
  Lecon : un taint ne suffit pas. Traefik (fourni par k3s) tolere les
  taints control-plane et pouvait aller sur vps3. Correction par
  nodeSelector sur l'etiquette enablelb=true (noeuds web uniquement).