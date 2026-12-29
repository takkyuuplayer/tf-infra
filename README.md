# tf-infra

takkyuuplayer's infrastructure

## AWS IAM Identity Center

Run `mise install --locked` to install AWS CLI v2 and Terraform.
With mise activated, set `AWS_PROFILE` to your local profile name.
Run `aws configure sso --profile "$AWS_PROFILE"` once for a new profile,
then run `aws sso login --profile "$AWS_PROFILE"` before using Terraform.
