locals {
  verify_files_hash = filesha256("${path.module}/functions/verify/index.js")
  verify_pkg_hash   = filesha256("${path.module}/functions/verify/package.json")
}

resource "null_resource" "verify_npm" {
  triggers = {
    code = local.verify_files_hash
    pkg  = local.verify_pkg_hash
  }
  provisioner "local-exec" {
    working_dir = "${path.module}/functions/verify"
    command     = "npm install --omit=dev"
  }
}

data "archive_file" "verify_zip" {
  type        = "zip"
  source_dir  = "${path.module}/functions/verify"
  output_path = "${path.module}/build/verify.zip"
  depends_on  = [null_resource.verify_npm]
}

resource "aws_lambda_function" "verify" {
  function_name    = "tf-jwt-verify"
  role             = aws_iam_role.lambda_role.arn
  runtime          = "nodejs20.x"
  handler          = "index.handler"
  filename         = data.archive_file.verify_zip.output_path
  source_code_hash = data.archive_file.verify_zip.output_base64sha256
  timeout          = 5

  environment {
    variables = {
      JWT_SECRET = var.jwt_secret
    }
  }
}
