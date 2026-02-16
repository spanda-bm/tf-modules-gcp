###############################################
# SECURITY: Mandatory variables for module identity
###############################################

variable "project_id" {
  description = "GCP project ID where the bucket will be provisioned"
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9-]{1,30}$", var.project_id))
    error_message = "project_id must be a valid GCP project ID (lowercase letters, numbers, hyphens; 1-30 characters)."
  }
}

variable "bucket_name_prefix" {
  description = "Prefix for GCS bucket name (must be globally unique when combined with suffix). Lowercase letters, numbers, hyphens only."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9-]*[a-z0-9]$", var.bucket_name_prefix)) && length(var.bucket_name_prefix) >= 3
    error_message = "bucket_name_prefix must start and end with alphanumeric character; contain only lowercase letters, numbers, hyphens; minimum 3 characters."
  }
}

###############################################
# SECURITY: Data classification and residency
###############################################

variable "classification" {
  description = "Data classification level for the bucket (determines encryption and access controls)"
  type        = string

  validation {
    condition     = contains(["public", "internal", "confidential", "restricted"], var.classification)
    error_message = "classification must be one of: public, internal, confidential, restricted."
  }
}

variable "location" {
  description = "SECURITY: GCS bucket location (restricted to Australian regions for data residency compliance)"
  type        = string

  validation {
    condition     = contains(["australia-southeast1", "australia-southeast2"], var.location)
    error_message = "SECURITY: location must be australia-southeast1 or australia-southeast2 (data residency enforcement)."
  }
}

###############################################
# SECURITY: Encryption key configuration
###############################################

variable "customer_managed_encryption_key_name" {
  description = "SECURITY: Cloud KMS key name for CMEK (required for confidential/restricted classification). Format: projects/{project}/locations/{location}/keyRings/{ring}/cryptoKeys/{key}"
  type        = string
  default     = null

  validation {
    condition = var.customer_managed_encryption_key_name == null || (
      can(regex("^projects/.+/locations/.+/keyRings/.+/cryptoKeys/.+$", var.customer_managed_encryption_key_name))
    )
    error_message = "customer_managed_encryption_key_name must be a valid Cloud KMS key name or null."
  }
}

###############################################
# Bucket Configuration
###############################################

variable "storage_class" {
  description = "GCS storage class for the bucket (STANDARD, NEARLINE, COLDLINE, ARCHIVE)"
  type        = string
  default     = "STANDARD"

  validation {
    condition     = contains(["STANDARD", "NEARLINE", "COLDLINE", "ARCHIVE"], var.storage_class)
    error_message = "storage_class must be one of: STANDARD, NEARLINE, COLDLINE, ARCHIVE."
  }
}

variable "versioning_enabled" {
  description = "Enable object versioning on the bucket"
  type        = bool
  default     = false
}

variable "force_destroy" {
  description = "Allow Terraform to destroy the bucket even if it contains objects (use with caution)"
  type        = bool
  default     = false
}

###############################################
# Access Control (IAM Bindings)
###############################################

variable "iam_bindings" {
  description = "IAM role bindings for the bucket (flattened format: role -> list of principals)"
  type = map(list(string))
  default = {}

  validation {
    condition = alltrue([
      for role, principals in var.iam_bindings :
      can(regex("^roles/storage\\.", role))
    ])
    error_message = "Each role must be a valid GCS IAM role (e.g., roles/storage.objectViewer)."
  }
}

###############################################
# Audit Logging
###############################################

variable "audit_logging_enabled" {
  description = "SECURITY: Enable Cloud Audit Logs for bucket access (enforced for compliance)"
  type        = bool
  default     = true
}

variable "audit_logging_destination_project_id" {
  description = "GCP project ID for audit log destination (if different from main project)"
  type        = string
  default     = null
}

###############################################
# Lifecycle Rules
###############################################

variable "lifecycle_rules" {
  description = "Lifecycle rules for object retention and archival (repeatable)"
  type = list(object({
    action = object({
      type          = string         # SetStorageClass, Delete, AbortIncompleteMultipartUpload
      storage_class = optional(string)
    })
    condition = object({
      age_days                   = optional(number)
      is_live                    = optional(bool)
      created_before             = optional(string)
      num_newer_versions         = optional(number)
      matches_storage_class      = optional(list(string))
      matches_prefix             = optional(list(string))
      matches_suffix             = optional(list(string))
      matches_has_suffix         = optional(bool)
    })
  }))
  default = []
}

###############################################
# CORS Configuration
###############################################

variable "cors_rules" {
  description = "CORS configuration for cross-origin requests (optional allow-list)"
  type = list(object({
    allowed_methods    = list(string)
    allowed_origins    = list(string)
    allowed_headers    = optional(list(string))
    expose_headers     = optional(list(string))
    max_age_seconds    = optional(number)
  }))
  default = []
}

###############################################
# Labels
###############################################

variable "environment" {
  description = "Environment label (mandatory): e.g., prod, staging, dev"
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9-]{1,32}$", var.environment))
    error_message = "environment must be lowercase alphanumeric with hyphens, 1-32 characters."
  }
}

variable "appservice" {
  description = "Application/service label (mandatory): e.g., data-pipeline, analytics"
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9-]{1,32}$", var.appservice))
    error_message = "appservice must be lowercase alphanumeric with hyphens, 1-32 characters."
  }
}

variable "cost_center" {
  description = "Cost center label (mandatory): e.g., CC-001"
  type        = string

  validation {
    condition     = can(regex("^[A-Za-z0-9-]{1,32}$", var.cost_center))
    error_message = "cost_center must be alphanumeric with hyphens, 1-32 characters."
  }
}

variable "labels" {
  description = "Additional custom labels to apply to the bucket (merged with mandatory labels)"
  type        = map(string)
  default     = {}

  validation {
    condition = alltrue([
      for key, value in var.labels :
      !contains(["environment", "appservice", "cost_center", "classification"], key)
    ])
    error_message = "labels cannot override mandatory keys: environment, appservice, cost_center, classification."
  }
}
