# Documented single-resource variant.
#
# This atom represents ONE logical security-group rule. AWS split the modern
# API into two distinct, mutually-exclusive resource types
# (aws_vpc_security_group_ingress_rule / aws_vpc_security_group_egress_rule),
# so there is no single resource that covers both directions. The unified
# aws_security_group_rule is deprecated and must not be used. The var.rule_type
# discriminator guarantees exactly one of the two blocks is ever created.

resource "aws_vpc_security_group_ingress_rule" "ingress" {
  count = module.this.enabled && var.rule_type == "ingress" ? 1 : 0

  security_group_id            = var.security_group_id
  description                  = var.description
  from_port                    = var.from_port
  to_port                      = var.to_port
  ip_protocol                  = var.ip_protocol
  cidr_ipv4                    = var.cidr_ipv4
  referenced_security_group_id = var.referenced_security_group_id

  tags = module.this.tags
}

resource "aws_vpc_security_group_egress_rule" "egress" {
  count = module.this.enabled && var.rule_type == "egress" ? 1 : 0

  security_group_id            = var.security_group_id
  description                  = var.description
  from_port                    = var.from_port
  to_port                      = var.to_port
  ip_protocol                  = var.ip_protocol
  cidr_ipv4                    = var.cidr_ipv4
  referenced_security_group_id = var.referenced_security_group_id

  tags = module.this.tags
}
