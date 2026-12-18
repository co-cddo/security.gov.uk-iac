resource "aws_route53_record" "email-echo-delegated-zone" {
  zone_id         = aws_route53_zone.sec-gov-uk.zone_id
  allow_overwrite = true
  name            = "email-echo.service"
  ttl             = local.standard_ttl
  type            = "NS"

  records = [
    "ns-183.awsdns-22.com.",
    "ns-1337.awsdns-39.org.",
    "ns-960.awsdns-56.net.",
    "ns-1927.awsdns-48.co.uk.",
  ]
}

resource "aws_route53_record" "email-echo-prod-ds" {
  zone_id         = aws_route53_zone.sec-gov-uk.zone_id
  allow_overwrite = true
  name            = "email-echo.service"
  ttl             = local.standard_ttl
  type            = "DS"

  records = [
    "65372 13 2 7B850E34D3A8E6BBEF4DA36A489AC3DEA6A386FC43EE353AF9E0D149AF7D9550"
  ]
}

resource "aws_route53_record" "bimi-delegated-zone" {
  zone_id         = aws_route53_zone.sec-gov-uk.zone_id
  allow_overwrite = true
  name            = "bimi.service"
  ttl             = local.standard_ttl
  type            = "NS"

  records = [
    "ns-1605.awsdns-08.co.uk.",
    "ns-1032.awsdns-01.org.",
    "ns-658.awsdns-18.net.",
    "ns-470.awsdns-58.com.",
  ]
}

resource "aws_route53_record" "bimi-prod-ds" {
  zone_id         = aws_route53_zone.sec-gov-uk.zone_id
  allow_overwrite = true
  name            = "bimi.service"
  ttl             = local.standard_ttl
  type            = "DS"

  records = [
    "43783 13 2 494910309BB5F7EA8236E63189944EE89AB67448A28E4BE6B07CB3DD4E594DC4"
  ]
}

resource "aws_route53_record" "vuln-report-delegated-zone" {
  zone_id         = aws_route53_zone.sec-gov-uk.zone_id
  allow_overwrite = true
  name            = "vulnerability-reporting.service"
  ttl             = local.standard_ttl
  type            = "NS"

  records = [
    "ns-557.awsdns-05.net.",
    "ns-150.awsdns-18.com.",
    "ns-1263.awsdns-29.org.",
    "ns-1925.awsdns-48.co.uk.",
  ]
}

resource "aws_route53_record" "vrs-prod-ds" {
  zone_id         = aws_route53_zone.sec-gov-uk.zone_id
  allow_overwrite = true
  name            = "vulnerability-reporting.service"
  ttl             = local.standard_ttl
  type            = "DS"

  records = [
    "37860 13 2 2B28EA32FA36024F07E92A7471EB42B389F0DF6447BC71FED0F2125628F7867F"
  ]
}

resource "aws_route53_record" "vuln-scan-delegated-zone" {
  zone_id         = aws_route53_zone.sec-gov-uk.zone_id
  allow_overwrite = true
  name            = "vulnerability-scanning.service"
  ttl             = local.standard_ttl
  type            = "NS"

  records = [
    "ns-1505.awsdns-60.org.",
    "ns-1738.awsdns-25.co.uk.",
    "ns-862.awsdns-43.net.",
    "ns-434.awsdns-54.com.",
  ]
}

resource "aws_route53_record" "sso-delegated-zone" {
  zone_id         = aws_route53_zone.sec-gov-uk.zone_id
  allow_overwrite = true
  name            = "sso.service"
  ttl             = local.standard_ttl
  type            = "NS"

  records = [
    "ns-1246.awsdns-27.org.",
    "ns-124.awsdns-15.com.",
    "ns-932.awsdns-52.net.",
    "ns-1747.awsdns-26.co.uk.",
  ]
}

# DS for the sso.service zone, managed by the Internal Access (sso-service) team.
# Two KSKs: an active key and a pre-published standby, so an emergency KSK
# switch needs no change here. Coordinate with that team before changing these.
resource "aws_route53_record" "sso-prod-ds" {
  zone_id         = aws_route53_zone.sec-gov-uk.zone_id
  allow_overwrite = true
  name            = "sso.service"
  ttl             = local.standard_ttl
  type            = "DS"

  records = [
    "25851 13 2 CCC248E15056FF6540B13E89614F74B1DF12B37849C4B0F218CA6F5A2CA93533", # prod_sso_primary
    "3942 13 2 BBAAA203A563AACF755142DBC5D6935B9E082A83B2076EFCC3A821EB83165A1A",  # prod_sso_secondary (standby)
  ]
}

