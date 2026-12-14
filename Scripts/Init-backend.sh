#!/bin/bash
# Cree les buckets S3 qui stockent le state Terraform (dev, staging, prod).
# A lancer une seule fois, avant le premier "terraform init".
set -e

for env in dev staging prod; do
  bucket="heh-tfstate-$env-vighz"
  echo "== $bucket"

  # En us-east-1, pas de --create-bucket-configuration (LocationConstraint)
  aws s3api create-bucket --bucket "$bucket" --region us-east-1

  # Versioning : permet de revenir a une ancienne version du state
  aws s3api put-bucket-versioning --bucket "$bucket" \
    --versioning-configuration Status=Enabled

  # Chiffrement par defaut
  aws s3api put-bucket-encryption --bucket "$bucket" \
    --server-side-encryption-configuration '{"Rules":[{"ApplyServerSideEncryptionByDefault":{"SSEAlgorithm":"AES256"}}]}'

  # Aucun acces public
  aws s3api put-public-access-block --bucket "$bucket" \
    --public-access-block-configuration BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true
done

aws s3 ls
