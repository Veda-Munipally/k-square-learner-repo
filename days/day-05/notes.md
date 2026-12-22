<<<<<<< HEAD
# Day 5 – Connecting ClaimDesk Application to Managed Database, HPA and NetworkPolicy

**Region:** `ap-south-2` (Hyderabad)

## 1. Objective

On Day 5, it was intended to connect the ClaimDesk application to a managed database in AWS, set up Kubernetes HPA for auto-scaling of the application Pods and control the network communications using Kubernetes NetworkPolicy.

This involved creation of Aurora PostgreSQL, secure configuration of the database credentials, deployment of the Docker image to Amazon ECR and ClaimDesk application to Kubernetes.

## 2. Deployment Summary

| Area | What work has been done? |
|---|---|
| AWS Region | Setup of infrastructure within the Hyderabad region. |
| Kubernetes | Used existing master node and worker nodes. |
| Managed Database | Setup of an Aurora PostgreSQL database with Serverless v2. |
| Database Security | Setup of private database access and database traffic restrictions. |
| Container Image | Creation and deployment of ClaimDesk image into Amazon ECR. |
| Application Deployment | Deployment of ClaimDesk in a separate Kubernetes namespace with two replicas. |
| Service | Setup of ClusterIP service exposing the application within the cluster. |
| HPA | Set up of auto-scaling with a target CPU of 70% and minimum and maximum number of replicas as two and four respectively. |
| NetworkPolicies | Setup of default-deny policies and communication permissions. |
| Secrets | Setup of database credentials in AWS Secrets Manager and synchronization in Kubernetes. |
| Local Testing | Tests for Python compilation and Docker build succeeded. Pytest reported four successful tests with local PostgreSQL. |

## 3. Region and Infrastructure

AWS was used in the region of Hyderabad, while the existing Kubernetes master and worker nodes were used without having to create new nodes.

Both nodes had Ubuntu and Kubernetes. I verified the Kubernetes and container runtime version by using the following command:

```bash
kubeadm version -o short
kubelet --version
kubectl version --client
systemctl is-active containerd
```

Moreover, I made sure that swap was turned off, IP forwarding and bridge networking were set up properly, and containerd was running.

The existing infrastructure in the other AWS region remained unchanged.

## 4. Managed Database Configuration

### 4.1 Database Subnet Group

A database subnet group was set up to specify the subnets and Availability Zones that AWS should use to deploy the managed database.

The configuration was done using subnets in three Availability Zones to provide adequate network configuration for the database deployment.

The subnet group was validated through the AWS RDS console and database configuration validation.

### 4.2 Database Security

A dedicated security group was created for the database.

Main security configurations included:

- Traffic for the database was permitted on port 5432 (TCP).
- Database connection was restricted to the Kubernetes node security group.
- The database did not allow public connections.
- The database was configured using private networking.

Such a setup helps to ensure that the database cannot be accessed publicly while ensuring the database is accessed via the configured network path.

### 4.3 Aurora PostgreSQL Cluster Creation

I developed an Aurora PostgreSQL database cluster on the basis of Serverless v2.

Aurora is a managed relational database engine of AWS. AWS controls most of the database infrastructure, while the application interacts via the database endpoint.

The database cluster had the following configuration:

| Parameter | Value |
|---|---|
| Database Engine | Aurora PostgreSQL |
| Engine Version | 17.9 |
| Deployment Type | Serverless v2 |
| Minimum Capacity | 0.5 ACU |
| Maximum Capacity | 4 ACU |
| Database Port | 5432 |
| Public Access | No |
| Backup Retention | 1 day |

In addition, I added a reader instance along with the writer instance. These instances were located in different Availability Zones.

The database cluster was verified as available. Moreover, I verified the instance status, public access availability, and storage encryption.

The application had the connection configuration to the default PostgreSQL database via the writer endpoint.

**Note:** Particular database endpoints and infrastructure IDs have not been mentioned in this report.

## 5. Secrets and Application Configuration

In order to avoid storing the database password in Kubernetes Deployment or GitHub, I utilized the AWS Secrets Manager and configured the application to synchronize the database connection URL into the Kubernetes Secret.

Database connection URL had the following pattern:

```text
postgresql://<DATABASE_USER>:<PASSWORD>@<DATABASE_ENDPOINT>:5432/postgres?sslmode=require
```

Where `sslmode=require` requires the SSL connection between PostgreSQL client and server.

After configuring the Kubernetes Secret I restarted the Deployment to apply the changes to the application's configuration.

