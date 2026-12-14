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

  # HTTPS obligatoire : toute requete en HTTP est refusee
  policy='{
    "Version": "2012-10-17",
    "Statement": [{
      "Sid": "HttpsUniquement",
      "Effect": "Deny",
      "Principal": "*",
      "Action": "s3:*",
      "Resource": ["arn:aws:s3:::BUCKET", "arn:aws:s3:::BUCKET/*"],
      "Condition": { "Bool": { "aws:SecureTransport": "false" } }
    }]
  }'
  aws s3api put-bucket-policy --bucket "$bucket" --policy "${policy//BUCKET/$bucket}"

  # Tags pour savoir a quoi sert le bucket
  aws s3api put-bucket-tagging --bucket "$bucket" \
    --tagging "TagSet=[{Key=Project,Value=heh},{Key=Env,Value=$env},{Key=Usage,Value=tfstate}]"
done

aws s3 ls
