# Journal IA

Usages de l'IA qui ont eu un impact sur mon travail (consignes, section 5.4).

| Date / étape | Outil et objectif | Ce que j'en retiens | Vérifié / modifié / rejeté |
|---|---|---|---|
| 14/12 – Fiche 1 (libre) | Claude – faire le tour de l'énoncé avant de me lancer, pour savoir où ça risquait de coincer | Les noms de buckets S3 sont uniques au niveau mondial, d'où mon suffixe `vighz`. En us-east-1, `create-bucket` refuse le `LocationConstraint`. Sur Mac, `brew install terraform` installe une version trop ancienne pour `use_lockfile`. | À compléter |
| 14/12 – Fiche 1 (libre) | Claude – générer le script d'amorçage des buckets et le `.gitignore`, puis les adapter à mes conventions (noms, découpage en fonctions, mode `--check`) | On sécurise un bucket de state avec le versioning, le chiffrement, le blocage de l'accès public et l'obligation du HTTPS. Les `*.tfvars` et le `.terraform.lock.hcl` doivent rester dans Git. | À compléter |