```bash
kubectl -n claimdesk rollout restart deployment/claimdesk

kubectl -n claimdesk rollout status deployment/claimdesk --timeout=180s
```

Also, I examined the Secret metadata without decoding its content.

```bash
kubectl -n claimdesk get secrets

kubectl -n claimdesk describe secret <SECRET_NAME>
```

Additionally, I examined the database hostname used by the application without exposing the password:

```bash
kubectl -n claimdesk exec deployment/claimdesk -- python -c \
'import os; from urllib.parse import urlparse; print(urlparse(os.environ["DATABASE_URL"]).hostname)'
```

Passwords, AWS credentials and Kubernetes Secret decoded values were not provided in the report.

## 6. Construction and Hosting of the Docker Image

I constructed the ClaimDesk Docker image and hosted it on Amazon Elastic Container Registry (ECR).

### 6.1 Constructing the Image

```bash
docker build -t claimdesk:hyderabad-v1 ./claims-app
```

### 6.2 Authentication with ECR

I authenticated the Docker with the correct ECR registry in the target AWS region using AWS credentials.

Details of the registry URL, AWS account ID and AWS credential profile are not shown.

### 6.3 Image tagging and pushing to the registry

I tagged the Docker image for the ECR registry and pushed it to the registry.

The Docker image was tagged hyderabad-v1.

### 6.4 Image validation

The following attributes of the image were validated:

| Setting | Result |
|---|---|
| Registry | Amazon ECR |
| Tag | hyderabad-v1 |
| Image Build | Successful |
| Image Push | Verified |
| Scanning | Scanning on push |
| Image encryption | AES-256 |
| Container user | Non-root appuser |

Image digest, image size and the registry URL have not been included because they are infrastructure-specific.

## 7. Implementing ClaimDesk in Kubernetes

I used YAML files from Kubernetes to configure the application.

The files were located in the Kubernetes configuration folder for the application.

| File | Usage |
|---|---|
| `namespace.yaml` | Namespace creation. |
| `configmap.yaml` | Application configuration storage. |
| `secret-template.yaml` | Template file for Secret. |
| `deployment.yaml` | Definition of application Pods. |
| `service.yaml` | Exposes application within the cluster. |
| `hpa.yaml` | Automatic scaling of Pods. |
| `network-policy.yaml` | Controlling allowed network communication. |

### 7.1 Deployment Configuration

ClaimDesk Deployment included the following parameters:

- 2 application replicas.
- Readiness and Liveness probes.
- CPU and memory requests/limits.
- Non-root user with UID 10001.
- Reduced Linux capabilities.
- RuntimeDefault seccomp profile.
- Pod anti-affinity.

### 7.2 Service Configuration

The application is exposed via Kubernetes ClusterIP Service.

| Setting | Value |
|---|---|
| Type | ClusterIP |
| Port | 80 |
| Container port | 8000 |

It allows other allowed workloads within the cluster to access the application using the Service.

### 7.3 Using the configuration

I created the namespace and ConfigMap first, followed by configuring the database Secret before deploying the application Deployment and Service.

Below are the commands you can use to view the application resources and rollout:

```bash
kubectl get all -n claimdesk -o wide

kubectl rollout status deployment/claimdesk -n claimdesk --timeout=180s
```

### 7.4 Application start-up

At the time of start-up, the application invokes init_db() method to connect to the database and do the necessary setup.

Below are the logs to show successful application start-up and Uvicorn listening at port 8000.

## 8. Metrics Server and Horizontal Pod Autoscaler

### 8.1 What is HPA?

HPA stands for Horizontal Pod Autoscaler.

This is a mechanism that changes the number of application pods depending on the observed consumption of application resources and specified scaling rules.

For instance, as CPU usage goes up, HPA can scale up Pods. As the demand reduces, HPA can scale down the number of Pods based on the minimum and scaling behavior.

### 8.2 Setting up Metrics Server

Metrics Server retrieves CPU and memory metrics from Kubernetes Nodes and Pods. These metrics can be used by HPA in order to make scaling decisions.

I have installed the Metrics Server through the official Kubernetes project manifest:

```bash
kubectl apply -f https://github.com/kubernetes-sigs/metrics-server/releases/download/v0.9.2/components.yaml
```

I have verified the metrics server deployment and the resources with the following commands:

```bash
kubectl get deployment metrics-server -n kube-system

kubectl top nodes

kubectl top pods -n claimdesk
```

### 8.3 HPA configuration

I have configured the HPA with the following parameters:

