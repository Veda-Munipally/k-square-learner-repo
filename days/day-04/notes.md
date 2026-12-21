# Day 4 - Managing Application with ClaimDesk on Docker & Kubernetes

## What I have done today

In today’s work, I focused on the ClaimDesk application, where I tried managing application using Docker and Kubernetes on AWS EC2 instances.

Some activities that I did were building and pushing Docker images with tag v1 and v2, deploying ClaimDesk in my Kubernetes cluster, testing GET API, verifying application pods and Kubernetes self-healing through deletion of one of the pods.

Apart from this, I focused on accessing the application through port forwarding and debugging Kubernetes connection issues.

## Environment

- Cloud Platform: AWS
- Kubernetes control-plane Node: kmaster
- Kubernetes worker Node: kworker
- Kubernetes version: v1.36.8
- Application: ClaimDesk
- Docker Hub Repository: vedamunipally/claimdesk
- Container port for application: 8000
- ClaimDesk Service: claimdesk
- ClaimDesk Service type: ClusterIP
- ClaimDesk Service port: 80
- Database: PostgreSQL

The Kubernetes cluster had two nodes: kmaster and kworker. Both nodes were in the Ready state.

## Task 1 – Build and publish Docker images

I built and published two Docker image tags using the ClaimDesk application that I developed in an earlier assignment.

The Repository was:

`vedamunipally/claimdesk`

The Image Tags were:

- v1 – representing the original version of the application.
- v2 – representing the updated version of the application.

I examined the images by running:

```bash
docker images
```

Afterwards, I pushed both tags on Docker Hub using:

```bash
docker push $DOCKERHUB_USER/claimdesk:v1

docker push $DOCKERHUB_USER/claimdesk:v2
```

And the two pushes were successful.

The output displayed the following digest for both tags:

`sha256:20c482c9c58ee456e76bbc1e71d76a6d88dd440920fa70525bebcb6e02740db2`

For both images, I observed the same image ID, which is 20c482c9c58e, with a size of approximately 252 MB.

**Important observation:** Even though I was able to push both tags, they both shared the same digest. Hence, I have to confirm whether v2 contains the necessary application code modification before I can conclude that the two images are different.

### What I learned

Docker images include the application and its dependencies. Although different image tags can be used to distinguish images, it does not mean that their underlying applications have different code.

## Task 2 – Create and confirm application versions

This task involves modifying the GET /claims endpoint in v2 such that claim descriptions appear in lowercase.

In case a claim description appears as:

`Car Driving Damaged`

Then the expected output in v2 would be:

`car driving damaged`

V1 is expected to leave the description in its initial form.

I pushed both image tags, but based on my Docker output, both image tags are pointing to the same image digest. Thus, I have not yet confirmed that v2 has the lowercase-description modification.

The confirmation is to test the two versions of the application and check the GET /claims output.

### What I have learned

It is important to test for both image tag and behavior of an application when doing versioning. A successful Docker push does not confirm functionality update.

## Task 3 – Deploying ClaimDesk using Kubernetes

I logged into the control-plane machine of Kubernetes and navigated to the application directory.

```bash
sudo su

cd /home/ubuntu/k-square-learner-repo/claims-app/
```

I configured kubectl to use the Kubernetes admin configuration:

```bash
export KUBECONFIG=/etc/kubernetes/admin.conf
```

I listed the Kubernetes nodes:

```bash
kubectl get nodes
```

Output:

```text
NAME      STATUS   ROLES           AGE    VERSION
kmaster   Ready    control-plane   128m   v1.36.8
kworker   Ready    <none>          115m   v1.36.8
```

Both the nodes were ready for running workloads.

I listed the ClaimDesk Pods:

```bash
kubectl get pods -l app=claimdesk
```

Output:

```text
NAME                             READY   STATUS              RESTARTS       AGE
claimdesk-76c7c9977c-4rjz8       2/2     Running             0              26s
claimdesk-76c7c9977c-pb5xq       2/2     Running             0              26s
```

