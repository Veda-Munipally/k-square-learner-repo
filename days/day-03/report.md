# Day 3 Field Report: ClaimDesk's Server Created from Code

## 1. Summary for Ramesh

To control ClaimDesk server, its security group, and private S3 bucket to store claim documents, I used Terraform which helps us define the infrastructure as code and redeploy it when necessary. During testing, I opened web port manually and ran `terraform plan` to understand what the difference was between the current state of the server and code. Then I addressed the discrepancy by fixing it and checked that Terraform did not report any changes. Moreover, I redid ClaimDesk from scratch using code. Thus, during the test, it became clear that it is possible to recreate the infrastructure, yet the application data will need additional protection.

## 2. What I did

### Job A: a home for claim documents

- **My "Plan: ..." line:** `Plan: 1 to add, 0 to change, 0 to destroy.`
- **Why it matters to Meridian:** With the help of Terraform, I created an S3 bucket as a storage place for claim documents. It is kept as code so that another engineer will be able to create it independently from other processes.

### Job B: The Door Was Left Open

**What terraform plan informed me about:** I manually configured the rule that allowed access to the port 80 from 0.0.0.0/0, which stands for any IPv4 address. Terraform recognized the discrepancy and informed me that there is Plan: 0 to add, 1 to change, 0 to destroy. After the adjustment was made, the next plan stated "No changes."

**The question I would ask before closing the door in real life:** First, I would ask my client or the respective team if they intentionally introduced the rule and if anyone depends on it now. I would evaluate the required access, possible consequences of removal and the security policy before the action.

### Job C: The handover test

**The rebuild period:** It is defined via time terraform apply. The actual time period should be taken from the output of my terminal.

**What has been restored and what has not been:** I have made a rebuild from the new version of the repository and checked that the setup has been created anew. I checked ClaimDesk API via its documentation page; the GET /claims returned the empty list ([]). The initial data for claims was not there. In this case, I understood that rebuild infrastructure from code doesn't restore data that was saved somewhere else independently from the previous server.

### Job D: Read a dangerous plan

I have added app_env = "demo" to the Terraform variables file and made terraform plan. According to the plan, aws_instance.claimdesk must be replaced; Plan: 1 to add, 0 to change, 1 to destroy. This means that the change in the environment (dev -> demo) changes the server startup options and triggers the server replacement instead of the simple in-place update.

I didn't apply this plan. I have removed the temporary option and made the plan once again. The result was No changes.

## 3. One risk I see

One risk that comes to mind is the loss of claim data due to a new server installation. Here, the database exists on the server, and the installation of a new server may result in the loss of data contained in the attached disk of the previous server.

Before implementing such a setup for our customer’s claims, it would be wise to find out where the database information exists, how it is backed up and if it can be restored. It would be wise to keep the critical data in a persistent store separate from the application server.

## 4. How I used AI

**The most helpful question I posed to AI and what I learned from it:** I asked about the reasons for Terraform detecting manual changes and the possibility of replacing a whole server due to a minor configuration change. I found out that Terraform compares desired configuration and infrastructure, and sometimes replacement is needed instead of updating it in-place.

**One thing that AI said which I verified in the terminal myself and what I found:** I tested whether the infrastructure corresponds to the Terraform configuration using terraform plan. Having fixed the manual change of security group and deleting the temporary demo value, Terraform reported No changes. Your infrastructure matches the configuration.

## 5. One problem that occurred during the process

While working, I faced issues with the inability to get access to the API documentation page after switching to mobile hotspot. The reason for it was a change in the public IP address used since security groups allow only access from the certain IP. Moreover, there was a problem with pasting in the terminal which resulted in a wrong interpretation of the AWS command.

In this case, I fixed the AWS command syntax and proceeded with checking the infrastructure via AWS CLI and Terraform.