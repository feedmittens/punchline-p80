#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-only
#
# Register the domain on Route 53 (asks first), then deploy the site to
# S3 + CloudFront. Run from the repo root on a machine where `aws` is logged in:
#
#   cp infra/contact.example.json infra/contact.json && vim infra/contact.json
#   ./infra/deploy.sh                # register (if needed) + deploy
#   ./infra/deploy.sh --site-only    # just re-upload site/ and invalidate
#
set -euo pipefail

DOMAIN="${DOMAIN:-punchline80.com}"
STACK="${STACK:-punchline-site}"
REGION=us-east-1                       # Route 53 Domains + CloudFront certs live here
CONTACT="infra/contact.json"
R53D=(aws route53domains --region "$REGION")

say()  { printf '\033[1m==> %s\033[0m\n' "$*"; }
die()  { printf 'error: %s\n' "$*" >&2; exit 1; }

command -v aws >/dev/null || die "aws CLI not found (sudo dnf install awscli2)"
[[ -d site && -f infra/site.yaml ]] || die "run from the repo root"
aws sts get-caller-identity --query Arn --output text >/dev/null || die "aws is not logged in"

register_domain() {
  if "${R53D[@]}" get-domain-detail --domain-name "$DOMAIN" >/dev/null 2>&1; then
    say "$DOMAIN is already registered in this account"
    return
  fi
  local avail price
  avail=$("${R53D[@]}" check-domain-availability --domain-name "$DOMAIN" --query Availability --output text)
  [[ "$avail" == AVAILABLE ]] || die "$DOMAIN is $avail"
  price=$("${R53D[@]}" list-prices --tld "${DOMAIN##*.}" \
          --query 'Prices[0].RegistrationPrice.[Price,Currency]' --output text)
  [[ -f "$CONTACT" ]] || die "fill in $CONTACT first (copy infra/contact.example.json)"
  grep -q 'REPLACE' "$CONTACT" && die "$CONTACT still has REPLACE placeholders"

  echo
  echo "  Domain:      $DOMAIN"
  echo "  Price:       $price for 1 year (charged to this AWS account)"
  echo "  Auto-renew:  on     WHOIS privacy: on"
  echo "  Also:        Route 53 hosted zone ~\$0.50/month; S3 + CloudFront usage is pennies at this size"
  echo
  read -r -p "Type 'yes' to register: " ans
  [[ "$ans" == yes ]] || die "not registered"

  local op status
  op=$("${R53D[@]}" register-domain --domain-name "$DOMAIN" --duration-in-years 1 --auto-renew \
        --admin-contact "file://$CONTACT" --registrant-contact "file://$CONTACT" --tech-contact "file://$CONTACT" \
        --privacy-protect-admin-contact --privacy-protect-registrant-contact --privacy-protect-tech-contact \
        --query OperationId --output text)
  say "registration submitted (operation $op). Check your email for the registrant verification link."
  for _ in $(seq 1 120); do
    status=$("${R53D[@]}" get-operation-detail --operation-id "$op" --query Status --output text)
    case "$status" in
      SUCCESSFUL) say "registered $DOMAIN"; return ;;
      FAILED|ERROR) die "registration $status: $("${R53D[@]}" get-operation-detail --operation-id "$op" --query Message --output text)" ;;
    esac
    sleep 30
  done
  die "still $status after an hour; re-run later and it will pick up where it left off"
}

deploy_stack() {
  local zone
  zone=$(aws route53 list-hosted-zones-by-name --dns-name "$DOMAIN" \
         --query "HostedZones[?Name=='${DOMAIN}.'].Id | [0]" --output text | sed 's#/hostedzone/##')
  [[ -n "$zone" && "$zone" != None ]] || die "no hosted zone for $DOMAIN"
  say "deploying CloudFormation stack $STACK (the certificate step can take 5-30 min)"
  aws cloudformation deploy --region "$REGION" --stack-name "$STACK" \
      --template-file infra/site.yaml --no-fail-on-empty-changeset \
      --parameter-overrides "DomainName=$DOMAIN" "HostedZoneId=$zone"
}

upload_site() {
  local bucket dist
  out() { aws cloudformation describe-stacks --region "$REGION" --stack-name "$STACK" \
          --query "Stacks[0].Outputs[?OutputKey=='$1'].OutputValue" --output text; }
  bucket=$(out Bucket); dist=$(out DistributionId)
  say "uploading site/ and templates/ to s3://$bucket"
  aws s3 sync site/ "s3://$bucket/" --delete --exclude 'templates/*'
  aws s3 sync templates/ "s3://$bucket/templates/" --delete
  aws cloudfront create-invalidation --distribution-id "$dist" --paths '/*' --query Invalidation.Id --output text >/dev/null
  say "live at https://$DOMAIN (give CloudFront a minute)"
}

if [[ "${1:-}" != --site-only ]]; then
  register_domain
  deploy_stack
fi
upload_site
