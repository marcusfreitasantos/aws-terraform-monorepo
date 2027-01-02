locals {
  common_tags = {
    Project     = "pawly"
    Environment = "prd"
    ManagedBy   = "terraform"
    Owner       = "Marcus Freitas"
  }

  name_prefix = "pawly-prd"

  table_suffixes = {
    users    = "users"
    games    = "games"
    devices  = "devices"
    activity = "activity"
  }

  lambda_package = "${path.module}/lambda-placeholder.zip"
  lambda_runtime = "nodejs24.x"
  lambda_handler = "run.sh"
  lambda_port    = "3000"
  lambda_arch    = "x86_64"
  lwa_layer_arn  = "arn:aws:lambda:${var.aws_region}:753240598075:layer:LambdaAdapterLayerX86:30"

  github_oidc_host = "token.actions.githubusercontent.com"
  # pawly-api was created after 2026-07-15, so GitHub emits the immutable sub claim.
  github_oidc_sub = "repo:marcusfreitasantos@67168606/pawly-api@1514423243:ref:refs/heads/main"
  # pawly-games was created after 2026-07-15, so GitHub emits the immutable sub claim.
  github_games_oidc_sub = "repo:marcusfreitasantos@67168606/pawly-games@1521384219:ref:refs/heads/main"
}