There were two ClaimDesk Pods running.

I listed the Deployment:

```bash
kubectl get deployment claimdesk
```

Output:

```text
NAME        READY   UP-TO-DATE   AVAILABLE
claimdesk   2/2     2            2
```

It showed that there were two available application replicas in the Deployment.

I verified the Services too:

```bash
kubectl get svc
```

The following services were listed:

- claimdesk – ClusterIP service on port 80.
- postgres – ClusterIP service on port 5432.
- kubernetes – Kubernetes API service.

The ClaimDesk application was set up with a ConfigMap called claimdesk-config and a Secret named claimdesk-secret for its environment variables and database connection information.

### What I learned

A Deployment in Kubernetes controls the number of application replicas. The pods contain application containers, and the Service is used to access the application.

ConfigMaps and Secrets help to separate the application configuration and sensitive information from the application image.

## Task 4 – Test the ClaimDesk API

I tested the GET /claims using curl.

The application could be reached via localhost port 8080 during the time when port-forwarding was active.

I performed the following command:

```bash
curl -i http://localhost:8080/claims
```

The result was the following:

```text
HTTP/1.1 200 OK
content-type: application/json
```

And I received the following claim from the API:

```json
[
  {
    "policy_number": "MM-POL-10234",
    "customer_name": "Priya Nair",
    "claim_type": "motor",
    "amount": "45000.00",
    "description": "Test claim for Kubernetes",
    "id": 1,
    "status": "submitted"
  }
]
```

I also formatted the JSON output for better readability:

```bash
curl -s http://localhost:8080/claims | python3 -m json.tool
```

This command printed the formatted JSON claim info.

It means that the GET endpoint works successfully and provides claims data.

### What I have learned

The GET endpoint returns claim information from the application. If the response code is 200, it means that the request was successfully performed and JSON object contains information about the returned claim.

## Task 5 – Working with the rolling update

The task asked to upgrade ClaimDesk Deployment to v2.

I tried to perform the following action:

```bash
kubectl set image deployment/claimdesk \
  claimdesk=$DOCKERHUB_USER/claimdesk:v2
```

I also tried to check the process of the rollout:

```bash
kubectl rollout status deployment/claimdesk --timeout=180s
```

These commands did not work because kubectl tried to connect to localhost:8080 instead of the Kubernetes API server.

The error was:

```text
The connection to the server localhost:8080 was refused
```

Afterwards, I exported the Kubernetes configuration and successfully checked the cluster.

This is the command I used to check the Deployment image:

```bash
kubectl get deployment claimdesk \
  -o jsonpath='{.spec.template.spec.containers[*].image}'
echo
```

On one occasion, the Deployment image output was:

`vedamunipally/claimdesk:v2`

However, in a subsequent Pod description, the image tag was vedamunipally/claimdesk:v1. As such, I still have to verify the Deployment state.

### What I learned

In a rolling update, the image used by the Deployment is changed. In turn, the Kubernetes will roll out new Pods replacing the old ones.

To test the application after an update, I first have to verify that the rollout is completed.

## Task 6 – Rollback work

As per the assignment requirements, I should rollback the application from v2 to v1.

### Rollback Command

```bash
kubectl rollout undo deployment/claimdesk
```

The progress of the rollout can be tracked using:

```bash
kubectl rollout status deployment/claimdesk
```

From my observation, the image state of Deployment and Pod was not always showing the same version while doing troubleshooting. As a result, I have to ensure that there was a successful rollback and the GET /claims returns the original description format.

### What I learned

Revision history for Deployments is maintained by Kubernetes and can help in rolling back to an earlier revision of the Deployment. Post-rollback, I have to confirm the current image being used and re-test the application.

## Task 7 – Practice manual scaling

For the given task, I had to manually change the replicas of the ClaimDesk.

Commands for manual scaling:

### Scale up to five replicas

```bash
kubectl scale deployment claimdesk --replicas=5

kubectl get pods -l app=claimdesk
```

