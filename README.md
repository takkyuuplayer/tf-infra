# tf-infra

takkyuuplayer's infrastructure

## AWS IAM Identity Center

Run `mise install --locked` to install AWS CLI v2 and Terraform.
With mise activated, set `AWS_PROFILE` to your local profile name.
Run `aws configure sso --profile "$AWS_PROFILE"` once for a new profile,
then run `aws sso login --profile "$AWS_PROFILE"` before using Terraform.

## Tool updates

The **Update mise lock** workflow runs on the first of each month at
09:00 JST and can also be run manually from main. It waits seven days
after release. When versions change, open the PR link in the run summary
to review the update branch and start CI.
