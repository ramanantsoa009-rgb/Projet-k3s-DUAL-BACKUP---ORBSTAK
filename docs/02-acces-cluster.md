# 02 - Acces au cluster depuis le poste d'administration

## Principe
Le fichier d'acces (kubeconfig) donne un acces ADMINISTRATEUR complet.
Il est stocke HORS du depot : ~/.k3s-lab/kubeconfig (droits 600).
Le .gitignore bloque tout fichier kubeconfig*.

## Procedure (labo OrbStack)
1. Recuperer le fichier depuis vps1 :
   orb -m vps1 sudo cat /etc/rancher/k3s/k3s.yaml > ~/.k3s-lab/kubeconfig
   chmod 600 ~/.k3s-lab/kubeconfig
2. Renommer le contexte :
   kubectl --kubeconfig ~/.k3s-lab/kubeconfig config rename-context default k3s-lab
3. Charger automatiquement :
   echo 'export KUBECONFIG=~/.k3s-lab/kubeconfig' >> ~/.zshrc
4. Tester : kubectl get nodes

## Particularite du labo
- Le Mac ne joint pas directement les IP des VM (192.168.139.x) :
  "No route to host", malgre une route via bridge100.
  Cause probable : permission macOS "Reseau local" de l'application de terminal.
- Contournement : OrbStack transfere localhost:6443 vers une VM.
  Le kubeconfig garde donc server: https://127.0.0.1:6443
  (127.0.0.1 est deja accepte par le certificat k3s).
- Limite : ce transfert vise une seule VM. Pendant la simulation de
  panne, passer par une autre VM : orb -m vps2 sudo k3s kubectl ...

## En production
- server: https://<IP_publique_VPS1>:6443
- Port 6443 ouvert UNIQUEMENT pour l'IP du poste d'administration
  et les IP des 2 autres VPS.