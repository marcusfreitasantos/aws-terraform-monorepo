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
}
