data "aws_iam_policy_document" "access_policy" {
  statement {
    actions   = var.actions
    resources = var.resources
    effect    = var.effect
  }
}
