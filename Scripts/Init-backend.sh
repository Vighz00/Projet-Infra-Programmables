#!/bin/bash
# Cree les buckets S3 qui stockent l'etat Terraform 

set -e

for env in dev staging prod; do
  bucket="heh-tfstate-$env-vighz"
  echo "== $bucket"

  # Us-east-1, pas de --create-bucket-configuration => LocationConstraint
  aws s3api create-bucket --bucket "$bucket" --region us-east-1

  # Versioning pour revenir a un ancien etat au cas ou c'est bourbier
  aws s3api put-bucket-versioning --bucket "$bucket" \
    --versioning-configuration Status=Enabled

  # Chiffrement AES256
  aws s3api put-bucket-encryption --bucket "$bucket" \
    --server-side-encryption-configuration '{"Rules":[{"ApplyServerSideEncryptionByDefault":{"SSEAlgorithm":"AES256"}}]}'

  # ZERO acces public mouahahhaa
  aws s3api put-public-access-block --bucket "$bucket" \
    --public-access-block-configuration BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true
done

aws s3 ls