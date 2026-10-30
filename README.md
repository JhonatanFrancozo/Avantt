# Avantt

Infra deployment
----------------
There are 4 CloudFormation templates in this repo (Network, Security, Storage, Compute). To deploy them in the correct order and with sane defaults, use the helper script:

  NAME_TAG=grupo-01 KEY_NAME=<your-keypair> DB_PASSWORD=<rds-password> [EXISTING_INSTANCE_PROFILE_NAME=<instance-profile-name>] ./scripts/deploy-all-stacks.sh

Notes:
- The scripts fix the AWS region to us-east-1 (this is the expected region for the templates' AZ defaults). If you need another region, you must edit the templates and AZ parameters accordingly.
- If you already have an IAM Instance Profile for your LabRole, provide its name in EXISTING_INSTANCE_PROFILE_NAME so the compute stack will reuse it instead of creating a new EC2 role/profile.
- The compute deploy will set a DeployToken timestamp to force the LaunchTemplate/ASG rolling update so EC2 instances pull the latest container images.
