#!/usr/bin/env bash
#
# Init-backend.sh
# ----------------
# Prepare les buckets S3 qui vont contenir le state Terraform
# (1 bucket par environnement : dev, staging, prod).
#
# A lancer une seule fois avant le premier "terraform init" :
# le backend doit exister avant que Terraform puisse s'en servir,
# il ne peut donc pas etre cree par Terraform lui-meme.
#
#   ./Scripts/Init-backend.sh                -> les 3 environnements
#   ./Scripts/Init-backend.sh dev            -> seulement dev
#   ./Scripts/Init-backend.sh --check        -> affiche juste l'etat des buckets
#
# On peut le relancer sans risque : un bucket qui existe deja n'est
# pas recree, sa config de securite est juste re-appliquee.

set -euo pipefail

REGION="us-east-1"
PREFIXE="heh-tfstate"
PSEUDO="vighz"        # les noms S3 sont uniques au monde -> suffixe perso
ENVS_PAR_DEFAUT=(dev staging prod)

nom_bucket() { echo "${PREFIXE}-$1-${PSEUDO}"; }

ok()   { printf '   [ok] %s\n' "$1"; }
info() { printf '\n>> %s\n' "$1"; }

# --- 0. Les identifiants du Learner Lab sont-ils encore valides ? ------
verifier_session() {
  if ! aws sts get-caller-identity --output text > /dev/null 2>&1; then
    echo "Session AWS invalide ou expiree -> relancer le lab et recopier les credentials." >&2
    exit 1
  fi
}

# --- 1. Creation du bucket (si absent) ---------------------------------
creer() {
  local b="$1"
  if aws s3api head-bucket --bucket "$b" > /dev/null 2>&1; then
    ok "deja present"
    return
  fi
  # us-east-1 = region par defaut de S3 : surtout PAS de LocationConstraint ici
  aws s3api create-bucket --bucket "$b" --region "$REGION" > /dev/null
  aws s3api wait bucket-exists --bucket "$b"
  ok "cree"
}

# --- 2. Securisation ----------------------------------------------------
securiser() {
  local b="$1" env="$2"

  # Versioning : on peut revenir a un ancien state si le courant est abime
  aws s3api put-bucket-versioning --bucket "$b" \
    --versioning-configuration Status=Enabled
  ok "versioning"

  # Chiffrement au repos (SSE-S3)
  aws s3api put-bucket-encryption --bucket "$b" \
    --server-side-encryption-configuration \
    '{"Rules":[{"ApplyServerSideEncryptionByDefault":{"SSEAlgorithm":"AES256"},"BucketKeyEnabled":true}]}'
  ok "chiffrement AES256"

  # Aucun acces public possible
  aws s3api put-public-access-block --bucket "$b" \
    --public-access-block-configuration \
    BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true
  ok "acces public bloque"

  # Refus de toute requete en HTTP (le state ne circule qu'en HTTPS)
  local policy
  policy=$(cat <<JSON
{
  "Version": "2012-10-17",
  "Statement": [{
    "Sid": "HttpsUniquement",
    "Effect": "Deny",
    "Principal": "*",
    "Action": "s3:*",
    "Resource": ["arn:aws:s3:::${b}", "arn:aws:s3:::${b}/*"],
    "Condition": { "Bool": { "aws:SecureTransport": "false" } }
  }]
}
JSON
)
  aws s3api put-bucket-policy --bucket "$b" --policy "$policy"
  ok "HTTPS obligatoire"

  aws s3api put-bucket-tagging --bucket "$b" --tagging \
    "TagSet=[{Key=Project,Value=heh},{Key=Env,Value=${env}},{Key=Usage,Value=tfstate}]"
  ok "tags"
}

# --- 3. Etat des buckets -----------------------------------------------
etat() {
  local b="$1" v c p
  if ! aws s3api head-bucket --bucket "$b" > /dev/null 2>&1; then
    printf '   %-28s ABSENT\n' "$b"
    return
  fi
  v=$(aws s3api get-bucket-versioning --bucket "$b" --query Status --output text)
  c=$(aws s3api get-bucket-encryption --bucket "$b" \
      --query 'ServerSideEncryptionConfiguration.Rules[0].ApplyServerSideEncryptionByDefault.SSEAlgorithm' --output text)
  p=$(aws s3api get-public-access-block --bucket "$b" \
      --query 'PublicAccessBlockConfiguration.BlockPublicPolicy' --output text)
  printf '   %-28s versioning=%-8s chiffrement=%-7s public_bloque=%s\n' "$b" "$v" "$c" "$p"
}

# ------------------------------------------------------------------------
verifier_session

if [[ "${1:-}" == "--check" ]]; then
  info "Etat des buckets de state"
  for e in "${ENVS_PAR_DEFAUT[@]}"; do etat "$(nom_bucket "$e")"; done
  exit 0
fi

if [[ $# -gt 0 ]]; then envs=("$@"); else envs=("${ENVS_PAR_DEFAUT[@]}"); fi

for e in "${envs[@]}"; do
  case "$e" in
    dev|staging|prod) ;;
    *) echo "Environnement inconnu : $e (attendu : dev, staging ou prod)" >&2; exit 1 ;;
  esac
  b=$(nom_bucket "$e")
  info "$b"
  creer "$b"
  securiser "$b" "$e"
done

info "Recapitulatif"
for e in "${envs[@]}"; do etat "$(nom_bucket "$e")"; done
