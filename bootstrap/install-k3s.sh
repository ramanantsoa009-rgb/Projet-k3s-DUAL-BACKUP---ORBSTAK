#!/usr/bin/env bash
# ==================================================================
# Labo k3s HA - Installation de k3s (mode "server") sur un noeud.
#
# Usage (en root sur le noeud) :
#   sudo env K3S_TOKEN=<jeton> bash install-k3s.sh <vps1|vps2|vps3> [lab|prod]
#
# Ordre obligatoire : vps1 d'abord (il cree le cluster), puis vps2, puis vps3.
# ==================================================================

# Arret immediat en cas d'erreur, de variable non definie ou d'echec
# dans un pipe : evite un noeud installe a moitie.
set -euo pipefail

# --- Parametres -----------------------------------------------------
# 1er argument : nom du noeud (obligatoire).
NODE="${1:?Indiquer le nom du noeud : vps1, vps2 ou vps3}"

# 2e argument : environnement (lab par defaut, prod pour les VPS).
ENV="${2:-lab}"

# Dossier du script : permet de retrouver les configs
# quel que soit le dossier depuis lequel on le lance.
DIR="$(cd "$(dirname "$0")" && pwd)"

# Jeton secret commun aux 3 noeuds, fourni par variable d'environnement.
# Jamais ecrit dans le depot.
: "${K3S_TOKEN:?La variable K3S_TOKEN est obligatoire}"

# Version EXACTE de k3s, identique sur tous les noeuds.
# Relevee lors de l'installation de vps1 (labo).
# A changer ici, et seulement ici, lors d'une mise a jour planifiee.
VERSION="${K3S_VERSION:-v1.37.3+k3s1}"

CONFIG_SRC="$DIR/$ENV/config-$NODE.yaml"

# --- Verification ---------------------------------------------------
if [[ ! -f "$CONFIG_SRC" ]]; then
  echo "ERREUR : configuration introuvable : $CONFIG_SRC" >&2
  exit 1
fi

# --- Installation ---------------------------------------------------
echo ">> Noeud : $NODE | Environnement : $ENV | Version k3s : $VERSION"

# Place la configuration la ou k3s la lit au demarrage.
# Droits 0600 : lisible uniquement par root.
install -d -m 0755 /etc/rancher/k3s
install -m 0600 "$CONFIG_SRC" /etc/rancher/k3s/config.yaml

# Script officiel k3s, avec la version exacte (et non un canal)
# pour que tous les noeuds soient strictement identiques.
# Il telecharge le binaire, cree le service systemd "k3s"
# et demarre le noeud en mode server (API + etcd).
curl -sfL https://get.k3s.io \
  | INSTALL_K3S_VERSION="$VERSION" K3S_TOKEN="$K3S_TOKEN" sh -s - server

# Version reellement installee, pour controle.
echo ">> OK : $NODE installe - $(k3s --version | head -1)"