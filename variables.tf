variable "aws_region" {
  description = "Região AWS"
  type        = string
  default     = "us-east-1"
}

# se quiser mudar posso utilizar o comando: 
# terraform apply -var="aws_region=sa-east-1"

variable "jwt_secret" {
  description = "Segredo para assinar/verificar JWT"
  type        = string
  sensitive   = true
  default = "mysecret"
}