### Scale down to 1 replica

```bash
kubectl scale deployment claimdesk --replicas=1

kubectl get pods -l app=claimdesk
```

### Scale up to 3 replicas

```bash
kubectl scale deployment claimdesk --replicas=3

kubectl get pods -l app=claimdesk
```

I have to obtain the actual outputs indicating 5, 1, and 3 ready replicas in order to provide proof for this task.

### What I learned

Scaling alters the required number of application replicas. Kubernetes tries to keep the number of replicas equal to the requested one by creating or deleting Pods accordingly.

## Task 8 – Kubernetes self-healing demonstration

In order to test Kubernetes self-healing capability, I deleted one of the ClaimDesk Pods.

First, I verified the number of Pods:

```bash
kubectl get pods -l app=claimdesk
```

There were two Pods under the Deployment.

Next, I deleted one Pod based on its actual name:

```bash
kubectl delete pod claimdesk-78bf6b4457-2scz7
```

Output:

```text
pod "claimdesk-78bf6b4457-2scz7" deleted from default namespace
```

Afterwards, I verified the Deployment:

```bash
kubectl get deployment claimdesk
```

Result:

```text
NAME        READY   UP-TO-DATE   AVAILABLE
claimdesk   2/2     2            2
```

Then, I verified the Pods again:

```bash
kubectl get pods -l app=claimdesk -o wide
```

Result:

```text
NAME                         READY   STATUS    RESTARTS
claimdesk-78bf6b4457-79d8t   1/1     Running   0
claimdesk-78bf6b4457-j6ltw   1/1     Running   1
```

The deleted Pod was replaced by another Pod called claimdesk-78bf6b4457-79d8t.

The new Pod was running on kworker, and the Deployment was back at two available replicas.

This proved that Kubernetes creates a replacement Pod after deleting one of the application Pods.

### Failure and Restart of the Container

The task also involves checking the /admin/crash endpoint and noting down the container restart.

I found that one Pod of ClaimDesk has a restart count of 1. I have not been able to capture the exact command and output of the restart initiated because of the /admin/crash endpoint.

I need to do that separately.

### Key learnings

Deletion of the Pod leads Kubernetes to create another Pod to make up for the required replica count.

However, container restart is something else as it involves restarting a failed container within a Pod without having to create another Pod altogether.

## Important commands used

### Checking of the Kubernetes Cluster

```bash
export KUBECONFIG=/etc/kubernetes/admin.conf

kubectl get nodes
kubectl get pods -l app=claimdesk
kubectl get deployment claimdesk
kubectl get svc
```

### Examine the Deployment image

```bash
kubectl get deployment claimdesk \
-o jsonpath='{.spec.template.spec.containers[*].image}'

echo
```

### Testing the API

```bash
curl -i http://localhost:8080/claims

curl -s http://localhost:8080/claims | python3 -m json.tool
```

### Deployment Image update

```bash
kubectl set image deployment/claimdesk \
claimdesk=$DOCKERHUB_USER/claimdesk:v2

kubectl rollout status deployment/claimdesk --timeout=180s
```

### Examining Deployment history and rollback

```bash
kubectl rollout history deployment/claimdesk

kubectl rollout undo deployment/claimdesk

kubectl rollout status deployment/claimdesk
```

### Scaling the Deployment

```bash
kubectl scale deployment claimdesk --replicas=5

kubectl scale deployment claimdesk --replicas=1

kubectl scale deployment claimdesk --replicas=3
```

### Pods replacement test

```bash
kubectl get pods -l app=claimdesk

kubectl delete pod POD_NAME

kubectl get pods -l app=claimdesk -o wide
```

### Inspect a Pod and its container status

```sql
kubectl describe pod POD_NAME

kubectl get pods -l app=claimdesk
```

## Screenshot Evidence

Docker hub repository having v1 and v2 images: Illustration of both image tags within the vedamunipally/claimdesk repository.

