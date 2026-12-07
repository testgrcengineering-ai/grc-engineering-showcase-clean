
# GRC Engineering Portfolio: Private S3 on AWS

I built this lab to practise turning a security requirement into infrastructure code, testing it before deployment, and checking what was actually deployed. The example uses an AWS S3 bucket for synthetic data and a separate bucket for access logs.

The original lab used two buckets. This showcase includes the source-bucket Terraform and a standalone Rego policy tested with synthetic inputs.

## Terraform: Defining the secure configuration

Terraform defined the two buckets and their security settings. Both buckets had all four S3 Block Public Access settings enabled, server-side encryption with AES-256, and versioning. Bucket policies denied requests over plain HTTP. The lab bucket was configured to send S3 server access logs to the separate logging bucket.

## Rego and OPA: Checking the proposed change

I wrote a Rego policy to check that the four S3 Block Public Access settings were explicitly enabled. OPA evaluated synthetic inputs and proposed Terraform configurations. The tests covered permitted configurations as well as missing or disabled settings.

GitHub Actions ran the policy tests alongside Terraform validation and mock tests, Checkov scanning, and secret scanning. These checks ran without AWS credentials. They gave me evidence about the code and proposed configuration before deployment.

## Deployment: Reviewing the exact Terraform plan

A separate, manually triggered GitHub Actions workflow generated a saved Terraform plan for the first deployment. I reviewed the proposed resources and approved that specific plan before the workflow could apply it.

The combined apply and verification step reported a failure. I later checked AWS and Terraform state separately and confirmed that both buckets existed, the expected resources were recorded in state, and the expected security settings were present. The automated verification failure remained unresolved. I kept the historical workflow as a record of the deployment process.

## Risk decision: Cross-region replication

**Finding:** Checkov flagged that the lab bucket did not replicate objects to another AWS region.

**Risk:** If the source region became unavailable, the lab’s objects could be unavailable. A regional loss could also mean losing data without a separate recoverable copy.

**Decision:** I accepted this risk for 30 days for the single-region learning lab. The bucket held synthetic data that could be recreated. Versioning helped with accidental overwrites, but it did not provide recovery in another region.

**When to revisit:** Reassess before storing real business data or relying on the bucket for a workload with a regional recovery requirement. The finding stayed visible in Checkov. I documented the acceptance without suppressing the finding or giving the pipeline permission to ignore it.

## What this project demonstrates

- Defining AWS security controls in Terraform
- Testing those controls with Rego and OPA before deployment
- Requiring approval of an exact deployment plan
- Checking live configuration separately when automated verification fails
- Recording a time-limited risk decision while keeping the finding visible