| Parameter | Value |
|---|---|
| API Version | autoscaling/v2 |
| CPU Target | 70% |
| Replicas Min | 2 |
| Replicas Max | 4 |
| Scale Up Policy | Immediate |
| Scale Down Stability | 300 seconds |

I have applied the HPA manifest and inspected the configuration:

```bash
kubectl get hpa -n claimdesk

kubectl describe hpa -n claimdesk

kubectl get pods -n claimdesk -w

kubectl top pods -n claimdesk
```

### 8.4 Scaling behavior expectations

- ClaimDesk uses initially 2 replicas.
- HPA can scale out the number of replicas when the observed CPU usage is above the configured target.
- The maximum number of replicas is 4.
- HPA can also scale down to 2 replicas when the load decreases.

Whether the scaling is actually achieved or not depends on available metrics, resource requests, workload, and HPA evaluation process. The configuration alone does not guarantee that the scale-out/in operation is performed.

## 9. Kubernetes NetworkPolicies

### 9.1 What is NetworkPolicy?

A Kubernetes NetworkPolicy provides networking isolation for selected Pods.

It can allow or deny incoming or outgoing traffic depending on the NetworkPolicy rules. This allows limiting unnecessary communications between application components.

For my project, I used default deny rules and explicit permission for the needed ClaimDesk traffic.

### 9.2 Policies used

| Policy | Purpose |
|---|---|
| Default deny | Denies all incoming and outgoing traffic for selected pods. |
| Ingress policy | Allows access to ClaimDesk on port 8000 from the approved clients and nodes. |
| Egress Policy | Allows DNS traffic and PostgreSQL traffic on TCP port 5432 to the specified network range. |
| Client Egress Policy | Enables access for the allowed Client Pods to ClaimDesk and CoreDNS. |

### 9.3 Database Networking

Traffic cannot be allowed to flow to a database host using the hostname in a standard Kubernetes NetworkPolicy.

In case of traffic to the PostgreSQL database, instead of using a database hostname, the IP address range is used. This creates another level of security through the security group that restricts traffic only to the Kubernetes node security group.

Hence, the network policy and the security group play different roles:

- NetworkPolicy manages traffic to and from the selected Kubernetes Pods.
- AWS security group controls the access to the managed database.

### 9.4 Applying and analyzing the policies

I applied the NetworkPolicy manifest and examined the policies, Pods, labels, and services.

```bash
kubectl get networkpolicy -A

kubectl get networkpolicy -n claimdesk

kubectl describe networkpolicy -n claimdesk

kubectl get pods -n claimdesk -o wide --show-labels

kubectl get svc -n claimdesk

kubectl get pods -n kube-system
```

### 9.5 Checks for application health and claims endpoints

I performed checks for the health and claims endpoints of the application after implementing network policies.

```bash
kubectl -n claimdesk get pods

kubectl -n claimdesk get svc
```

The following endpoints of the application were checked: /health and /claims on port 8000.

### 9.6 DNS and database connectivity

I performed a DNS resolution check within the application container:

```bash
kubectl -n claimdesk exec deployment/claimdesk -- python -c \
'import socket; print(socket.gethostbyname("kubernetes.default"))'
```

A check for TCP connection to the managed PostgreSQL database using its hostname was performed.

Actual hostname and the command including that endpoint have been removed from this report.

### 9.7 Validation of network access

I prepared checks for the unauthorized Pod and internet connectivity to verify if the network restrictions operate as expected.

The following results are expected:

- Approved clients have access to ClaimDesk on port 8000.
- ClaimDesk has access to DNS and the managed PostgreSQL database.
- Workloads which are unauthorized cannot reach destinations which are prohibited by the relevant network policy.
- Unrestricted internet access is not possible with the desired configuration.

These are the expected results of the applied policies and not an assumption that all failed connectivity tests succeeded. Enforcing the NetworkPolicy requires support from the cluster networking system in addition to the applied policy selectors and rules.

## 10. Application and Database Persistence Validation

### 10.1 Accessing the application

I accessed the ClaimDesk Service via Kubernetes port-forwarding.

```bash
kubectl -n claimdesk port-forward service/claimdesk 8080:80
```

I then verified the application endpoints:

```bash
curl http://localhost:8080/health

curl -i --max-time 10 http://localhost:8080/ready

curl http://localhost:8080/info
```

The health endpoint was expected to return a response indicating that the application was healthy.

### 10.2 Submitting and retrieving claims

I created the API checks to submit sample claims via POST /claims endpoint and retrieve them using GET /claims.

Certain customer names, policy numbers, claim details and payload requests have been excluded from this report since the data will be unique samples.

