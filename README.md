# AWS Infrastructure with Pulumi

A small TypeScript example of managing AWS with Pulumi: S3 and ECR resources, state stored in S3, and a GitHub Actions pipeline that previews every pull request.

## What it creates

| Resource | Name | Notes |
| --- | --- | --- |
| S3 bucket | `vhugo00-iac-<stack>` | |
| S3 bucket | `vhugo00-iac-<stack>-assets` | |
| ECR repository | `vhugo00-iac-<stack>-ecr` | Immutable tags, scan on push |
| ECR lifecycle policy | | Keeps the 10 most recent images |

The ECR repository receives the image built by [upload-server](https://github.com/vHugo00/upload-server).

## Pipeline

| Event | What happens |
| --- | --- |
| Pull request to `main` | `pulumi preview`, with the result posted as a comment |
| Push to `main` | `pulumi up` |
| Manual `Pulumi Destroy` workflow | `pulumi destroy`, after typing `stg` to confirm |

## Using it in your own account

You need Node.js 24, pnpm 11 or later, the Pulumi CLI, and the AWS CLI with credentials configured. These resources may generate costs in your AWS account.

### 1. Fork and rename

S3 bucket names are unique across all of AWS, so replace `vhugo00-iac` with your own prefix in:

- `index.ts`
- `Pulumi.yaml`
- `.github/workflows/main.yml`, `pr.yaml` and `destroy.yml`

Then delete the `encryptionsalt` line from `Pulumi.stg.yaml`. It belongs to the original stack.

### 2. Create the state bucket

It lives outside Pulumi, so that a `destroy` never deletes the state itself.

```bash
export STATE_BUCKET="<your-prefix>-state"

aws s3api create-bucket --bucket "$STATE_BUCKET" --region us-east-1

aws s3api put-bucket-versioning --bucket "$STATE_BUCKET" \
  --versioning-configuration Status=Enabled

aws s3api put-public-access-block --bucket "$STATE_BUCKET" \
  --public-access-block-configuration \
  BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true
```

### 3. Create the stack

```bash
export PULUMI_CONFIG_PASSPHRASE="<a strong passphrase>"
pnpm install
pulumi stack init stg --secrets-provider passphrase
pulumi preview --stack stg
pulumi up --stack stg
```

Commit the updated `Pulumi.stg.yaml`. The `encryptionsalt` it contains is not the passphrase, and the pipeline needs it.

### 4. Configure GitHub

Add these secrets in Settings > Secrets and variables > Actions:

- `AWS_ACCESS_KEY_ID`
- `AWS_SECRET_ACCESS_KEY`
- `PULUMI_CONFIG_PASSPHRASE`

Use an IAM user limited to S3 and ECR, never the root account.

## Migrating state from Pulumi Cloud to S3

[`scripts/migrate-state.sh`](scripts/migrate-state.sh) creates the state bucket, exports the stack from Pulumi Cloud and imports it into S3. It stops if the stack already exists there, and leaves the original untouched. Edit the variables at the top before running it:

```bash
export PULUMI_CONFIG_PASSPHRASE="<a strong passphrase>"
./scripts/migrate-state.sh
```

## Removing resources

To remove one resource, delete its code from `index.ts` and open a pull request. The preview shows what will be deleted, and merging applies it.

To remove everything, run the `Pulumi Destroy` workflow. Empty the buckets and the ECR repository first, since AWS refuses to delete them with content.

## License

[MIT](LICENSE)
