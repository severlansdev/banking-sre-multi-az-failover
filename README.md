<div align="center">
  <h1>🏦 Enterprise SRE: Multi-AZ Failover Architecture</h1>
  <p><strong>A production-grade, highly resilient Core Banking architecture designed to survive total Availability Zone (AZ) failures with Zero RPO and minimal RTO.</strong></p>

  <p>
    <a href="#%EF%B8%8F-architecture">Architecture</a> • 
    <a href="#-chaos-engineering">Chaos Engineering</a> • 
    <a href="#-dynatrace-observability">Observability</a> • 
    <a href="#-incident-postmortems">Postmortems</a>
  </p>

  <p>
    <img src="https://img.shields.io/badge/Terraform-7B42BC?logo=terraform&logoColor=white" alt="Terraform" />
    <img src="https://img.shields.io/badge/AWS_Route53-232F3E?logo=amazon-aws&logoColor=white" alt="AWS" />
    <img src="https://img.shields.io/badge/AWS_Lambda-FF9900?logo=aws-lambda&logoColor=white" alt="Lambda" />
    <img src="https://img.shields.io/badge/Dynatrace-1496FF?logo=dynatrace&logoColor=white" alt="Dynatrace" />
    <img src="https://img.shields.io/badge/Python-3776AB?logo=python&logoColor=white" alt="Python" />
    <img src="https://img.shields.io/badge/Chaos_Engineering-red?logo=linux&logoColor=white" alt="Chaos" />
  </p>
</div>

---

This repository demonstrates advanced Site Reliability Engineering (SRE) practices applied to highly critical financial systems (e.g., Core Banking). It showcases Infrastructure as Code (IaC), enterprise observability powered by **Dynatrace**, and automated incident remediation.

## 🏗️ Architecture

- **Multi-AZ Infrastructure:** Provisioned via `Terraform`, utilizing Auto Scaling Groups across 3 isolated Availability Zones.
- **DNS Failover:** Active-Passive routing via AWS Route53 Health Checks.
- **Auto-Remediation:** An event-driven AWS Lambda function (Python) that detects AZ anomalies, quarantines the failing infrastructure, and scales up disaster recovery environments in seconds.

## 🔥 Chaos Engineering: The "AZ Blackhole"

To prove the resilience of this architecture, we employ Chaos Engineering.
The `chaos-engineering/az_blackhole.sh` script simulates a complete network partition of `us-east-1a` by dynamically modifying VPC Network ACLs to drop all traffic. This allows us to validate our SLIs, SLOs, and auto-remediation logic in real-time.

## 📊 Dynatrace Observability & AI Root Cause Analysis

In high-stakes banking environments, standard metrics aren't enough. We utilize **Dynatrace OneAgent** for full-stack observability. 
- **Davis AI:** Automatically detects the AZ network partition, correlates the infrastructure failure with the spike in 5xx HTTP errors, and generates a precise Problem Card.
- **Automated Webhooks:** Dynatrace instantly fires a webhook to an AWS SNS topic, triggering our Lambda Auto-Remediation sequence with zero human intervention.

## 📚 Incident Management

Professional SRE teams learn from failure. Review our [Incident Postmortem (POSTMORTEM_INCIDENT_001.md)](POSTMORTEM_INCIDENT_001.md) to see how we conduct Blameless RCAs (Root Cause Analysis) using the "5 Whys" methodology following a simulated outage.
