locals {
  sign_files_hash = filesha256("${path.module}/functions/sign/index.js")
  sign_pkg_hash   = filesha256("${path.module}/functions/sign/package.json")
}

resource "null_resource" "sign_npm" {
  triggers = {
    code = local.sign_files_hash
    pkg  = local.sign_pkg_hash
  }
  provisioner "local-exec" {
    working_dir = "${path.module}/functions/sign"
    # use npm install (sem lockfile) ou `npm ci` se você tiver package-lock.json
    command = "npm install --omit=dev"
  }
}

data "archive_file" "sign_zip" {
  type        = "zip"
  source_dir  = "${path.module}/functions/sign"
  output_path = "${path.module}/build/sign.zip"
  depends_on  = [null_resource.sign_npm]
}

resource "aws_lambda_function" "sign" {
  function_name    = "tf-jwt-sign"
  role             = aws_iam_role.lambda_role.arn
  runtime          = "nodejs20.x"
  handler          = "index.handler"
  filename         = data.archive_file.sign_zip.output_path
  source_code_hash = data.archive_file.sign_zip.output_base64sha256
  timeout          = 5

  environment {
    variables = {
      JWT_SECRET = var.jwt_secret
    }
  }
}