# -------------
# GC3: Internet listener zones
resource "aws_route53_record" "internet-listener-delegated-zone" {
  zone_id         = aws_route53_zone.sec-gov-uk.zone_id
  allow_overwrite = true
  name            = "ad61b93ac2c54be4a5320e9d32a3daad.service"
  ttl             = local.standard_ttl
  type            = "NS"

  records = [
    "ns-703.awsdns-23.net.",
    "ns-1257.awsdns-29.org.",
    "ns-1728.awsdns-24.co.uk.",
    "ns-323.awsdns-40.com.",
  ]
}
resource "aws_route53_record" "ingest-delegated-zone" {
  zone_id         = aws_route53_zone.sec-gov-uk.zone_id
  allow_overwrite = true
  name            = "ingest.service"
  ttl             = local.standard_ttl
  type            = "NS"

  records = [
    "ns-1036.awsdns-01.org.",
    "ns-881.awsdns-46.net.",
    "ns-1983.awsdns-55.co.uk.",
    "ns-111.awsdns-13.com.",
  ]
}
# -------------

resource "aws_route53_record" "webcaf-delegated-zone" {
  zone_id         = aws_route53_zone.sec-gov-uk.zone_id
  allow_overwrite = true
  name            = "webcaf.service"
  ttl             = local.standard_ttl
  type            = "NS"

  records = [
    "ns-1454.awsdns-53.org",
    "ns-1756.awsdns-27.co.uk",
    "ns-69.awsdns-08.com",
    "ns-788.awsdns-34.net",
  ]
}

# Dharshana stack test
resource "aws_route53_record" "webcaf-ds-test" {
 zone_id         = aws_route53_zone.sec-gov-uk.zone_id
 allow_overwrite = true
 name            = "dsv2.dev.webcaf.service"
 ttl             = local.standard_ttl
 type            = "DS"

 records = [
   "53958 13 2 5F267FA1E9E09E2A5B0680101978FA992AEFDCED908A6B100A9AAE8796D9599C"
 ]
}

resource "aws_route53_record" "webcaf-ds" {
 zone_id         = aws_route53_zone.sec-gov-uk.zone_id
 allow_overwrite = true
 name            = "webcaf.service"
 ttl             = local.standard_ttl
 type            = "DS"

 records = [
   "34281 13 2 FAF3BDBCBE6BD156AFE43442F1CE64539CEDE355DAFC94B5D932EBD265216E2B"
 ]
}

# -------------

resource "aws_route53_record" "opencti-delegated-zone" {
  zone_id         = aws_route53_zone.sec-gov-uk.zone_id
  allow_overwrite = true
  name            = "opencti.service"
  ttl             = local.standard_ttl
  type            = "NS"

  records = [
    "ns-1625.awsdns-11.co.uk.",
    "ns-441.awsdns-55.com.",
    "ns-1187.awsdns-20.org.",
    "ns-552.awsdns-05.net."
  ]
}

resource "aws_route53_record" "gcu-delegated-zone" {
  zone_id         = aws_route53_zone.sec-gov-uk.zone_id
  allow_overwrite = true
  name            = "gcu.service"
  ttl             = local.standard_ttl
  type            = "NS"

  records = [
    "ns-95.awsdns-11.com.",
    "ns-2010.awsdns-59.co.uk.",
    "ns-934.awsdns-52.net.",
    "ns-1026.awsdns-00.org."
  ]
}

resource "aws_route53_record" "litellm-prod-delegated-zone" {
  zone_id         = aws_route53_zone.sec-gov-uk.zone_id
  allow_overwrite = true
  name            = "litellm.service"
  ttl             = local.standard_ttl
  type            = "NS"

  records = [
    "ns-108.awsdns-13.com.",
    "ns-1242.awsdns-27.org.",
    "ns-1745.awsdns-26.co.uk.",
    "ns-950.awsdns-54.net."
  ]
}