The expected validation was to verify that the submitted claims were persisted into the managed database and returned by the GET endpoint.

### 10.3 Database persistence

PostgreSQL client was utilized to investigate database tables and the quantity of persisted claims in them.

Database password was fetched securely from the Secrets Manager and wasn't added to the command directly. Password environment variable was deleted after the operation.

Database hostname, credentials and the corresponding connection commands to the specific endpoint are excluded here.

### 10.4 Kubernetes self-healing

Kubernetes Deployment ensures the desired number of application Pods and, in case one of the Pods is deleted, uses its ReplicaSet to recreate a new Pod.

Checks for investigating the Pods, deleting application Pods and observing the recreation of the new Pods were implemented.

Persistence validation was supposed to involve fetching the claims again when the Pods will be ready. Since the claims are stored in the managed database, replacement of the application Pods shouldn't cause removal of the stored claims.

## 11. Production Database Architecture Concepts

In addition to persistence validation during the above task, I studied some important database architecture concepts related to availability and scalability.

| Concept | Explanation |
|---|---|
| Vertical Scaling | Increase of CPU, memory or database capacity. |
| Multi-AZ | Distribution of database infrastructure among Availability Zones. |
| Read Replicas | Utilizing reader instances for handling appropriate read traffic and lowering load on the writer. |
| Cross Region Replica | Having a copy of the database in another AWS region for disaster recovery purposes. |
| Replica Promotion | Promotion of a replica into being the primary database during recovery or a deliberate shift. |

### Key things I've learned

- Scaling of ACU capacity is one method of Aurora Serverless v2 scaling.
- Deployment of multi-AZ increases the availability of and enables recovery from some types of infrastructural failure.
- A reader endpoint can distribute suitable read traffic, although the reads need to be explicitly routed by the application to that endpoint.
- Cross-region replication involves extra network, security, and recovery configurations.
- Following promotion of a replica, the connection setup of the application may need to be adjusted.
- A cross-region replica will not automatically offer active-active writes in other regions.

## 12. Evidence and Verification Log

### 12.1 Local Verification

The following checks have been performed for the local development environment:

| Check | Result |
|---|---|
| Python Code Compilation | Pass |
| Docker Image Building | Pass |
| Container User | Non-root appuser |
| Local PostgreSQL Tests | Four passed tests |

Commands executed:

```bash
python -m compileall claims-app/app claims-app/scripts claims-app/tests

docker build -t claimdesk:hyderabad-v1 ./claims-app

pytest -q
```

Output from pytest was:

```text
4 passed
```

The above results are for local testing with PostgreSQL and cannot be taken as evidence that the same tests passed when run against the managed Aurora database.

### 12.2 AWS Infrastructure Verification

The following list shows the infrastructure that was verified to exist:

- The Kubernetes nodes as well as the needed Kubernetes infrastructure were accessible.
- The database subnet group was available.
- The database security group was set up.
- The Aurora PostgreSQL cluster was available.
- The database was private and encrypted.
- The writer and reader instances were available in two different Availability Zones.
- The ECR repository was available.
- The published application image was available in ECR.

Details of how HPA, NetworkPolicy and API persistence validation processes are performed are provided in the respective sections. Expected results are differentiated from actual confirmed results where there was no test result available.

No passwords, decoded Kubernetes Secret values, AWS credentials, .env files or infrastructure-specific identifiers are included in the report.

## 13. What I Have Learned on Day 5

1. Creating an Aurora PostgreSQL managed database in AWS.
2. How the database subnet groups and security groups affect network access.
3. How a Kubernetes application accesses a private managed database.
4. The need for secure storage of database credentials rather than committing them to GitHub or YAML files.
5. Building and publishing a Docker image to Amazon ECR.
6. The deployment and services used by Kubernetes for managing and exposing application pods.
7. Metrics Server that provides resource metrics to Kubernetes.
8. HPA that uses CPU metrics to scale the number of application pods.
9. Network Policies that limit communication between Kubernetes workloads.
10. Managed databases that ensure the persistence of application data during pod replacements.
11. Readers, Availability Zones and cross-region replicas for the availability and disaster recovery of databases.

## Conclusion

On Day 5, I have worked on connecting ClaimDesk to the private managed Aurora PostgreSQL database in AWS and deploying the application image to ECR.

The application health checks, database persistence checks, and network validations were also captured in my documentation. Through this exercise, I gained insight into how managed databases, Kubernetes resources management, configuration security, and network restrictions complement each other when deploying the application in production.

=======
# Day 5 – Connecting ClaimDesk Application to Managed Database, HPA and NetworkPolicy

