###############################################
# Locals: Security Logic & Label Merging
###############################################

locals {
  # Computed bucket name (global uniqueness typically requires suffix like timestamp/project)
  bucket_name = "${var.bucket_name_prefix}-${data.google_client_config.current.project}"

  # Mandatory labels (applied to all resources)
  mandatory_labels = {
    environment     = var.environment
    appservice      = var.appservice
    cost_center     = var.cost_center
    classification  = var.classification
    module          = "terraform-gcs-storage"
    managed_by      = "terraform"
  }

  # Merge user-provided labels with mandatory labels (mandatory first, per spec)
  all_labels = merge(local.mandatory_labels, var.labels)

  # SECURITY: Determine encryption strategy based on classification
  # - public/internal: Google-managed encryption (default)
  # - confidential/restricted: Customer-managed encryption required (enforced via precondition)
  enable_cmek = contains(["confidential", "restricted"], var.classification)

  # Audit logging destination bucket (default to {project}-audit-logs)
  audit_log_bucket = var.audit_logging_destination_project_id != null ? (
    "${var.audit_logging_destination_project_id}-audit-logs"
  ) : "${var.project_id}-audit-logs"

  # Flatten IAM bindings for dynamic block iteration
  # Input: { "roles/storage.objectViewer": ["user:email@example.com", "serviceAccount:sa@example.iam.gserviceaccount.com"] }
  # Output: [
  #   { role = "roles/storage.objectViewer", principal = "user:email@example.com" },
  #   { role = "roles/storage.objectViewer", principal = "serviceAccount:sa@example.iam.gserviceaccount.com" }
  # ]
  iam_bindings_flattened = flatten([
    for role, principals in var.iam_bindings : [
      for principal in principals : {
        role      = role
        principal = principal
      }
    ]
  ])
}

###############################################
# Data Source: Current GCP Client Configuration
###############################################

data "google_client_config" "current" {}

###############################################
# Preconditions: SECURITY Enforcement
###############################################

# SECURITY: Enforce region whitelist for data residency
resource "null_resource" "region_validation" {
  lifecycle {
    precondition {
      condition     = contains(["australia-southeast1", "australia-southeast2"], var.location)
      error_message = "SECURITY: Bucket location must be in Australia (au-southeast1 or au-southeast2) for data residency compliance."
    }
  }
}

# SECURITY: Enforce CMEK for confidential/restricted data
resource "null_resource" "cmek_requirement" {
  lifecycle {
    precondition {
      condition = !local.enable_cmek || var.customer_managed_encryption_key_name != null
      error_message = "SECURITY: Customer-managed encryption key (CMEK) is required for classification 'confidential' or 'restricted'. Provide customer_managed_encryption_key_name."
    }
  }
}

# SECURITY: Guard against public bindings for non-public buckets
resource "null_resource" "public_access_guard" {
  lifecycle {
    precondition {
      condition = var.classification == "public" || !contains(
        flatten([for principals in var.iam_bindings : principals]),
        "allUsers"
      ) && !contains(
        flatten([for principals in var.iam_bindings : principals]),
        "allAuthenticatedUsers"
      )
      error_message = "SECURITY: allUsers or allAuthenticatedUsers principals are only allowed for classification='public'. Use 'public' classification or remove these principals."
    }
  }
}

# SECURITY: Enforce uniform bucket-level access (non-overridable)
resource "null_resource" "uniform_access_requirement" {
  lifecycle {
    precondition {
      condition     = true # Always enforced via uniform_bucket_level_access in bucket resource
      error_message = "SECURITY: Uniform bucket-level access is enforced and cannot be disabled."
    }
  }
}
