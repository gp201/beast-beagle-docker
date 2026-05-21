# Docker for BEASTv1.10.5

- Ubuntu 22.04
- Cuda 12.8
- beagle

# Requirements

- Supply AWS credentials in a file named `credentials.txt`. Ensure that the user has write access to AWS S3. This file must be of the format,

```
AWS API key
AWS secret
Region
Format
```

Example,

```
123456
abcde
us-east-1
json
```

- Keep the xml file and cron-s3-sync in the same folder before running `docker run`.

## Running on AWS

```
docker run --rm \
    --gpus all \
    -u "$(id -u):$(id -g)" \
    -v "$PWD":/data \
    beast:latest \
    beast.xml 1 1
```