**Region:** `ap-south-2` (Hyderabad)

## 1. Objective

On Day 5, it was intended to connect the ClaimDesk application to a managed database in AWS, set up Kubernetes HPA for auto-scaling of the application Pods and control the network communications using Kubernetes NetworkPolicy.

This involved creation of Aurora PostgreSQL, secure configuration of the database credentials, deployment of the Docker image to Amazon ECR and ClaimDesk application to Kubernetes.

## 2. Deployment Summary

| Area | What work has been done? |
|---|---|
| AWS Region | Setup of infrastructure within the Hyderabad region. |
| Kubernetes | Used existing master node and worker nodes. |
| Managed Database | Setup of an Aurora PostgreSQL database with Serverless v2. |
| Database Security | Setup of private database access and database traffic restrictions. |
| Container Image | Creation and deployment of ClaimDesk image into Amazon ECR. |
| Application Deployment | Deployment of ClaimDesk in a separate Kubernetes namespace with two replicas. |
| Service | Setup of ClusterIP service exposing the application within the cluster. |
| HPA | Set up of auto-scaling with a target CPU of 70% and minimum and maximum number of replicas as two and four respectively. |
| NetworkPolicies | Setup of default-deny policies and communication permissions. |
| Secrets | Setup of database credentials in AWS Secrets Manager and synchronization in Kubernetes. |
| Local Testing | Tests for Python compilation and Docker build succeeded. Pytest reported four successful tests with local PostgreSQL. |

## 3. Region and Infrastructure

AWS was used in the region of Hyderabad, while the existing Kubernetes master and worker nodes were used without having to create new nodes.

Both nodes had Ubuntu and Kubernetes. I verified the Kubernetes and container runtime version by using the following command:

```bash
kubeadm version -o short
kubelet --version
kubectl version --client
systemctl is-active containerd
```

Moreover, I made sure that swap was turned off, IP forwarding and bridge networking were set up properly, and containerd was running.

The existing infrastructure in the other AWS region remained unchanged.

## 4. Managed Database Configuration

### 4.1 Database Subnet Group

A database subnet group was set up to specify the subnets and Availability Zones that AWS should use to deploy the managed database.

The configuration was done using subnets in three Availability Zones to provide adequate network configuration for the database deployment.

The subnet group was validated through the AWS RDS console and database configuration validation.

### 4.2 Database Security

A dedicated security group was created for the database.

Main security configurations included:

- Traffic for the database was permitted on port 5432 (TCP).
- Database connection was restricted to the Kubernetes node security group.
- The database did not allow public connections.
- The database was configured using private networking.

Such a setup helps to ensure that the database cannot be accessed publicly while ensuring the database is accessed via the configured network path.

### 4.3 Aurora PostgreSQL Cluster Creation

I developed an Aurora PostgreSQL database cluster on the basis of Serverless v2.

Aurora is a managed relational database engine of AWS. AWS controls most of the database infrastructure, while the application interacts via the database endpoint.

The database cluster had the following configuration:

| Parameter | Value |
|---|---|
| Database Engine | Aurora PostgreSQL |
| Engine Version | 17.9 |
| Deployment Type | Serverless v2 |
| Minimum Capacity | 0.5 ACU |
| Maximum Capacity | 4 ACU |
| Database Port | 5432 |
| Public Access | No |
| Backup Retention | 1 day |

In addition, I added a reader instance along with the writer instance. These instances were located in different Availability Zones.

The database cluster was verified as available. Moreover, I verified the instance status, public access availability, and storage encryption.

The application had the connection configuration to the default PostgreSQL database via the writer endpoint.

**Note:** Particular database endpoints and infrastructure IDs have not been mentioned in this report.

## 5. Secrets and Application Configuration

In order to avoid storing the database password in Kubernetes Deployment or GitHub, I utilized the AWS Secrets Manager and configured the application to synchronize the database connection URL into the Kubernetes Secret.

Database connection URL had the following pattern:

```text
postgresql://<DATABASE_USER>:<PASSWORD>@<DATABASE_ENDPOINT>:5432/postgres?sslmode=require
```

Where `sslmode=require` requires the SSL connection between PostgreSQL client and server.

After configuring the Kubernetes Secret I restarted the Deployment to apply the changes to the application's configuration.

```bash
kubectl -n claimdesk rollout restart deployment/claimdesk

kubectl -n claimdesk rollout status deployment/claimdesk --timeout=180s
```

Also, I examined the Secret metadata without decoding its content.

