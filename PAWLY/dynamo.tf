resource "aws_dynamodb_table" "users" {
  name         = "${var.dynamodb_table_prefix}-${local.table_suffixes.users}"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "firebaseUid"

  attribute {
    name = "firebaseUid"
    type = "S"
  }

  tags = local.common_tags
}

resource "aws_dynamodb_table" "activity" {
  name         = "${var.dynamodb_table_prefix}-${local.table_suffixes.activity}"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "firebaseUid"
  range_key    = "sk"

  attribute {
    name = "firebaseUid"
    type = "S"
  }

  attribute {
    name = "sk"
    type = "S"
  }

  tags = local.common_tags
}

resource "aws_dynamodb_table" "games" {
  name         = "${var.dynamodb_table_prefix}-${local.table_suffixes.games}"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "id"

  attribute {
    name = "id"
    type = "S"
  }

  tags = local.common_tags
}

resource "aws_dynamodb_table" "devices" {
  name         = "${var.dynamodb_table_prefix}-${local.table_suffixes.devices}"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "firebaseUid"
  range_key    = "tokenHash"

  attribute {
    name = "firebaseUid"
    type = "S"
  }

  attribute {
    name = "tokenHash"
    type = "S"
  }

  tags = local.common_tags
}
