output "namespace_name" {
  value = kubernetes_namespace_v1.app_namespace.metadata[0].name
}