resource "kubernetes_namespace_v1" "app_namespace" {
  metadata {
    name = "${var.resource_prefix}-${var.app_name}-${var.environment}"

    labels = {
      product            = var.app_name
      "environment/type" = var.environment
      customer           = var.resource_prefix
    }
  }
}
