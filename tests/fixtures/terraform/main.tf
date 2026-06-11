# Minimal Terraform fixture for tfsec scanning tests
resource "aws_s3_bucket" "example" {
  bucket = "my-test-bucket"
}
