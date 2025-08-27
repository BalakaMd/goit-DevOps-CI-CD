# Comment out backend for first run - uncomment after S3 bucket is created
# terraform {
#   backend "s3" {
#     bucket         = "dmytro-balakin-terraform-state-bucket"
#     key            = "lesson-5/terraform.tfstate"
#     region         = "us-west-2"
#     dynamodb_table = "use_lockfile"
#     encrypt        = true
#   }
# }