Deployment of version v1 successfully: Illustration of ClaimDesk Deployment using v1 version with two replicas being up and ready.

Rolling update of v1 to v2 version successfully: Illustration of image update command along with successful rollout status.

Difference in API response of v1 and v2 versions: Illustration of original claim description within v1 version and lowercase claim description within v2 version.

Rollback from v2 version to v1 version successfully: Illustration of rollback operation and the Deployment reverted back to v1.

Scaling of number of replicas from 2 to 5 and from 5 to 1: Illustration of successful scaling up and down operations.

Automated recovery from Pod deletion and application container failure: Illustration of Kubernetes automatically recovering from Pod deletion and failing application container.

## Things to be cautious about

- In case kubectl tries to establish a connection with localhost:8080 and fails, I should verify my Kubernetes configuration through export KUBECONFIG=/etc/kubernetes/admin.conf.
- When a local port is busy, I should make sure that a previous port forward process was stopped before choosing another port.
- I should wait for the Deployment rollout to complete before I test the application after updating.
- I should not rely on different digests of a Docker image but check whether there is a difference in the code.
- I should verify the image of the current Deployment both before and after the rollback.
- I should refrain from adding any passwords, Secret keys, and other sensitive credentials in my screenshots.
- I should not make assumptions about data persistence without verifying the configuration of the PostgreSQL storage.

## Final outcome

As part of this assignment, I published the ClaimDesk Docker image tags, confirmed my Kubernetes cluster, ensured the application API returned claims data, examined the Deployment and the Pods, as well as showed the automatic replacement of the Pod when it was deleted.

I also got practice in troubleshooting kubectl connectivity and identifying the image used by a Deployment or Pod.

What I have learned from this assignment is that Kubernetes is not just about running containers but also ensures that replicas are maintained, application updates and rollbacks are done in a controlled way, and that deleted Pods are automatically replaced.

For me to finish the assignment evidence, I need to confirm the change in the lowercase-description for v2, show a successful rolling update and rollback, show the required replica count, and a container restart due to crash endpoint.
# Day 4 - Managing Application with ClaimDesk on Docker & Kubernetes

## What I have done today

In today’s work, I focused on the ClaimDesk application, where I tried managing application using Docker and Kubernetes on AWS EC2 instances.

Some activities that I did were building and pushing Docker images with tag v1 and v2, deploying ClaimDesk in my Kubernetes cluster, testing GET API, verifying application pods and Kubernetes self-healing through deletion of one of the pods.

Apart from this, I focused on accessing the application through port forwarding and debugging Kubernetes connection issues.

## Environment

- Cloud Platform: AWS
- Kubernetes control-plane Node: kmaster
- Kubernetes worker Node: kworker
- Kubernetes version: v1.36.8
- Application: ClaimDesk
- Docker Hub Repository: vedamunipally/claimdesk
- Container port for application: 8000
- ClaimDesk Service: claimdesk
- ClaimDesk Service type: ClusterIP
- ClaimDesk Service port: 80
- Database: PostgreSQL

The Kubernetes cluster had two nodes: kmaster and kworker. Both nodes were in the Ready state.

## Task 1 – Build and publish Docker images

I built and published two Docker image tags using the ClaimDesk application that I developed in an earlier assignment.

The Repository was:

`vedamunipally/claimdesk`

The Image Tags were:

- v1 – representing the original version of the application.
- v2 – representing the updated version of the application.

I examined the images by running:

```bash
docker images
```

Afterwards, I pushed both tags on Docker Hub using:

```bash
docker push $DOCKERHUB_USER/claimdesk:v1

docker push $DOCKERHUB_USER/claimdesk:v2
```

And the two pushes were successful.

The output displayed the following digest for both tags:

`sha256:20c482c9c58ee456e76bbc1e71d76a6d88dd440920fa70525bebcb6e02740db2`

For both images, I observed the same image ID, which is 20c482c9c58e, with a size of approximately 252 MB.

