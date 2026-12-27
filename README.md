# High Availability Web App on AWS (EC2 + ALB + Auto Scaling)

## What I Built
As part of my hands-on preparation for the **AWS Solutions Architect Associate (SAA-C03)** exam, I built a web application setup on AWS (`us-east-1`) that distributes traffic across multiple EC2 servers using an **Application Load Balancer (ALB)** and scales automatically based on CPU load using an **Auto Scaling Group (ASG)**.

## Architecture
![Architecture Diagram](architecture.png)

## Services Used
- **Amazon EC2 (`t3.micro`):** Linux web servers running Apache (`httpd`) installed automatically with [User Data](scripts/user-data.sh).
- **Application Load Balancer (ALB):** Receives HTTP traffic on port 80 and distributes it across healthy EC2 instances, plus a custom listener rule for `/error`.
- **Target Group:** Runs HTTP health checks on port 80 to make sure traffic only goes to working servers.
- **Security Groups:** One for the Load Balancer (open to HTTP from the internet) and one for the EC2 servers (accepts HTTP **only** from the Load Balancer's Security Group).
- **Auto Scaling Group (ASG) + Launch Template:** Keeps the servers running across multiple Availability Zones (`Min: 1`, `Max: 3`).
- **Amazon CloudWatch Alarms:** Monitors average CPU usage (`Target Tracking at 40%`) to add or remove servers automatically.

## Steps I Followed
1. Created EC2 instances using a User Data bash script that installs Apache (`httpd`) and prints the server's internal hostname so I can see which server responds.
2. Created a Target Group (`HTTP :80`) and an internet-facing **Application Load Balancer**, then refreshed the ALB link in the browser to confirm traffic switches between servers.
3. Locked down the EC2 Security Group so port `80` only accepts traffic from the ALB Security Group (so nobody can access the EC2 instances directly by public IP).
4. Added a custom ALB Listener Rule on `/error` that returns a fixed `404` message.
5. Created a Launch Template and an **Auto Scaling Group** across multiple AZs, added a **Target Tracking Policy (`CPU = 40%`)**, and tested high CPU load until CloudWatch triggered the alarm and launched new instances (`1 -> 2 -> 3`).
6. Deleted the ASG, ALB, Target Group, and Launch Template after testing to avoid extra charges.

## Issue I Faced & How I Fixed It
When I first created the Auto Scaling Group, launching the `t3.micro` instance **failed**.
- **What happened:** Checking the **Activity history** tab showed this error:
  `Your requested instance type (t3.micro) is not supported in your requested Availability Zone (us-east-1e).`
- **How I fixed it:** I edited the ASG network settings, removed `us-east-1e`, and kept only the supported zones (`1a`, `1b`, `1c`, `1d`, `1f`). Right after updating, the ASG launched a new `t3.micro` instance successfully.

## What I Learned
- How an ALB and Target Group work together to check server health and split traffic.
- Why referencing the ALB Security Group inside the EC2 Security Group is much cleaner and safer than opening port 80 to `0.0.0.0/0` or static IPs.
- How CloudWatch alarms connect to Auto Scaling Target Tracking policies to scale out automatically under load.
- Always check `Activity history` in Auto Scaling when an instance fails to launch.

---

## Screenshots

### 1. Application Load Balancer (`Active`) & Healthy Target Group
![ALB Active](screenshots/01-alb-active.png)
![Target Group Healthy](screenshots/02-target-group-healthy.png)

### 2. Load Balancing Test (Switching Between Two EC2 Servers)
![Server 1](screenshots/03-load-balancing-server-1.png)
![Server 2](screenshots/04-load-balancing-server-2.png)

### 3. EC2 Security Group (Port 80 Allowed Only from ALB Security Group)
![Security Group](screenshots/05-security-group-chaining.png)

### 4. Custom ALB Listener Rule (`/error` -> Custom 404)
![Listener Rules](screenshots/06-alb-listener-rules.png)

### 5. Troubleshooting the `us-east-1e` Launch Error
![ASG Troubleshooting](screenshots/07-asg-az-troubleshooting.png)

### 6. CloudWatch Alarm (`CPU > 40%`) & Auto Scaling (`1 -> 2 -> 3` Instances)
![CloudWatch Alarm](screenshots/08-cloudwatch-cpu-alarm.png)
![ASG Scale Out](screenshots/09-asg-dynamic-scale-out.png)
