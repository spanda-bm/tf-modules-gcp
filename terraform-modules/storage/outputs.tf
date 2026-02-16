###############################################
# Basic Outputs
###############################################

output "bucket_id" {
  description = "Bucket resource ID"
  value       = google_storage_bucket.bucket.id
}

output "bucket_name" {
  description = "GCS bucket name (globally unique)"
  value       = google_storage_bucket.bucket.name
}

output "bucket_self_link" {
  description = "Self link of the bucket resource"
  value       = google_storage_bucket.bucket.self_link
}

output "bucket_url" {
  description = "GCS bucket URL (gs:// format)"
  value       = "gs://${google_storage_bucket.bucket.name}"
}

###############################################
# Sensitive Outputs
###############################################

output "customer_managed_encryption_key_name" {
  description = "CMEK key name used for bucket encryption (if configured)"
  value       = local.enable_cmek ? var.customer_managed_encryption_key_name : null
  sensitive   = true
}

###############################################
# Compliance & Audit Outputs
###############################################

output "compliance_summary" {
  description = "Boolean map of compliance/security controls status"
  value = {
    encryption_enabled          = true
    audit_logging_enabled       = var.audit_logging_enabled
    uniform_access_enforced     = google_storage_bucket.bucket.uniform_bucket_level_access[0].enabled
    private_access_default      = true
    data_residency_australia    = contains(["australia-southeast1", "australia-southeast2"], var.location)
    cmek_enforced_for_sensitive = local.enable_cmek
  }
}

output "bucket_metadata" {
  description = "Bucket metadata for documentation and auditing"
  value = {
    classification     = var.classification
    location           = var.location
    storage_class      = var.storage_class
    versioning_enabled = var.versioning_enabled
    labels             = local.all_labels
  }
}

output "iam_bindings_summary" {
  description = "Summary of applied IAM bindings"
  value = {
    total_bindings = length(local.iam_bindings_flattened)
    roles_applied  = distinct([for b in local.iam_bindings_flattened : b.role])
  }
}
