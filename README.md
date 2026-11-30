# AWS pull request preview environments

GitHub Actions packages a Python demo API and uses Terraform to deploy a Lambda function, public HTTPS URL and separate S3 state for each trusted, same-repository pull request. It checks the deployed commit via /health and comments with the URL. Closing a PR destroys its preview. Nightly and manual runs retry cleanup from the S3 state inventory.

## Setup

1. Create a private, encrypted, versioned S3 state bucket with public access blocked. Terraform uses S3 locking.
2. Create a Lambda execution role trusted by lambda.amazonaws.com. Attach AWSLambdaBasicExecutionRole for CloudWatch logging if desired.
3. Create a GitHub OIDC deploy role with audience sts.amazonaws.com and restrict its subject to repo:bdodo413/aws-pr-preview-environments:pull_request and repo:bdodo413/aws-pr-preview-environments:ref:refs/heads/main. For another repository, adjust these values and the Lambda name prefix. Limit write access to trusted collaborators, as same-repository branches can modify the workflow.
4. Grant the deploy role bucket listing, read/write/delete for previews/* state objects and locks, Lambda lifecycle and URL permissions restricted to the preview function prefix, and iam:PassRole restricted to the execution role. The AWS account must permit public Lambda URLs. Keep secrets and real data out of the demo.
5. Set repository Actions variables AWS_REGION, PREVIEW_STATE_BUCKET, PREVIEW_DEPLOY_ROLE_ARN and PREVIEW_LAMBDA_ROLE_ARN.

## Demo

Open two PRs from branches in this repository. Compare each commented URL's /health commit with its PR head. Push an update to one PR and check both URLs. Close one PR and verify its function was removed while the other still serves its commit. Close the second to finish cleanup. If cleanup fails, run the workflow manually from main to retry it.

The demo uses a Python ZIP deployment. A live run requires AWS resources and may incur charges.
