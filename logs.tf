locals {
  // Built from names, never looked up, so a missing log group cannot fail the plan.
  log_group_arns = [
    for name in compact([local.cloudwatch_log_group_pg, local.cloudwatch_log_group_upgrade]) :
    "arn:aws:logs:${local.region}:${local.account_id}:log-group:${name}"
  ]
}

// Assumed by the Nullstone agent to read logs and metrics; no long-lived keys.
resource "aws_iam_role" "log_reader" {
  name               = "log-reader-${local.resource_name}"
  tags               = local.tags
  assume_role_policy = data.aws_iam_policy_document.log_reader_assume.json
}

data "aws_iam_policy_document" "log_reader_assume" {
  statement {
    effect = "Allow"

    actions = [
      "sts:AssumeRole",
      "sts:SetSourceIdentity",
    ]

    principals {
      type        = "AWS"
      identifiers = [local.ns_agent_user_arn]
    }
  }
}

resource "aws_iam_role_policy" "log_reader" {
  name   = "AllowReadLogsAndMetrics"
  role   = aws_iam_role.log_reader.name
  policy = data.aws_iam_policy_document.log_reader.json
}

data "aws_iam_policy_document" "log_reader" {
  dynamic "statement" {
    for_each = length(local.log_group_arns) > 0 ? [1] : []

    content {
      sid    = "AllowReadLogs"
      effect = "Allow"

      actions = [
        "logs:Get*",
        "logs:List*",
        "logs:StartQuery",
        "logs:StopQuery",
        "logs:TestMetricFilter",
        "logs:Filter*"
      ]

      // Log group actions need the bare ARN; log stream actions need the `:*` form.
      resources = flatten([for arn in local.log_group_arns : [arn, "${arn}:*"]])
    }
  }

  statement {
    sid       = "AllowGetMetrics"
    effect    = "Allow"
    resources = ["*"] // Metrics cannot be restricted by resource

    actions = [
      "cloudwatch:GetMetricData",
      "cloudwatch:GetMetricStatistics",
      "cloudwatch:ListMetrics",
    ]
  }
}
