# Installation manual

This folder builds the Cloud Programming Task 1 webpage on AWS. The region is eu-central-1 (Frankfurt). You do not need to click through the console. Two scripts do the work.

I am Tayanana Zifamba, matriculation number 3220254.

## What you need before you start

1. Terraform 1.5 or newer. Check with `terraform version`.
2. An AWS account and credentials on this machine. The usual setup is `aws configure`. Terraform also reads `AWS_ACCESS_KEY_ID` and `AWS_SECRET_ACCESS_KEY` if those are exported.
3. Permission to create a VPC, EC2, a load balancer, Auto Scaling, CloudFront, and S3. Route 53 is only needed if you set a domain name.

From this folder, this check should print your account id:

```bash
aws sts get-caller-identity
```

## What gets created

- A VPC `10.0.0.0/16` with two public subnets and two private subnets, in two Availability Zones.
- An Internet Gateway for the public subnets.
- NAT so the private Nginx instances can download packages. By default there are two NAT Gateways, one per zone.
- An S3 gateway endpoint on the private route tables.
- A load balancer in the public subnets. Its security group allows port 80 only from CloudFront.
- Two Nginx instances to start with (minimum 2, maximum 6), in the private subnets.
- Two scaling policies: CPU at 50 percent, and 1000 requests per target on the load balancer.
- CloudFront in front of the load balancer. Viewers are redirected to HTTPS. The origin link stays HTTP.
- A private S3 bucket with encryption. It is for files, not for Terraform state.

## Run it

```bash
chmod +x deploy.sh destroy.sh
./deploy.sh
```

`deploy.sh` checks that Terraform is installed, runs `terraform init`, runs `terraform validate`, then runs `terraform apply -auto-approve`.

When it finishes, it prints outputs. Open `cloudfront_domain_name` in a browser. The page should show an instance id and an Availability Zone. The first request can take a few minutes, because the instances install Nginx on boot.

## Cheaper test run

Two NAT Gateways plus a load balancer are billed per hour. For a short test, one NAT Gateway is enough:

```bash
./deploy.sh -var single_nat_gateway=true
```

The default is `false`. Leave it false for the design that should be marked. With `true`, both private subnets share the NAT Gateway in the first public subnet. If that zone fails, both private subnets lose outbound internet.

## Optional domain

Leave this alone if you do not have a Route 53 hosted zone. To add an alias record:

```bash
./deploy.sh -var domain_name=example.com
```

`example.com` must already be a public hosted zone in the same account.

## Stop the charges

```bash
./destroy.sh
```

That runs `terraform destroy -auto-approve`. Do this when you are finished looking at the page. The NAT Gateways and the load balancer keep costing money while they exist.

## If something fails

- `Terraform is not installed`: install it, then run `./deploy.sh` again.
- `AWS credentials were not found`: run `aws configure`, then try again.
- `terraform validate` errors: the files in this folder are the source. Do not fix them in the console.
- The page returns 502 for a minute after apply: the instance is still installing Nginx. Wait and refresh. CloudFront only caches that error for 10 seconds.

## Files

| File | What it is |
| --- | --- |
| deploy.sh | init, validate, apply |
| destroy.sh | destroy |
| versions.tf | Terraform and provider versions |
| providers.tf | eu-central-1, plus a us-east-1 alias for a later certificate |
| variables.tf | Names, CIDRs, sizes, domain, single NAT switch |
| vpc.tf | VPC, subnets, gateways, routes |
| security.tf | SG-ALB and SG-Web |
| alb.tf | Load balancer, target group, listener |
| compute.tf | Nginx launch template, Auto Scaling Group, both scaling policies |
| edge.tf | S3, CloudFront, optional Route 53 record |
| outputs.tf | CloudFront domain, load balancer DNS name, VPC id, bucket name |
