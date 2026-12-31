resource "aws_cloudwatch_log_group" "lambda" {
  name              = "/aws/lambda/${local.name_prefix}-api"
  retention_in_days = 14
  tags              = local.common_tags
}

resource "aws_lambda_function" "api" {
  function_name = "${local.name_prefix}-api"

  filename         = local.lambda_package
  source_code_hash = filebase64sha256(local.lambda_package)

  role          = aws_iam_role.lambda.arn
  handler       = local.lambda_handler
  runtime       = local.lambda_runtime
  architectures = [local.lambda_arch]
  timeout       = var.lambda_timeout
  memory_size   = var.lambda_memory_size

  layers = [local.lwa_layer_arn]

  environment {
    variables = {
      PORT                           = local.lambda_port
      AWS_LWA_PORT                   = local.lambda_port
      AWS_LAMBDA_EXEC_WRAPPER        = "/opt/bootstrap"
      DYNAMODB_TABLE_PREFIX          = var.dynamodb_table_prefix
      GOOGLE_APPLICATION_CREDENTIALS = var.google_application_credentials
      S3_BUCKET_LAMBDA_ARTIFACTS     = aws_s3_bucket.lambda_artifacts.bucket
    }
  }

  lifecycle {
    ignore_changes = [
      filename,
      source_code_hash,
    ]
  }

  depends_on = [
    aws_cloudwatch_log_group.lambda,
    aws_iam_role_policy_attachment.lambda_basic,
    aws_iam_role_policy.lambda_dynamodb,
    aws_iam_role_policy.lambda_health_s3,
  ]

  tags = local.common_tags
}

resource "aws_lambda_permission" "api_gateway" {
  statement_id  = "AllowExecutionFromAPIGateway"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.api.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_apigatewayv2_api.http.execution_arn}/*/*"
}
