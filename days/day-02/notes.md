# Day 2 - ClaimDesk Deployment using Kubernetes and Database Persistence

## 1. Objective

The objective of this practical was to deploy the ClaimDesk application using Kubernetes, connect it to PostgreSQL, test claim operations, setup persistent storage and learn about Kubernetes' self-healing capability and database persistence.

## 2. Environment

| Component     | Configurations    |
|---------------|-------------------|
| Cloud Provider| AWS              |
| Region        | ap-south-1       |
| EKS Cluster   | `veda-cluster`   |
| EKS Node Group| `veda-nodegroup` |
| Application   | ClaimDesk        |
| Database      | PostgreSQL       |
| App Replicas  | 2               |
| DB Replicas   | 1               |
| Persistent VolumeClaim | `postgres-pvc`    |
| Storage Req   | 1Gi             |

## 3. Deployment of ClaimDesk Application on Kubernetes

Applied Kubernetes configurations to deploy the ClaimDesk Application and PostgreSQL Database.

The application and database were deployed independently of each other. The application was set up to have 2 replicas and PostgreSQL was set up to have 1 replica.

Port 8000 was used for the application and 5432 for PostgreSQL.

Port 80 is exposed for the application.

## 4. Testing Application Health

Port forwarding was done to run the health check of the ClaimDesk application locally.

### Port-forward command

```bash
kubectl port-forward svc/claimdesk 8080:80
```

### Health endpoint

```bash
curl http://localhost:8080/health
```

Output:

```json
{
  "status": "ok"
}
```

The application responded with the status code `200 OK`. It means that the application is available and its health endpoint is working properly.

## 5. Testing Claim Creation and Retrieval

The claim creation and retrieval functionalities of the application were tested.

The test claim had the following fields and values:

| Field    | Value             |
|----------|-------------------|
| Claim ID | `1`              |
| Policy   | `MM-POL-TEST001` |
| Name     | Test Customer    |
| Type     | Motor            |
| Amount   | `45000.00`       |
| Status   | `submitted`      |

The claim was created and could be retrieved from the application. The claim listing showed `1` claim.

It proves that the application can work with claims in the database.

## 6. Persisting Data for PostgreSQL

Firstly, the `postgres` service used the `emptyDir` type of volume for its storage. This storage is volatile because it is destroyed when the pod is deleted and recreated.

Therefore, a `PersistentVolumeClaim` called `postgres-pvc` was configured.

### Configurations for PersistentVolumeClaim

| Parameter        | Value          |
|-----------------|---------------|
| Name            | `postgres-pvc` |
| Storage requested   | `1Gi`        |
| Access mode     | `ReadWriteOnce`|
| Storage class   | `standard`    |

I updated the configuration of the PostgreSQL Deployment to use the PersistentVolumeClaim instead of the `emptyDir` volume.

With the changes applied, the PersistentVolumeClaim entered the `Bound` state, which is the confirmation of successful allocation of persistent storage.

## 7. Testing PostgreSQL Pod Recreation

After setting up the persistent storage for the PostgreSQL deployment, I proceeded to test what happens when the PostgreSQL pod is deleted.

### Original PostgreSQL pod

```text
postgres-df45d994d-66npl
```

Deleting the original pod, I found that Kubernetes creates a new one for me.

### New PostgreSQL pod

```text
postgres-df45d994d-l6mfb
```

The new pod entered the `Running` state and was ready.

That confirmed that Kubernetes automatically recreates the PostgreSQL pod when it is deleted.

## 8. Testing Database Persistence

After the PostgreSQL pod has been recreated, I proceeded to test whether the ClaimDesk application works with its readiness endpoint.

### Response from readiness endpoint

```json
{
  "status": "ready"
}
```

Next, I tried to get the previously created test claim back.

The claim with the ID `1` and policy number `MM-POL-TEST001` is still present.

## 9. Verification of the Final State of Kubernetes

I verified the state of deployments, pods, and PersistentVolumeClaim.

### Used commands

```bash
kubectl get deployments
kubectl get pods
kubectl get pvc
```

### Final state of components

| Component | Verified state |
|---|---|
| ClaimDesk deployment | `2/2` replicas |
| PostgreSQL deployment | `1/1` replica |
| ClaimDesk pods | Running |
| PostgreSQL pod | Running after recreate |
| `postgres-pvc` | `Bound` |
| Application state | HTTP `200 OK` |
| Existing claim | Retrieved successfully after recreate |

Thus, I have confirmed the work of the application and database as well as the work of the persistent volume claim.

## 10. Problems and Fixes

| Problem | Fix |
|---|---|
| PostgreSQL was using temporary storage | Set up PersistentVolumeClaim |
| PostgreSQL pod had to be re-created | Kubernetes re-created pod |
| Availability of database needed to be verified | Check application state and retrieve existing claim |

## 11. What I Have Learned

From this practical, I learned how to use Kubernetes to deploy an application and database, verify application status, conduct tests on claim handling, and configure Persistent Storage for PostgreSQL.

I knew the difference between temporary and Persistent Storage. An `emptyDir` volume contains data that will disappear once the pod containing it is deleted. In contrast, PersistentVolumeClaim makes it possible to have database storage independent of any specific pod's lifespan.

I learned how Kubernetes creates new pods once pods are deleted and how to check if the application can connect to the database once it is recreated.

## 12. Conclusion

The ClaimDesk application and PostgreSQL were deployed to Kubernetes, the health endpoint was tested, and claims were created and retrieved successfully.

PersistentVolumeClaim was configured for PostgreSQL and I checked if it had achieved the `Bound` state. Following the deletion and recreation of the PostgreSQL pod, I verified if the application is ready and also retrieved one of the previously created claims.

From this practical, I learned how to use Kubernetes Deployments, Services, pod recreation, database connection, PersistentVolumeClaims, and data persistence.