```bash
kubectl -n claimdesk get secrets

kubectl -n claimdesk describe secret <SECRET_NAME>
```

Additionally, I examined the database hostname used by the application without exposing the password:

```bash
kubectl -n claimdesk exec deployment/claimdesk -- python -c \
'import os; from urllib.parse import urlparse; print(urlparse(os.environ["DATABASE_URL"]).hostname)'
```

Passwords, AWS credentials and Kubernetes Secret decoded values were not provided in the report.

## 6. Construction and Hosting of the Docker Image

I constructed the ClaimDesk Docker image and hosted it on Amazon Elastic Container Registry (ECR).

### 6.1 Constructing the Image

```bash
docker build -t claimdesk:hyderabad-v1 ./claims-app
```

### 6.2 Authentication with ECR

I authenticated the Docker with the correct ECR registry in the target AWS region using AWS credentials.

Details of the registry URL, AWS account ID and AWS credential profile are not shown.

### 6.3 Image tagging and pushing to the registry

I tagged the Docker image for the ECR registry and pushed it to the registry.

The Docker image was tagged hyderabad-v1.

### 6.4 Image validation

The following attributes of the image were validated:

| Setting | Result |
|---|---|
| Registry | Amazon ECR |
| Tag | hyderabad-v1 |
| Image Build | Successful |
| Image Push | Verified |
| Scanning | Scanning on push |
| Image encryption | AES-256 |
| Container user | Non-root appuser |

Image digest, image size and the registry URL have not been included because they are infrastructure-specific.

## 7. Implementing ClaimDesk in Kubernetes

I used YAML files from Kubernetes to configure the application.

The files were located in the Kubernetes configuration folder for the application.

| File | Usage |
|---|---|
| `namespace.yaml` | Namespace creation. |
| `configmap.yaml` | Application configuration storage. |
| `secret-template.yaml` | Template file for Secret. |
| `deployment.yaml` | Definition of application Pods. |
| `service.yaml` | Exposes application within the cluster. |
| `hpa.yaml` | Automatic scaling of Pods. |
| `network-policy.yaml` | Controlling allowed network communication. |

### 7.1 Deployment Configuration

ClaimDesk Deployment included the following parameters:

- 2 application replicas.
- Readiness and Liveness probes.
- CPU and memory requests/limits.
- Non-root user with UID 10001.
- Reduced Linux capabilities.
- RuntimeDefault seccomp profile.
- Pod anti-affinity.

### 7.2 Service Configuration

The application is exposed via Kubernetes ClusterIP Service.

| Setting | Value |
|---|---|
| Type | ClusterIP |
| Port | 80 |
| Container port | 8000 |

It allows other allowed workloads within the cluster to access the application using the Service.

### 7.3 Using the configuration

I created the namespace and ConfigMap first, followed by configuring the database Secret before deploying the application Deployment and Service.

Below are the commands you can use to view the application resources and rollout:

```bash
kubectl get all -n claimdesk -o wide

kubectl rollout status deployment/claimdesk -n claimdesk --timeout=180s
```

### 7.4 Application start-up

At the time of start-up, the application invokes init_db() method to connect to the database and do the necessary setup.

Below are the logs to show successful application start-up and Uvicorn listening at port 8000.

## 8. Metrics Server and Horizontal Pod Autoscaler

### 8.1 What is HPA?

HPA stands for Horizontal Pod Autoscaler.

This is a mechanism that changes the number of application pods depending on the observed consumption of application resources and specified scaling rules.

For instance, as CPU usage goes up, HPA can scale up Pods. As the demand reduces, HPA can scale down the number of Pods based on the minimum and scaling behavior.

### 8.2 Setting up Metrics Server

Metrics Server retrieves CPU and memory metrics from Kubernetes Nodes and Pods. These metrics can be used by HPA in order to make scaling decisions.

I have installed the Metrics Server through the official Kubernetes project manifest:

```bash
kubectl apply -f https://github.com/kubernetes-sigs/metrics-server/releases/download/v0.9.2/components.yaml
```

I have verified the metrics server deployment and the resources with the following commands:

```bash
kubectl get deployment metrics-server -n kube-system

kubectl top nodes

kubectl top pods -n claimdesk
```

### 8.3 HPA configuration

I have configured the HPA with the following parameters:

| Parameter | Value |
|---|---|
| API Version | autoscaling/v2 |
| CPU Target | 70% |
| Replicas Min | 2 |
| Replicas Max | 4 |
| Scale Up Policy | Immediate |
| Scale Down Stability | 300 seconds |

I have applied the HPA manifest and inspected the configuration:

```bash
kubectl get hpa -n claimdesk

kubectl describe hpa -n claimdesk

kubectl get pods -n claimdesk -w

kubectl top pods -n claimdesk
```

### 8.4 Scaling behavior expectations

- ClaimDesk uses initially 2 replicas.
- HPA can scale out the number of replicas when the observed CPU usage is above the configured target.
- The maximum number of replicas is 4.
- HPA can also scale down to 2 replicas when the load decreases.

Whether the scaling is actually achieved or not depends on available metrics, resource requests, workload, and HPA evaluation process. The configuration alone does not guarantee that the scale-out/in operation is performed.

## 9. Kubernetes NetworkPolicies

### 9.1 What is NetworkPolicy?

A Kubernetes NetworkPolicy provides networking isolation for selected Pods.

It can allow or deny incoming or outgoing traffic depending on the NetworkPolicy rules. This allows limiting unnecessary communications between application components.

For my project, I used default deny rules and explicit permission for the needed ClaimDesk traffic.

### 9.2 Policies used

| Policy | Purpose |
|---|---|
| Default deny | Denies all incoming and outgoing traffic for selected pods. |
| Ingress policy | Allows access to ClaimDesk on port 8000 from the approved clients and nodes. |
| Egress Policy | Allows DNS traffic and PostgreSQL traffic on TCP port 5432 to the specified network range. |
| Client Egress Policy | Enables access for the allowed Client Pods to ClaimDesk and CoreDNS. |

### 9.3 Database Networking

Traffic cannot be allowed to flow to a database host using the hostname in a standard Kubernetes NetworkPolicy.

In case of traffic to the PostgreSQL database, instead of using a database hostname, the IP address range is used. This creates another level of security through the security group that restricts traffic only to the Kubernetes node security group.

Hence, the network policy and the security group play different roles:

- NetworkPolicy manages traffic to and from the selected Kubernetes Pods.
- AWS security group controls the access to the managed database.

### 9.4 Applying and analyzing the policies

I applied the NetworkPolicy manifest and examined the policies, Pods, labels, and services.

```bash
kubectl get networkpolicy -A

kubectl get networkpolicy -n claimdesk

kubectl describe networkpolicy -n claimdesk

kubectl get pods -n claimdesk -o wide --show-labels

kubectl get svc -n claimdesk

kubectl get pods -n kube-system
```

### 9.5 Checks for application health and claims endpoints

I performed checks for the health and claims endpoints of the application after implementing network policies.

```bash
kubectl -n claimdesk get pods

kubectl -n claimdesk get svc
```

The following endpoints of the application were checked: /health and /claims on port 8000.

### 9.6 DNS and database connectivity

I performed a DNS resolution check within the application container:

```bash
kubectl -n claimdesk exec deployment/claimdesk -- python -c \
'import socket; print(socket.gethostbyname("kubernetes.default"))'
```

A check for TCP connection to the managed PostgreSQL database using its hostname was performed.

Actual hostname and the command including that endpoint have been removed from this report.

### 9.7 Validation of network access

I prepared checks for the unauthorized Pod and internet connectivity to verify if the network restrictions operate as expected.

The following results are expected:

- Approved clients have access to ClaimDesk on port 8000.
- ClaimDesk has access to DNS and the managed PostgreSQL database.
- Workloads which are unauthorized cannot reach destinations which are prohibited by the relevant network policy.
- Unrestricted internet access is not possible with the desired configuration.

These are the expected results of the applied policies and not an assumption that all failed connectivity tests succeeded. Enforcing the NetworkPolicy requires support from the cluster networking system in addition to the applied policy selectors and rules.

## 10. Application and Database Persistence Validation

### 10.1 Accessing the application

I accessed the ClaimDesk Service via Kubernetes port-forwarding.

```bash
kubectl -n claimdesk port-forward service/claimdesk 8080:80
```

I then verified the application endpoints:

```bash
curl http://localhost:8080/health

curl -i --max-time 10 http://localhost:8080/ready

curl http://localhost:8080/info
```

The health endpoint was expected to return a response indicating that the application was healthy.

### 10.2 Submitting and retrieving claims

I created the API checks to submit sample claims via POST /claims endpoint and retrieve them using GET /claims.

Certain customer names, policy numbers, claim details and payload requests have been excluded from this report since the data will be unique samples.

The expected validation was to verify that the submitted claims were persisted into the managed database and returned by the GET endpoint.

### 10.3 Database persistence

PostgreSQL client was utilized to investigate database tables and the quantity of persisted claims in them.