**Important observation:** Even though I was able to push both tags, they both shared the same digest. Hence, I have to confirm whether v2 contains the necessary application code modification before I can conclude that the two images are different.

### What I learned

Docker images include the application and its dependencies. Although different image tags can be used to distinguish images, it does not mean that their underlying applications have different code.

## Task 2 – Create and confirm application versions

This task involves modifying the GET /claims endpoint in v2 such that claim descriptions appear in lowercase.

In case a claim description appears as:

`Car Driving Damaged`

Then the expected output in v2 would be:

`car driving damaged`

V1 is expected to leave the description in its initial form.

I pushed both image tags, but based on my Docker output, both image tags are pointing to the same image digest. Thus, I have not yet confirmed that v2 has the lowercase-description modification.

The confirmation is to test the two versions of the application and check the GET /claims output.

### What I have learned

It is important to test for both image tag and behavior of an application when doing versioning. A successful Docker push does not confirm functionality update.

## Task 3 – Deploying ClaimDesk using Kubernetes

I logged into the control-plane machine of Kubernetes and navigated to the application directory.

```bash
sudo su

cd /home/ubuntu/k-square-learner-repo/claims-app/
```

I configured kubectl to use the Kubernetes admin configuration:

```bash
export KUBECONFIG=/etc/kubernetes/admin.conf
```

I listed the Kubernetes nodes:

```bash
kubectl get nodes
```

Output:

```text
NAME      STATUS   ROLES           AGE    VERSION
kmaster   Ready    control-plane   128m   v1.36.8
kworker   Ready    <none>          115m   v1.36.8
```

Both the nodes were ready for running workloads.

I listed the ClaimDesk Pods:

```bash
kubectl get pods -l app=claimdesk
```

Output:

```text
NAME                             READY   STATUS              RESTARTS       AGE
claimdesk-76c7c9977c-4rjz8       2/2     Running             0              26s
claimdesk-76c7c9977c-pb5xq       2/2     Running             0              26s
```

There were two ClaimDesk Pods running.

I listed the Deployment:

```bash
kubectl get deployment claimdesk
```

Output:

```text
NAME        READY   UP-TO-DATE   AVAILABLE
claimdesk   2/2     2            2
```

It showed that there were two available application replicas in the Deployment.

I verified the Services too:

```bash
kubectl get svc
```

The following services were listed:

- claimdesk – ClusterIP service on port 80.
- postgres – ClusterIP service on port 5432.
- kubernetes – Kubernetes API service.

The ClaimDesk application was set up with a ConfigMap called claimdesk-config and a Secret named claimdesk-secret for its environment variables and database connection information.

### What I learned

A Deployment in Kubernetes controls the number of application replicas. The pods contain application containers, and the Service is used to access the application.

ConfigMaps and Secrets help to separate the application configuration and sensitive information from the application image.

## Task 4 – Test the ClaimDesk API

I tested the GET /claims using curl.

The application could be reached via localhost port 8080 during the time when port-forwarding was active.

I performed the following command:

```bash
curl -i http://localhost:8080/claims
```

The result was the following:

```text
HTTP/1.1 200 OK
content-type: application/json
```

And I received the following claim from the API:

```json
[
  {
    "policy_number": "MM-POL-10234",
    "customer_name": "Priya Nair",
    "claim_type": "motor",
    "amount": "45000.00",
    "description": "Test claim for Kubernetes",
    "id": 1,
    "status": "submitted"
  }
]
```

I also formatted the JSON output for better readability:

```bash
curl -s http://localhost:8080/claims | python3 -m json.tool
```

This command printed the formatted JSON claim info.

It means that the GET endpoint works successfully and provides claims data.

### What I have learned

The GET endpoint returns claim information from the application. If the response code is 200, it means that the request was successfully performed and JSON object contains information about the returned claim.

## Task 5 – Working with the rolling update

The task asked to upgrade ClaimDesk Deployment to v2.

I tried to perform the following action:

```bash
kubectl set image deployment/claimdesk \
  claimdesk=$DOCKERHUB_USER/claimdesk:v2
```

I also tried to check the process of the rollout:

```bash
kubectl rollout status deployment/claimdesk --timeout=180s
```

These commands did not work because kubectl tried to connect to localhost:8080 instead of the Kubernetes API server.

The error was:

```text
The connection to the server localhost:8080 was refused
```

Afterwards, I exported the Kubernetes configuration and successfully checked the cluster.

This is the command I used to check the Deployment image:

```bash
kubectl get deployment claimdesk \
  -o jsonpath='{.spec.template.spec.containers[*].image}'
echo
```

On one occasion, the Deployment image output was:

`vedamunipally/claimdesk:v2`

However, in a subsequent Pod description, the image tag was vedamunipally/claimdesk:v1. As such, I still have to verify the Deployment state.

### What I learned

In a rolling update, the image used by the Deployment is changed. In turn, the Kubernetes will roll out new Pods replacing the old ones.

To test the application after an update, I first have to verify that the rollout is completed.

## Task 6 – Rollback work

As per the assignment requirements, I should rollback the application from v2 to v1.

### Rollback Command

```bash
kubectl rollout undo deployment/claimdesk
```

The progress of the rollout can be tracked using:

```bash
kubectl rollout status deployment/claimdesk
```

From my observation, the image state of Deployment and Pod was not always showing the same version while doing troubleshooting. As a result, I have to ensure that there was a successful rollback and the GET /claims returns the original description format.

### What I learned

Revision history for Deployments is maintained by Kubernetes and can help in rolling back to an earlier revision of the Deployment. Post-rollback, I have to confirm the current image being used and re-test the application.

## Task 7 – Practice manual scaling

For the given task, I had to manually change the replicas of the ClaimDesk.

Commands for manual scaling:

### Scale up to five replicas

```bash
kubectl scale deployment claimdesk --replicas=5

kubectl get pods -l app=claimdesk
```

### Scale down to 1 replica

```bash
kubectl scale deployment claimdesk --replicas=1

kubectl get pods -l app=claimdesk
```

### Scale up to 3 replicas

```bash
kubectl scale deployment claimdesk --replicas=3

kubectl get pods -l app=claimdesk
```

I have to obtain the actual outputs indicating 5, 1, and 3 ready replicas in order to provide proof for this task.

### What I learned

Scaling alters the required number of application replicas. Kubernetes tries to keep the number of replicas equal to the requested one by creating or deleting Pods accordingly.

## Task 8 – Kubernetes self-healing demonstration

In order to test Kubernetes self-healing capability, I deleted one of the ClaimDesk Pods.

First, I verified the number of Pods:

```bash
kubectl get pods -l app=claimdesk
```

There were two Pods under the Deployment.

Next, I deleted one Pod based on its actual name:

```bash
kubectl delete pod claimdesk-78bf6b4457-2scz7
```

Output:

```text
pod "claimdesk-78bf6b4457-2scz7" deleted from default namespace
```

Afterwards, I verified the Deployment:

```bash
kubectl get deployment claimdesk
```

Result:

```text
NAME        READY   UP-TO-DATE   AVAILABLE
claimdesk   2/2     2            2
```

Then, I verified the Pods again:

```bash
kubectl get pods -l app=claimdesk -o wide
```

Result:

```text
NAME                         READY   STATUS    RESTARTS
claimdesk-78bf6b4457-79d8t   1/1     Running   0
claimdesk-78bf6b4457-j6ltw   1/1     Running   1
```

The deleted Pod was replaced by another Pod called claimdesk-78bf6b4457-79d8t.

The new Pod was running on kworker, and the Deployment was back at two available replicas.

This proved that Kubernetes creates a replacement Pod after deleting one of the application Pods.

### Failure and Restart of the Container

The task also involves checking the /admin/crash endpoint and noting down the container restart.

