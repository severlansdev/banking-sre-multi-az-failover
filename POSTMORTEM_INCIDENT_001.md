# 📄 INCIDENT POSTMORTEM: AZ us-east-1a Network Partition
**Date:** March 26, 2026  
**Authors:** SRE Team (Brayan Parra)  
**Status:** Resolved  
**Severity:** SEV-1 (Critical)  

## 1. Executive Summary
At 10:14 AM EST, a massive network partition occurred in AWS `us-east-1a`, causing a complete loss of connectivity to 33% of our Core Banking transactional nodes. Our SLI for Error Rate spiked from 0.01% to 8.5%. **Dynatrace Davis AI** detected the anomaly instantly, pinpointing the network layer as the root cause. The automated remediation system (Lambda Failover) was triggered via Dynatrace Webhooks and successfully rerouted traffic to `us-east-1b` and `us-east-1c` within 180 seconds. No data corruption occurred.

## 2. Impact
- **Downtime:** 3 minutes (180 seconds).
- **MTTR (Mean Time To Recovery):** 3 minutes.
- **Affected Users:** ~4,500 active sessions experienced a 503 error.
- **Financial Impact:** Estimated at $0 due to immediate retry mechanisms on the frontend client.

## 3. Timeline (EST)
- **10:14:00** - AWS `us-east-1a` loses external network connectivity.
- **10:14:12** - **Dynatrace OneAgent** detects sudden drop in RPS and spike in 5xx errors across the JVMs.
- **10:14:25** - **Dynatrace Davis AI** generates a Problem card, identifying the VPC partition as the root cause.
- **10:14:45** - Dynatrace Webhook triggers `CriticalAZFailure` SNS Topic.
- **10:15:00** - Auto-Remediation Lambda is invoked.
- **10:15:15** - Lambda quarantines the ASG in `us-east-1a` and scales up Secondary ASG.
- **10:17:00** - Route53 shifts 100% of DNS queries to healthy zones.
- **10:17:01** - Error rate drops back below 0.1%. SLI restored. Dynatrace automatically resolves the Problem.

## 4. Root Cause Analysis (5 Whys)
1. **Why did transactions fail?** The nodes in AZ-A became unreachable.
2. **Why were they unreachable?** A massive AWS network failure dropped all inbound/outbound packets.
3. **Why did it take 3 minutes to recover?** Route53 health checks require 3 consecutive failures (30 seconds each) + TTL propagation to shift traffic.
4. **Why did we drop sessions?** The frontend did not have an aggressive exponential backoff retry strategy.
5. **Why was the retry strategy missing?** It was deprecated in the last mobile app release.

## 5. Action Items
| Action | Owner | Priority | Ticket |
|--------|-------|----------|--------|
| Implement Exponential Backoff on Mobile Client | Mobile Team | High | SRE-401 |
| Reduce Route53 Health Check threshold to 10s | B. Parra | Medium | SRE-402 |
| Schedule Monthly AZ-Blackhole Chaos Tests | SRE Team | Low | SRE-403 |
