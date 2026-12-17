# Haute dispo des composants systeme

## Traefik (entree HTTP/HTTPS)
- 2 copies (vps1 + vps2) via HelmChartConfig : platform/traefik/helmchartconfig.yaml
- nodeSelector enablelb=true : uniquement sur les noeuds web

## CoreDNS (DNS interne du cluster)
- k3s ne gere plus CoreDNS : fichier coredns.yaml.skip sur les 3 noeuds
  orb -m vpsX sudo touch /var/lib/rancher/k3s/server/manifests/coredns.yaml.skip
- Correctif applique : platform/coredns/coredns-ha-patch.yaml
  kubectl -n kube-system patch deployment coredns --type strategic \
    --patch-file platform/coredns/coredns-ha-patch.yaml
- PDB : platform/coredns/pdb.yaml
- Placement : zones hebergeur-1 et hebergeur-2 (jamais vps3)
- ATTENTION : la version de CoreDNS (1.15.0) n'est plus mise a jour
  automatiquement par k3s. A verifier a chaque mise a jour de k3s.

## Lecon commune
Traefik et CoreDNS fournis par k3s TOLERENT le taint control-plane.
Un taint ne suffit pas : il faut aussi imposer OU ils doivent tourner.

## Composants non doubles (non critiques pour la bascule)
- metrics-server, local-path-provisioner : 1 copie, repartent en quelques minutes.