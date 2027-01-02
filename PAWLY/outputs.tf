output "api_url" {
  value = aws_apigatewayv2_api.http.api_endpoint
}

output "lambda_function_name" {
  value = aws_lambda_function.api.function_name
}

output "dynamodb_table_names" {
  value = {
    users    = aws_dynamodb_table.users.name
    activity = aws_dynamodb_table.activity.name
    games    = aws_dynamodb_table.games.name
    devices  = aws_dynamodb_table.devices.name
  }
}

output "lambda_artifacts_bucket_name" {
  value = aws_s3_bucket.lambda_artifacts.bucket
}

output "lambda_artifacts_bucket_arn" {
  value = aws_s3_bucket.lambda_artifacts.arn
}

output "lambda_deploy_role_name" {
  value = aws_iam_role.lambda_deploy.name
}

output "lambda_deploy_role_arn" {
  value = aws_iam_role.lambda_deploy.arn
}

output "games_bucket_name" {
  value = aws_s3_bucket.games.bucket
}

output "games_bucket_arn" {
  value = aws_s3_bucket.games.arn
}

output "games_deploy_role_name" {
  value = aws_iam_role.games_deploy.name
}

output "games_deploy_role_arn" {
  value = aws_iam_role.games_deploy.arn
}
