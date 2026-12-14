# Day 1 – ClaimDesk Docker Implementation and Optimization

## 1. Introduction

In today’s session, I worked on the ClaimDesk project in order to complete my Scaler training program. The core focus was running the application inside a Docker container and shrinking its size while enhancing security.

## 2. Creating the EC2 Instance

To start off, I created an Ubuntu EC2 instance in AWS and then accessed it. I installed Docker on the instance and cloned the project from GitHub.

Commands used:

```bash
curl -fsSL [https://get.docker.com](https://get.docker.com) -o get-docker.sh
sudo sh get-docker.sh
git clone [https://github.com/ayushrajsd/k-square-learner-repo](https://github.com/ayushrajsd/k-square-learner-repo) ~/fde
cd fde/claims-app
```

## 3. Creating the Original Docker Image

First, I analyzed the Dockerfile through `cat Dockerfile`. It was built using the base image `python:3.12`, copied all files in the application directory, ran the necessary python package installations, and then started the server using Uvicorn listening on port 8000.

Next, I created the original docker image and verified its size.

```bash
docker build -t claim .
docker images
```

Size of the original image was **1.75 GB**.

## 4. Optimize the Dockerfile

Firstly, I have modified the Dockerfile after creating the first image to make it lightweight and secure.

The Python image is modified from `python:3.12` to `python:3.12-slim`. The multi-stage build process has been implemented to create a build image that installs the dependencies and then builds an application image by copying the necessary application files.

Also, I have created a user with name `appuser`, and ran the application as a non-root user. Furthermore, the port 8000 and the health check to check the running status of the application have been configured.

The above changes help to optimize the Docker image and make it ready for production.

## 5. Create the .dockerignore File

I have created the `.dockerignore` file to exclude the unnecessary files from being included in the Docker build context.

The following files have been added into the file:

```plaintext
.git
tests/
k8s/
__pycache__/
*.pyc
```

It helps to exclude the unnecessary files from the build context.

## 6. Build Optimized Docker Image

Once the above Dockerfile modifications and creation of the `.dockerignore` file are done, the optimized Docker image is created using the following command:

```bash
docker build -t claimdesk:day1 .
```

Next, I verified the size of the image.

```bash
docker images
```

The optimized Docker image size is **252 MB**.

## 7. Verification of the Non-Root User

The following command helped me to find out if the container is running with a non-root user.

```bash
docker run --rm claimdesk:day1 whoami
```

The output was:

```plaintext
appuser
```

Hence, it is evident that the container is running with the `appuser` rather than the `root` user.

## 8. Image Size Comparison

| Image | Size |
|---|---|
| Original image | 1.75 GB |
| Optimized image | 252 MB |

The optimization has decreased the image size by around **85.6%**. Hence, the optimized image is much smaller compared to the original image.

## 9. Push the Image to Docker Hub

After optimizing the image, I logged in to the Docker Hub.

```bash
docker login
```

Next, I tagged the image with the name of the Docker Hub repository.

```bash
docker tag claimdesk:day1 vedamunipally/claimdesk:day1
```

Finally, I uploaded the optimized image to Docker Hub.

```bash
docker push vedamunipally/claimdesk:day1
```

Here, the optimized image is available at my Docker Hub account.

## 10. Pushing the Notes to GitHub

I created a `notes.md` file where I have written about the procedure followed while completing the task, including the steps involved in the Docker setup, image optimization, comparing the image sizes, and Docker Hub.

I added my changes to the Git repository.

## 11. What Did I Learn

From this task, I have learned how to install Docker on an Ubuntu EC2 instance, how to clone GitHub repository, how to build Docker images, and how to check their sizes.

In addition to that, I have also learned how to minimize image sizes by using a slim base image and multi-stage builds, how to ignore unnecessary files with .dockerignore, how to configure a non-root user, how to set up a health check, and how to push a Docker image to Docker Hub.

This task made me learn how efficient Docker image optimization is.