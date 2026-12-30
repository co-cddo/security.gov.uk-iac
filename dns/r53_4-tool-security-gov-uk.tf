# tool.security.gov.uk: internal tools, e.g. Airflow. Signed with DNSSEC.
# Production tools are <tool>.tool.security.gov.uk, and others <tool>.<env>.tool.security.gov.uk,
# where <env> is test, dev or staging. Each tool's zone is delegated from this one by an NS record.

resource "aws_route53_zone" "tool-sec-gov-uk" {
  name = local.tool_domain

  tags = merge(local.default_tags, {
    "Name" : local.tool_domain,
    "Environment" : "prod"
  })

  lifecycle {
    ignore_changes = [tags]
  }
}

# Delegates tool.security.gov.uk from security.gov.uk. Both zones are in this account, so
# the name servers come from the zone.
resource "aws_route53_record" "tool-delegated-zone" {
  zone_id         = aws_route53_zone.sec-gov-uk.zone_id
  allow_overwrite = true
  name            = "tool"
  ttl             = local.standard_ttl
  type            = "NS"

  records = aws_route53_zone.tool-sec-gov-uk.name_servers
}

# Delegates airflow.dev.tool.security.gov.uk to AirflowDnsStack in PLATFORM_DATA_DEV
# (uk-gov-cyber/airflow-iac).
resource "aws_route53_record" "airflow-dev-tool-delegated-zone" {
  zone_id         = aws_route53_zone.tool-sec-gov-uk.zone_id
  allow_overwrite = true
  name            = "airflow.dev"
  ttl             = local.standard_ttl
  type            = "NS"

  records = [
    "ns-103.awsdns-12.com.",
    "ns-775.awsdns-32.net.",
    "ns-1802.awsdns-33.co.uk.",
    "ns-1477.awsdns-56.org.",
  ]
}

# Delegates airflow.tool.security.gov.uk to AirflowDnsStack in PLATFORM_DATA_PROD
# (uk-gov-cyber/airflow-iac).
resource "aws_route53_record" "airflow-tool-delegated-zone" {
  zone_id         = aws_route53_zone.tool-sec-gov-uk.zone_id
  allow_overwrite = true
  name            = "airflow"
  ttl             = local.standard_ttl
  type            = "NS"

  records = [
    "ns-1986.awsdns-56.co.uk.",
    "ns-911.awsdns-49.net.",
    "ns-1306.awsdns-35.org.",
    "ns-322.awsdns-40.com.",
  ]
}

# ==== DNSSEC ====
# Signed with the same KMS keys as security.gov.uk (kms_dnssec_security-gov-uk.tf), whose
# policy lets Route 53 sign any hosted zone in this account. Two key-signing keys, as for
# security.gov.uk, so one can be rotated while the other stays active.

resource "aws_route53_key_signing_key" "tool-primary" {
  hosted_zone_id             = aws_route53_zone.tool-sec-gov-uk.id
  key_management_service_arn = aws_kms_key.primary_dnssec_key.arn
  name                       = "${local.tool_domain}-primary"
}

# Created after the primary: Route 53 rejects a key-signing key created while another in the
# same zone is still being created, so creating both at once fails.
resource "aws_route53_key_signing_key" "tool-secondary" {
  depends_on                 = [aws_route53_key_signing_key.tool-primary]
  hosted_zone_id             = aws_route53_zone.tool-sec-gov-uk.id
  key_management_service_arn = aws_kms_key.secondary_dnssec_key.arn
  name                       = "${local.tool_domain}-secondary"
}

resource "aws_route53_hosted_zone_dnssec" "tool-sec-gov-uk" {
  depends_on = [
    aws_route53_key_signing_key.tool-primary,
    aws_route53_key_signing_key.tool-secondary
  ]
  hosted_zone_id = aws_route53_zone.tool-sec-gov-uk.id
}

# The chain of trust from security.gov.uk. Only added once the zone is signed: a DS record
# for an unsigned zone makes it fail validation for every validating resolver.
resource "aws_route53_record" "tool-ds" {
  depends_on      = [aws_route53_hosted_zone_dnssec.tool-sec-gov-uk]
  zone_id         = aws_route53_zone.sec-gov-uk.zone_id
  allow_overwrite = true
  name            = "tool"
  ttl             = local.standard_ttl
  type            = "DS"

  records = [
    aws_route53_key_signing_key.tool-primary.ds_record,
    aws_route53_key_signing_key.tool-secondary.ds_record,
  ]
}

# Where to report a vulnerability, as on security.gov.uk and nonprod.security.gov.uk.
resource "aws_route53_record" "tool-security-txt" {
  zone_id = aws_route53_zone.tool-sec-gov-uk.zone_id
  name    = "_security"
  type    = "TXT"
  ttl     = local.standard_ttl

  records = [
    "security_policy=https://vulnerability-reporting.service.security.gov.uk/.well-known/security.txt",
    "security_contact=https://vulnerability-reporting.service.security.gov.uk/submit",
    "security_contact=mailto:vulnerability-reporting@cabinetoffice.gov.uk"
  ]
}

# No email is sent from tool.security.gov.uk, so publish records that say so: SPF "-all",
# DMARC p=reject and a null MX. Without them anyone could send mail that passes as from it.
module "tool-aws-r53-parked-domain" {
  source            = "github.com/co-cddo/aws-route53-parked-govuk-domain//terraform?ref=5e85556ce417cd335c440fd1e7079bd331f443d5"
  zone_id           = aws_route53_zone.tool-sec-gov-uk.zone_id
  depends_on        = [aws_route53_zone.tool-sec-gov-uk]
  email_records     = true  # default
  webserver_records = false # default
  additional_txt_records = [
    "security_policy=https://vulnerability-reporting.service.security.gov.uk/.well-known/security.txt"
  ]
}
