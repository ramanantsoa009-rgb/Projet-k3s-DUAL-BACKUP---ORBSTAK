# 07 - Simulation de panne de vps1 (18/12/2026)

## Protocole
- Sondes sur vps2 (tests/bascule/) : sonde-web (Umami + whoami via Traefik,
  chaque seconde) et sonde-db (une ecriture par seconde via pg-main-rw)
- Acces de secours : orb -m vps2 sudo k3s kubectl ...
- Coupure : orb stop vps1 a 10:09:01 UTC ; retour : orb start vps1 a 10:18:44 UTC
- Etats archives : tests/bascule/etat-avant.txt, etat-pendant.txt, etat-apres.txt

## Resultats
| Mesure                                   | Resultat                    |
|------------------------------------------|-----------------------------|
| Interruption du site (Umami, whoami)     | ~56 s                       |
| Interruption des ecritures PostgreSQL    | ~65 s                       |
| Promotion pg-main-2 (vps2) en primaire   | T+58 s (timeline 1 -> 2)    |
| Donnees perdues                          | 0 (446/446 lignes, test, site Umami) |
| Echecs au retour de vps1                 | 0                           |
| Intervention humaine                     | aucune                      |

## Comportements observes
- vps1 NotReady apres ~45 s : plancher de la coupure
- Coupure quasi totale (et non 50 %) : chaque requete traverse CoreDNS,
  Traefik et l'appli, chacun ayant une copie sur vps1
- Saut des numeros de sequence (446 -> 461) : reservation par paquets,
  aucune perte
- Copies de vps1 en "Terminating" (arret non confirmable) ; remplacantes
  d'Umami/whoami en "Pending" (anti-affinite + taint vps3) : normal
- Infisical recree sur vps2 apres ~5 min (tolerance par defaut 300 s)
- ArgoCD application-controller (StatefulSet) NON recree pendant la panne
- Retour de vps1 : pg-main-1 resynchronise en replique synchrone,
  primaire restee sur vps2 (pas de retour automatique)
- kubectl depuis le Mac (localhost:6443 -> vps1) indisponible pendant la panne

## Ameliorations retenues pour la production
1. Reduire la detection d'un noeud mort (reglages k3s)
2. ArgoCD en haute dispo (plusieurs copies du controleur) ou procedure
   de suppression forcee documentee
3. Tolerances de 30 s pour Infisical (et tout composant en 1 copie)
4. kubeconfig avec acces par plusieurs serveurs