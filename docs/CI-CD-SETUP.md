# CI/CD Setup Guide

## Overview

This project supports multiple CI/CD platforms with Docker-based pipelines:

- GitHub Actions
- GitLab CI
- Jenkins
- CircleCI
- Azure Pipelines

## Quick Setup

### 1. GitHub Actions

**Required Secrets:**
- `KAGGLE_USERNAME`
- `KAGGLE_KEY`

**Setup:**
1. Go to repository Settings → Secrets and variables → Actions
2. Add the required secrets
3. Push to main branch to trigger pipeline

**Workflow:** `.github/workflows/docker-ci.yml`

### 2. GitLab CI

**Required Variables:**
- `KAGGLE_USERNAME`
- `KAGGLE_KEY`
- `CI_REGISTRY_USER` (auto-provided)
- `CI_REGISTRY_PASSWORD` (auto-provided)

**Setup:**
1. Go to Settings → CI/CD → Variables
2. Add the required variables
3. Push to main branch

**Configuration:** `.gitlab-ci.yml`

### 3. Jenkins

**Required Credentials:**
- `docker-hub-credentials` (username/password)
- `kaggle-api-credentials` (username/password)

**Setup:**
1. Install Docker Pipeline plugin
2. Add credentials in Jenkins
3. Create pipeline from SCM
4. Point to Jenkinsfile

**Configuration:** `Jenkinsfile`

### 4. CircleCI

**Required Environment Variables:**
- `KAGGLE_USERNAME`
- `KAGGLE_KEY`
- `DOCKER_USERNAME`
- `DOCKER_PASSWORD`

**Setup:**
1. Connect repository to CircleCI
2. Add environment variables in project settings
3. Push to trigger build

**Configuration:** `.circleci/config.yml`

### 5. Azure Pipelines

**Required Variables:**
- `KAGGLE_USERNAME`
- `KAGGLE_KEY`

**Required Service Connection:**
- Docker Hub connection

**Setup:**
1. Create new pipeline
2. Select repository
3. Use existing YAML
4. Add variables and service connection

**Configuration:** `.azure-pipelines.yml`

## Pipeline Stages

All pipelines follow similar stages:

### 1. Test
- Syntax validation
- Code quality checks
- Docker build verification

### 2. Build
- Build all Docker images
- Tag with commit SHA
- Cache layers for speed

### 3. Train (main branch only)
- Run training job
- Save artifacts
- Generate reports

### 4. Deploy (main branch only)
- Push images to registry
- Tag as latest
- Deploy to environment

## Local CI Testing

Test CI pipeline locally:

```bash
# Run full CI pipeline
make ci-pipeline

# Or individual steps
make ci-build
make ci-test
make ci-train
make ci-inference
```

## Docker Registry Setup

### Docker Hub

```bash
# Login
docker login

# Tag and push
docker tag yolo-training:prod username/yolo-training:latest
docker push username/yolo-training:latest
```

### GitHub Container Registry

```bash
# Login
echo $GITHUB_TOKEN | docker login ghcr.io -u USERNAME --password-stdin

# Tag and push
docker tag yolo-training:prod ghcr.io/username/yolo-training:latest
docker push ghcr.io/username/yolo-training:latest
```

### GitLab Container Registry

```bash
# Login
docker login registry.gitlab.com

# Tag and push
docker tag yolo-training:prod registry.gitlab.com/username/project:latest
docker push registry.gitlab.com/username/project:latest
```

## Environment Variables

### Required for Training
- `KAGGLE_USERNAME`: Your Kaggle username
- `KAGGLE_KEY`: Your Kaggle API key

### Optional
- `EPOCHS`: Number of training epochs (default: 60)
- `IMAGE_SIZE`: Input image size (default: 512)
- `BATCH_SIZE`: Training batch size (default: 32)
- `DEVICE`: GPU device or 'cpu' (default: 0)

## Secrets Management

### GitHub Actions
```yaml
env:
  KAGGLE_USERNAME: ${{ secrets.KAGGLE_USERNAME }}
  KAGGLE_KEY: ${{ secrets.KAGGLE_KEY }}
```

### GitLab CI
```yaml
variables:
  KAGGLE_USERNAME: $KAGGLE_USERNAME
  KAGGLE_KEY: $KAGGLE_KEY
```

### Jenkins
```groovy
environment {
  KAGGLE_CREDENTIALS = credentials('kaggle-api-credentials')
}
```

## Artifacts

### Training Artifacts
- Model weights (best.pt, last.pt)
- Training logs
- Metrics and plots
- Configuration files

### Test Artifacts
- Test results
- Coverage reports
- Lint reports

## Caching

### Docker Layer Caching
- Speeds up builds significantly
- Enabled in all CI configurations
- Uses BuildKit when available

### Dependency Caching
- Python packages cached
- Reduces installation time
- Invalidated on requirements.txt change

## Troubleshooting

### Build Failures

**Issue:** Docker build fails
```bash
# Check Dockerfile syntax
docker build --target base .

# Check for missing files
ls -la scripts/
```

**Issue:** Out of disk space
```bash
# Clean up Docker
docker system prune -af
```

### Training Failures

**Issue:** Kaggle credentials not working
```bash
# Verify credentials locally
docker run --rm -e KAGGLE_USERNAME=xxx -e KAGGLE_KEY=xxx \
  yolo-training:train --dataset test/dataset --nc 1 --names test
```

**Issue:** Out of memory
```bash
# Reduce batch size
--batch 8  # Instead of 32
```

### Deployment Failures

**Issue:** Cannot push to registry
```bash
# Check login
docker login

# Verify image exists
docker images | grep yolo-training
```

## Best Practices

1. **Use secrets** for credentials
2. **Cache Docker layers** for speed
3. **Run tests** before training
4. **Tag images** with commit SHA
5. **Clean up** old artifacts
6. **Monitor resources** during training
7. **Use GPU** for faster training
8. **Backup models** after training

## Monitoring

### GitHub Actions
- View workflow runs in Actions tab
- Download artifacts from completed runs
- Check logs for errors

### GitLab CI
- View pipelines in CI/CD → Pipelines
- Download artifacts from job page
- Monitor resource usage

### Jenkins
- View build history
- Access console output
- Download artifacts from build page

## Support

For CI/CD issues:
1. Check pipeline logs
2. Verify secrets/credentials
3. Test locally with `make ci-pipeline`
4. Review platform-specific documentation
5. Open issue with logs
