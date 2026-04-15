output "public_zones" {
  description = "Public hosted zones keyed by subdomain name. Each contains subdomain, zone_id, name_servers, and acm_certificate_arn."
  value = {
    for subdomain, fqdn in local.public_zones : subdomain => {
      subdomain           = aws_route53_zone.public[subdomain].name
      zone_id             = aws_route53_zone.public[subdomain].zone_id
      name_servers        = aws_route53_zone.public[subdomain].name_servers
      acm_certificate_arn = aws_acm_certificate.public[subdomain].arn
    }
  }
}

output "private_zones" {
  description = "Private hosted zones keyed by subdomain name. Each contains subdomain, zone_id, and name_servers."
  value = {
    for subdomain, fqdn in local.private_zones : subdomain => {
      subdomain    = aws_route53_zone.private[subdomain].name
      zone_id      = aws_route53_zone.private[subdomain].zone_id
      name_servers = aws_route53_zone.private[subdomain].name_servers
    }
  }
}

output "network_route53_role_arn" {
  value       = local.network_route53_role_arn
  description = "The ARN of the IAM role in the domain account used for DNS management."
}
