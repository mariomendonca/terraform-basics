output "sign_name" {
  value = aws_lambda_function.sign.function_name
}

output "verify_name" {
  value = aws_lambda_function.verify.function_name
}
