terraform {
  backend "s3" {
    bucket       = "suresh-devops-capstone-tfstate-2026"
    key          = "capstone/dev/terraform.tfstate"
    region       = "ap-south-1"
    encrypt      = true
    use_lockfile = true
  }
}