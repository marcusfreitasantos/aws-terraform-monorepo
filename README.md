# AWS Terraform monorepo

This repository holds Terraform for independent AWS projects. Each project lives in its own folder and is applied separately.

## Layout

```
.
├── README.md
├── .gitignore
├── saeb/          # SAEB Students Report
└── PAWLY/         # Pawly API production
```

There are no shared Terraform modules yet. Add a new project as another top-level folder with its own root module.

## Projects

| Project | Path | Docs |
| --- | --- | --- |
| SAEB Students Report | [`saeb/`](saeb/) | [`saeb/README.md`](saeb/README.md) |
| Pawly | [`PAWLY/`](PAWLY/) | [`PAWLY/README.md`](PAWLY/README.md) |

## Working with a project

Run Terraform from the project folder, not from the repository root:

```bash
cd saeb
terraform init
terraform plan -var-file=dev.tfvars -out=tfplan
terraform apply "tfplan"
```

Pawly production:

```bash
cd PAWLY
terraform init
terraform plan -var-file=prd.tfvars -out=tfplan
```

State, backends, and provider configuration stay inside the project folder. This restructure does not change remote state.
