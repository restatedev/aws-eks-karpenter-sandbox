# Sends S3 traffic in the region to S3 directly instead of through the NAT gateway, which
# charges per GB processed. Snapshots are the bulk of it, and ECR serves image layers from S3.
# A gateway endpoint has no charge of its own.
#
# The VPC comes from Nuon's CloudFormation stack, which composes no endpoints, so the sandbox
# adds it. The route tables are the stack's public and private ones, found by the install tag;
# the VPC's main route table has no subnets and carries no such tag.
#
# Restate's own BYOC composition does the same (restate-cloud byoc/functions/go-templating-dir/
# templates/byoc-infra/aws/s3-gateway-endpoint.yaml.tmpl). Keep the two in step.

data "aws_route_tables" "install" {
  vpc_id = var.vpc_id

  tags = {
    "install.nuon.co/id" = var.nuon_id
  }
}

resource "aws_vpc_endpoint" "s3" {
  vpc_id            = data.aws_vpc.vpc.id
  service_name      = "com.amazonaws.${var.region}.s3"
  vpc_endpoint_type = "Gateway"
  route_table_ids   = data.aws_route_tables.install.ids

  tags = merge(local.tags, {
    Name = "${var.nuon_id}-s3"
  })
}
