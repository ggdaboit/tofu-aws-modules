# tofu-aws-modules

Personal demonstration repository with reusable OpenTofu/Terraform modules for AWS infrastructure. These modules reflect patterns and practices from real-world multi-account AWS environments, sanitized for public sharing.

## Usage

```hcl
module "example" {
  source = "github.com/ggdaboit/tofu-aws-modules//modules/<module-path>?ref=<version>"
}
```

## Generating Docs

```bash
make docs
```
## Modules

| Module | Path |
|--------|------|
| get-platform-states | [./modules/get-platform-states](./modules/get-platform-states) |
| route53-domain | [./modules/route53-domain](./modules/route53-domain) |