Database password was fetched securely from the Secrets Manager and wasn't added to the command directly. Password environment variable was deleted after the operation.

Database hostname, credentials and the corresponding connection commands to the specific endpoint are excluded here.

### 10.4 Kubernetes self-healing

Kubernetes Deployment ensures the desired number of application Pods and, in case one of the Pods is deleted, uses its ReplicaSet to recreate a new Pod.

Checks for investigating the Pods, deleting application Pods and observing the recreation of the new Pods were implemented.

Persistence validation was supposed to involve fetching the claims again when the Pods will be ready. Since the claims are stored in the managed database, replacement of the application Pods shouldn't cause removal of the stored claims.

## 11. Production Database Architecture Concepts

In addition to persistence validation during the above task, I studied some important database architecture concepts related to availability and scalability.

| Concept | Explanation |
|---|---|
| Vertical Scaling | Increase of CPU, memory or database capacity. |
| Multi-AZ | Distribution of database infrastructure among Availability Zones. |
| Read Replicas | Utilizing reader instances for handling appropriate read traffic and lowering load on the writer. |
| Cross Region Replica | Having a copy of the database in another AWS region for disaster recovery purposes. |
| Replica Promotion | Promotion of a replica into being the primary database during recovery or a deliberate shift. |

### Key things I've learned

- Scaling of ACU capacity is one method of Aurora Serverless v2 scaling.
- Deployment of multi-AZ increases the availability of and enables recovery from some types of infrastructural failure.
- A reader endpoint can distribute suitable read traffic, although the reads need to be explicitly routed by the application to that endpoint.
- Cross-region replication involves extra network, security, and recovery configurations.
- Following promotion of a replica, the connection setup of the application may need to be adjusted.
- A cross-region replica will not automatically offer active-active writes in other regions.

## 12. Evidence and Verification Log

### 12.1 Local Verification

The following checks have been performed for the local development environment:

| Check | Result |
|---|---|
| Python Code Compilation | Pass |
| Docker Image Building | Pass |
| Container User | Non-root appuser |
| Local PostgreSQL Tests | Four passed tests |

Commands executed:

```bash
python -m compileall claims-app/app claims-app/scripts claims-app/tests

docker build -t claimdesk:hyderabad-v1 ./claims-app

pytest -q
```

Output from pytest was:

```text
4 passed
```

The above results are for local testing with PostgreSQL and cannot be taken as evidence that the same tests passed when run against the managed Aurora database.

### 12.2 AWS Infrastructure Verification

The following list shows the infrastructure that was verified to exist:

- The Kubernetes nodes as well as the needed Kubernetes infrastructure were accessible.
- The database subnet group was available.
- The database security group was set up.
- The Aurora PostgreSQL cluster was available.
- The database was private and encrypted.
- The writer and reader instances were available in two different Availability Zones.
- The ECR repository was available.
- The published application image was available in ECR.

Details of how HPA, NetworkPolicy and API persistence validation processes are performed are provided in the respective sections. Expected results are differentiated from actual confirmed results where there was no test result available.

No passwords, decoded Kubernetes Secret values, AWS credentials, .env files or infrastructure-specific identifiers are included in the report.

## 13. What I Have Learned on Day 5

1. Creating an Aurora PostgreSQL managed database in AWS.
2. How the database subnet groups and security groups affect network access.
3. How a Kubernetes application accesses a private managed database.
4. The need for secure storage of database credentials rather than committing them to GitHub or YAML files.
5. Building and publishing a Docker image to Amazon ECR.
6. The deployment and services used by Kubernetes for managing and exposing application pods.
7. Metrics Server that provides resource metrics to Kubernetes.
8. HPA that uses CPU metrics to scale the number of application pods.
9. Network Policies that limit communication between Kubernetes workloads.
10. Managed databases that ensure the persistence of application data during pod replacements.
11. Readers, Availability Zones and cross-region replicas for the availability and disaster recovery of databases.

## Conclusion

On Day 5, I have worked on connecting ClaimDesk to the private managed Aurora PostgreSQL database in AWS and deploying the application image to ECR.

The application health checks, database persistence checks, and network validations were also captured in my documentation. Through this exercise, I gained insight into how managed databases, Kubernetes resources management, configuration security, and network restrictions complement each other when deploying the application in production.

>>>>>>> ec4b01aaa228976cc94c0b38a9070c34cf5e1a2a
**Takeaway from Day 5:** I gained knowledge on how to integrate ClaimDesk into a private managed database and set up Kubernetes autoscaling and network security configurations without revealing the sensitive infrastructure and credentials in the document.