I found that one Pod of ClaimDesk has a restart count of 1. I have not been able to capture the exact command and output of the restart initiated because of the /admin/crash endpoint.

I need to do that separately.

### Key learnings

Deletion of the Pod leads Kubernetes to create another Pod to make up for the required replica count.

However, container restart is something else as it involves restarting a failed container within a Pod without having to create another Pod altogether.

## Important commands used

### Checking of the Kubernetes Cluster

```bash
export KUBECONFIG=/etc/kubernetes/admin.conf

kubectl get nodes
kubectl get pods -l app=claimdesk
kubectl get deployment claimdesk
kubectl get svc
```

### Examine the Deployment image

```bash
kubectl get deployment claimdesk \
-o jsonpath='{.spec.template.spec.containers[*].image}'

echo
```

### Testing the API

```bash
curl -i http://localhost:8080/claims

curl -s http://localhost:8080/claims | python3 -m json.tool
```

### Deployment Image update

```bash
kubectl set image deployment/claimdesk \
claimdesk=$DOCKERHUB_USER/claimdesk:v2

kubectl rollout status deployment/claimdesk --timeout=180s
```

### Examining Deployment history and rollback

```bash
kubectl rollout history deployment/claimdesk

kubectl rollout undo deployment/claimdesk

kubectl rollout status deployment/claimdesk
```

### Scaling the Deployment

```bash
kubectl scale deployment claimdesk --replicas=5

kubectl scale deployment claimdesk --replicas=1

kubectl scale deployment claimdesk --replicas=3
```

### Pods replacement test

```bash
kubectl get pods -l app=claimdesk

kubectl delete pod POD_NAME

kubectl get pods -l app=claimdesk -o wide
```

### Inspect a Pod and its container status

```sql
kubectl describe pod POD_NAME

kubectl get pods -l app=claimdesk
```

## Screenshot Evidence

Docker hub repository having v1 and v2 images: Illustration of both image tags within the vedamunipally/claimdesk repository.

Deployment of version v1 successfully: Illustration of ClaimDesk Deployment using v1 version with two replicas being up and ready.

Rolling update of v1 to v2 version successfully: Illustration of image update command along with successful rollout status.

Difference in API response of v1 and v2 versions: Illustration of original claim description within v1 version and lowercase claim description within v2 version.

Rollback from v2 version to v1 version successfully: Illustration of rollback operation and the Deployment reverted back to v1.

Scaling of number of replicas from 2 to 5 and from 5 to 1: Illustration of successful scaling up and down operations.

Automated recovery from Pod deletion and application container failure: Illustration of Kubernetes automatically recovering from Pod deletion and failing application container.

## Things to be cautious about

- In case kubectl tries to establish a connection with localhost:8080 and fails, I should verify my Kubernetes configuration through export KUBECONFIG=/etc/kubernetes/admin.conf.
- When a local port is busy, I should make sure that a previous port forward process was stopped before choosing another port.
- I should wait for the Deployment rollout to complete before I test the application after updating.
- I should not rely on different digests of a Docker image but check whether there is a difference in the code.
- I should verify the image of the current Deployment both before and after the rollback.
- I should refrain from adding any passwords, Secret keys, and other sensitive credentials in my screenshots.
- I should not make assumptions about data persistence without verifying the configuration of the PostgreSQL storage.

## Final outcome

As part of this assignment, I published the ClaimDesk Docker image tags, confirmed my Kubernetes cluster, ensured the application API returned claims data, examined the Deployment and the Pods, as well as showed the automatic replacement of the Pod when it was deleted.

I also got practice in troubleshooting kubectl connectivity and identifying the image used by a Deployment or Pod.

What I have learned from this assignment is that Kubernetes is not just about running containers but also ensures that replicas are maintained, application updates and rollbacks are done in a controlled way, and that deleted Pods are automatically replaced.

For me to finish the assignment evidence, I need to confirm the change in the lowercase-description for v2, show a successful rolling update and rollback, show the required replica count, and a container restart due to crash endpoint.