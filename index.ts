import * as aws from "@pulumi/aws";
import * as pulumi from "@pulumi/pulumi";

const stack = pulumi.getStack();

const tags = {
  IAC: "true",
};

const bucket = new aws.s3.Bucket("my-bucket", {
  bucket: `vhugo00-iac-${stack}`,
  tags,
});

const assetsBucket = new aws.s3.Bucket("my-assets-bucket", {
  bucket: `vhugo00-iac-${stack}-assets`,
  tags,
});

const ecr = new aws.ecr.Repository("my-ecr-repo", {
  name: `vhugo00-iac-${stack}-ecr`,
  imageTagMutability: "IMMUTABLE",
  imageScanningConfiguration: {
    scanOnPush: true,
  },
  tags,
});

new aws.ecr.LifecyclePolicy("my-ecr-lifecycle", {
  repository: ecr.name,
  policy: JSON.stringify({
    rules: [
      {
        rulePriority: 1,
        description: "Keep only the last 10 images",
        selection: {
          tagStatus: "any",
          countType: "imageCountMoreThan",
          countNumber: 10,
        },
        action: {
          type: "expire",
        },
      },
    ],
  }),
});

export const bucketName = bucket.id;
export const bucketArn = bucket.arn;
export const bucketRegion = bucket.region;

export const assetsBucketName = assetsBucket.id;
export const assetsBucketArn = assetsBucket.arn;

export const ecrName = ecr.name;
export const ecrRepoUrl = ecr.repositoryUrl;
