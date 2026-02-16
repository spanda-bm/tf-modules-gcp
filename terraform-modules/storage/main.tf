###############################################
# Google Cloud Storage Bucket Resource
###############################################

resource "google_storage_bucket" "bucket" {
  project       = var.project_id
  name          = local.bucket_name
  location      = var.location
  storage_class = var.storage_class
  force_destroy = var.force_destroy

  # SECURITY: Uniform bucket-level access enforced (non-overridable)
  uniform_bucket_level_access {
    enabled = true
  }

  # SECURITY: Enable versioning if specified (optional feature)
  dynamic "versioning" {
    for_each = var.versioning_enabled ? [1] : []
    content {
      enabled = true
    }
  }

  # SECURITY: Encryption configuration based on classification
  encryption {
    default_kms_key_name = local.enable_cmek ? var.customer_managed_encryption_key_name : null
  }

  # SECURITY: Enable Cloud Audit Logs for access auditing
  dynamic "logging" {
    for_each = var.audit_logging_enabled ? [1] : []
    content {
      log_bucket        = local.audit_log_bucket
      log_object_prefix = "bucket-access-logs/${local.bucket_name}/"
    }
  }

  # CORS Configuration (optional allow-list for cross-origin requests)
  dynamic "cors" {
    for_each = var.cors_rules
    content {
      allowed_methods   = cors.value.allowed_methods
      allowed_origins   = cors.value.allowed_origins
      allowed_headers   = try(cors.value.allowed_headers, null)
      expose_headers    = try(cors.value.expose_headers, null)
      max_age_seconds   = try(cors.value.max_age_seconds, null)
    }
  }

  # Lifecycle Rules (repeatable for retention and archival)
  dynamic "lifecycle_rule" {
    for_each = var.lifecycle_rules
    content {
      action {
        type          = lifecycle_rule.value.action.type
        storage_class = try(lifecycle_rule.value.action.storage_class, null)
      }

      condition {
        age_days              = try(lifecycle_rule.value.condition.age_days, null)
        is_live               = try(lifecycle_rule.value.condition.is_live, null)
        created_before        = try(lifecycle_rule.value.condition.created_before, null)
        num_newer_versions    = try(lifecycle_rule.value.condition.num_newer_versions, null)
        matches_storage_class = try(lifecycle_rule.value.condition.matches_storage_class, null)
        matches_prefix        = try(lifecycle_rule.value.condition.matches_prefix, null)
        matches_suffix        = try(lifecycle_rule.value.condition.matches_suffix, null)
      }
    }
  }

  # Apply all labels (mandatory + optional)
  labels = local.all_labels

  depends_on = [
    null_resource.region_validation,
    null_resource.cmek_requirement,
    null_resource.public_access_guard,
    null_resource.uniform_access_requirement
  ]
}

###############################################
# IAM Bindings (Flattened Format)
###############################################

resource "google_storage_bucket_iam_member" "members" {
  for_each = {
    for binding in local.iam_bindings_flattened :
    "${binding.role}-${binding.principal}" => binding
  }

  bucket = google_storage_bucket.bucket.name
  role   = each.value.role
  member = each.value.principal
}
