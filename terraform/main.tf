# AWS Multi-AZ Resilient Architecture
# Designed for Core Banking Systems

provider "aws" {
  region = "us-east-1"
}

# Auto Scaling Group spanning 3 Availability Zones
resource "aws_autoscaling_group" "core_banking_asg" {
  name                 = "bancolombia-core-txn-asg"
  vpc_zone_identifier  = ["subnet-az1", "subnet-az2", "subnet-az3"]
  min_size             = 3
  max_size             = 15
  desired_capacity     = 6
  target_group_arns    = [aws_lb_target_group.core_banking_tg.arn]
  
  health_check_type    = "ELB"
  health_check_grace_period = 300

  tag {
    key                 = "Environment"
    value               = "Production"
    propagate_at_launch = true
  }
}

# Route53 DNS Failover Routing Policy
resource "aws_route53_record" "primary_api" {
  zone_id = "Z0123456789ABCDEF"
  name    = "api.bancolombia-core.com"
  type    = "A"

  failover_routing_policy {
    type = "PRIMARY"
  }

  set_identifier = "Primary-US-East-1"
  health_check_id = aws_route53_health_check.primary_health.id

  alias {
    name                   = aws_lb.primary_alb.dns_name
    zone_id                = aws_lb.primary_alb.zone_id
    evaluate_target_health = true
  }
}
