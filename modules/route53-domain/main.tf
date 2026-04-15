data "aws_caller_identity" "current" {}

locals {
  current_account_id       = data.aws_caller_identity.current.account_id
  network_route53_role_arn = "arn:aws:iam::${var.domain_account_id}:role/${var.domain_account_role_name}"

  # Zone name maps
  subdomain_zones = {
    for subdomain in var.subdomains :
    subdomain => "${trimspace(subdomain)}.${var.domain_name}"
  }

  # Conditional maps per mode
  public_zones = var.enable_public_zones ? local.subdomain_zones : {}
  private_zones = var.enable_private_zones ? {
    for subdomain, fqdn in local.subdomain_zones :
    subdomain => "internal.${fqdn}"
  } : {}

  current_account_zone_ids = var.enable_public_zones ? (
    data.aws_route53_zones.current_account_zones[0].ids != null ?
    toset(data.aws_route53_zones.current_account_zones[0].ids) :
    toset([])
  ) : toset([])

  existing_record_domains = var.enable_public_zones ? [
    for record in data.aws_route53_records.existing_records[0].resource_record_sets :
    trimsuffix(record.name, ".")
    if contains(["NS", "A"], record.type) && record.name != data.aws_route53_zone.base_hosted_zone[0].name
  ] : []

  current_account_domain_names = toset([
    for zone_id in local.current_account_zone_ids :
    trimsuffix(data.aws_route53_zone.current_account_zones[zone_id].name, ".")
  ])

  public_zone_conflicts = {
    for subdomain, fqdn in local.public_zones :
    subdomain => (
      anytrue([
        for domain in local.existing_record_domains :
        domain == fqdn || endswith(domain, ".${fqdn}")
      ]) &&
      !contains(local.current_account_domain_names, fqdn)
    )
  }
}

# --- Validations ---

resource "terraform_data" "zone_mode_validation" {
  lifecycle {
    precondition {
      condition     = var.enable_public_zones || var.enable_private_zones
      error_message = "At least one of enable_public_zones or enable_private_zones must be true."
    }
  }
}

resource "terraform_data" "private_zone_vpc_validation" {
  count = var.enable_private_zones ? 1 : 0

  lifecycle {
    precondition {
      condition     = var.vpc_id != null
      error_message = "vpc_id is required when enable_private_zones is true."
    }
  }
}

# --- Data sources ---

data "aws_route53_zone" "base_hosted_zone" {
  count    = var.enable_public_zones ? 1 : 0
  provider = aws.network_route53_role
  name     = var.domain_name
}

data "aws_route53_records" "existing_records" {
  count    = var.enable_public_zones ? 1 : 0
  provider = aws.network_route53_role
  zone_id  = data.aws_route53_zone.base_hosted_zone[0].id
}

data "aws_route53_zones" "current_account_zones" {
  count = var.enable_public_zones ? 1 : 0
}

data "aws_route53_zone" "current_account_zones" {
  for_each = local.current_account_zone_ids
  zone_id  = each.value
}

# --- Public zones ---

resource "terraform_data" "public_domain_conflict_validation" {
  for_each = local.public_zones

  lifecycle {
    precondition {
      condition     = !local.public_zone_conflicts[each.key] || var.intentional_domain_takeover
      error_message = "Subdomain '${each.value}' already has NS or A records in the parent zone. If this domain transfer is intentional, set intentional_domain_takeover=true."
    }
  }
}

resource "aws_route53_zone" "public" {
  for_each = local.public_zones

  name = each.value

  depends_on = [terraform_data.public_domain_conflict_validation]
}

resource "aws_route53_record" "public_ns" {
  for_each = local.public_zones

  provider = aws.network_route53_role
  zone_id  = data.aws_route53_zone.base_hosted_zone[0].id
  name     = each.value
  type     = "NS"
  ttl      = 172800
  records  = aws_route53_zone.public[each.key].name_servers
}

resource "aws_route53_record" "public_txt" {
  for_each = local.public_zones

  provider = aws.network_route53_role
  zone_id  = data.aws_route53_zone.base_hosted_zone[0].id
  name     = each.value
  type     = "TXT"
  ttl      = 300
  records  = ["account_id=${local.current_account_id}"]
}

resource "aws_acm_certificate" "public" {
  for_each = local.public_zones

  domain_name       = "*.${each.value}"
  validation_method = "DNS"

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_route53_record" "public_domain_validation" {
  for_each = merge([
    for subdomain, fqdn in local.public_zones : {
      for dvo in aws_acm_certificate.public[subdomain].domain_validation_options :
      "${subdomain}/${dvo.domain_name}" => {
        subdomain = subdomain
        name      = dvo.resource_record_name
        record    = dvo.resource_record_value
        type      = dvo.resource_record_type
      }
    }
  ]...)

  allow_overwrite = true
  name            = each.value.name
  records         = [each.value.record]
  ttl             = 60
  type            = each.value.type
  zone_id         = aws_route53_zone.public[each.value.subdomain].zone_id
}

resource "aws_acm_certificate_validation" "public" {
  for_each = local.public_zones

  certificate_arn = aws_acm_certificate.public[each.key].arn
  validation_record_fqdns = [
    for k, record in aws_route53_record.public_domain_validation : record.fqdn
    if startswith(k, "${each.key}/")
  ]
}

# --- Private zones ---

resource "aws_route53_zone" "private" {
  for_each = local.private_zones

  name = each.value

  vpc {
    vpc_id = var.vpc_id
  }

  depends_on = [terraform_data.private_zone_vpc_validation]
}
