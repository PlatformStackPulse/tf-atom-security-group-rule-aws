# Unit Tests for tf-atom-security-group-rule-aws
#
# These tests use a mock AWS provider — no real AWS calls are made, and no
# credentials are required. They run at `command = plan`, so every asserted
# value must be KNOWN at plan time (the tf-label id string, plan-known counts,
# input pass-throughs, and the null branch of count=0 resources). Computed
# attributes such as a rule's real `id`/`arn` are unknown under a mock provider
# and must NOT be asserted on.
#
# Run with:         terraform test -test-directory=tests/unit
# Run verbose:      terraform test -test-directory=tests/unit -verbose
# Run a single one: terraform test -test-directory=tests/unit -run "creates_when_enabled"

mock_provider "aws" {}

variables {
  # tf-label (null-label) identity inputs
  namespace = "eg"
  stage     = "test"
  name      = "thing"

  # Module-specific required inputs
  security_group_id = "sg-0123456789abcdef0"
  rule_type         = "ingress"
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
  cidr_ipv4         = "10.0.0.0/16"
  description       = "Allow HTTPS from the VPC"
}

# ---------------------------------------------------------------------------
# Test: with enabled = true and rule_type = ingress, exactly one ingress rule
# is planned and no egress rule is planned. Assertions are on plan-known values.
# ---------------------------------------------------------------------------
run "creates_when_enabled" {
  command = plan

  assert {
    condition     = output.enabled == true
    error_message = "enabled output should be true when the module is enabled"
  }

  assert {
    condition     = length(aws_vpc_security_group_ingress_rule.ingress) == 1
    error_message = "exactly one ingress rule should be planned for rule_type = ingress"
  }

  assert {
    condition     = length(aws_vpc_security_group_egress_rule.egress) == 0
    error_message = "no egress rule should be planned for rule_type = ingress"
  }

  assert {
    condition     = output.egress_rule_id == null
    error_message = "egress_rule_id should be null when rule_type = ingress"
  }
}

# ---------------------------------------------------------------------------
# Test: rule_type = egress creates exactly one egress rule and no ingress rule.
# ---------------------------------------------------------------------------
run "creates_egress_rule" {
  command = plan

  variables {
    rule_type = "egress"
  }

  assert {
    condition     = length(aws_vpc_security_group_egress_rule.egress) == 1
    error_message = "exactly one egress rule should be planned for rule_type = egress"
  }

  assert {
    condition     = length(aws_vpc_security_group_ingress_rule.ingress) == 0
    error_message = "no ingress rule should be planned for rule_type = egress"
  }

  assert {
    condition     = output.ingress_rule_id == null
    error_message = "ingress_rule_id should be null when rule_type = egress"
  }
}

# ---------------------------------------------------------------------------
# Test: with enabled = false, no rules are planned at all and the id outputs
# are null (count = 0 on both resources, so these are plan-known nulls).
# ---------------------------------------------------------------------------
run "disabled_creates_nothing" {
  command = plan

  variables {
    enabled = false
  }

  assert {
    condition     = output.enabled == false
    error_message = "enabled output should be false when enabled = false"
  }

  assert {
    condition     = length(aws_vpc_security_group_ingress_rule.ingress) == 0
    error_message = "no ingress rule should be planned when disabled"
  }

  assert {
    condition     = length(aws_vpc_security_group_egress_rule.egress) == 0
    error_message = "no egress rule should be planned when disabled"
  }

  assert {
    condition     = output.ingress_rule_id == null
    error_message = "ingress_rule_id should be null when disabled"
  }
}
