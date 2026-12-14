# Journal IA

Usages de l'IA qui ont eu un impact sur le travail (consignes, section 5.4).

| Date / étape | Outil et objectif | Ce que j'en retiens | Vérifié / modifié / rejeté |
|---|---|---|---|
| 14/12 – Fiche 1 (libre) | Claude – faire le tour de l'énoncé avant de me lancer, pour savoir où ça risquait de coincer | Les noms de buckets S3 sont uniques au niveau mondial, d'où mon suffixe `vighz`. En us-east-1, `create-bucket` refuse le `LocationConstraint`. Sur Mac, `brew install terraform` installe une version trop ancienne pour `use_lockfile`. | À compléter |
| 14/12 – Fiche 1 (libre) | Claude – Verification du script d'amorçage des buckets et le `.gitignore` | On sécurise un bucket de state avec le versioning, le chiffrement et le blocage de l'accès public. Les `*.tfvars` et le `.terraform.lock.hcl` doivent rester dans Git. | À compléter |
| 14/12 – Fiche 2 | Claude – re-lecture et guidage pendant la création du composant `network` (appel du module VPC officiel, backend S3, variables, outputs), que je relis et teste ensuite | Les sous-réseaux se calculent à partir du CIDR du VPC avec `cidrsubnet`, donc seul `vpc_cidr` change entre les environnements. `single_nat_gateway` est passé tel quel au module. | À compléter |
| 14/12 – Fiche 2 | Claude / ChatGPT – debbogage et écriture partielle de certains morceaux du module `application` (security group, EC2, script Nginx) et de son appel en dev via `terraform_remote_state` | L'application lit les IDs du réseau dans le state S3 du composant `network`, sans en dépendre dans le code. L'AMI est lue dans SSM plutôt qu'écrite en dur. | À compléter |
