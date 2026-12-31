# CloudWatch alarm on ALB 5xx errors

resource "aws_cloudwatch_metric_alarm" "nodeApp_5xx" {
  alarm_name          = "${var.environment}-nodeApp-5xx-errors"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 1
  metric_name         = "HTTPCode_ELB_5XX_Count"
  namespace           = "AWS/ApplicationELB"
  period              = var.alarm_period
  statistic           = "Sum"
  threshold           = var.alarm_threshold
  alarm_description   = "Node App returned ${var.alarm_threshold}+ 5xx errors"
  alarm_actions       = [aws_sns_topic.alerts.arn]

  dimensions = {
    LoadBalancer = aws_lb.nodeApp.arn_suffix
  }

  treat_missing_data = "notBreaching"
}

resource "aws_sns_topic" "alerts" {
  name = "${var.environment}-nodeApp-alerts"
}
