# GCS Storage Module

Reusable Terraform module for provisioning Google Cloud Storage (GCS) buckets with enforced security defaults, data residency compliance, and flexible configuration.

## Overview

This module enables secure, consistent GCS bucket provisioning across Google Cloud projects while enforcing:
- **Security defaults**: Encryption (GMEK/CMEK), audit logging, private access
- **Data residency**: Australia-only regions (au-southeast1, au-southeast2)
- **Compliance**: Mandatory labels, uniform bucket-level access, precondition-based validation
- **Flexibility**: Optional features (versioning, lifecycle rules, CORS, IAM bindings)

### Data Classifications Supported

| Classification | Encryption   | Use Case |
|---|---|---|
| `public` | GMEK | Public-facing data, CDN assets |
| `internal` | GMEK | Internal team data, logs |
| `confidential` | CMEK | Sensitive business data |
| `restricted` | CMEK | PII, regulated data, audit logs |

**CMEK** (Customer-Managed Encryption Keys) is **required** for `confidential` and `restricted` classifications.

## Security Features

✅ **Encryption at Rest**
- Google-managed encryption (GMEK) for public/internal data
- Customer-managed encryption (CMEK) for confidential/restricted data

✅ **Encryption in Transit**
- TLS enforced (HTTP disabled)

✅ **Access Control**
- Uniform bucket-level access (enforced, non-overridable)
- Private access by default
- IAM bindings with public access guard

✅ **Audit Logging**
- Cloud Audit Logs enabled by default
- Configurable destination bucket

✅ **Data Residency**
- Restricted to Australia regions only (au-southeast1, au-southeast2)
- Enforced via precondition

✅ **Label Enforcement**
- Mandatory keys: `environment`, `appservice`, `cost_center`, `classification`
- Prevents misconfiguration

## Usage

### Basic Example (Public Bucket)

```hcl
module "public_bucket" {
  source = "git::https://github.com/your-org/tf-modules-gcp.git//terraform-modules/storage?ref=v1.0.0"

  project_id         = "my-gcp-project"
  bucket_name_prefix = "my-app"
  classification     = "public"
  location           = "australia-southeast1"
  
  environment  = "prod"
  appservice   = "data-pipeline"
  cost_center  = "CC-001"
}
```

### Sensitive Data Bucket with CMEK

```hcl
module "confidential_bucket" {
  source = "git::https://github.com/your-org/tf-modules-gcp.git//terraform-modules/storage?ref=v1.0.0"

  project_id         = "my-gcp-project"
  bucket_name_prefix = "confidential-data"
  classification     = "confidential"
  location           = "australia-southeast2"
  
  # SECURITY: CMEK required for confidential classification
  customer_managed_encryption_key_name = "projects/my-kms-project/locations/australia-southeast1/keyRings/my-ring/cryptoKeys/my-key"
  
  environment  = "prod"
  appservice   = "analytics"
  cost_center  = "CC-002"
  
  # Optional: Enable versioning
  versioning_enabled = true
  
  # Optional: Add lifecycle rules
  lifecycle_rules = [
    {
      action = {
        type          = "SetStorageClass"
        storage_class = "NEARLINE"
      }
      condition = {
        age_days = 30
      }
    }
  ]
}
```

### With IAM Bindings

```hcl
module "shared_bucket" {
  source = "git::https://github.com/your-org/tf-modules-gcp.git//terraform-modules/storage?ref=v1.0.0"

  project_id         = "my-gcp-project"
  bucket_name_prefix = "shared-data"
  classification     = "internal"
  location           = "australia-southeast1"
  
  environment  = "prod"
  appservice   = "analytics"
  cost_center  = "CC-001"
  
  # Grant read access to service account and team
  iam_bindings = {
    "roles/storage.objectViewer" = [
      "serviceAccount:analytics-pipeline@my-project.iam.gserviceaccount.com",
      "group:analytics-team@company.com"
    ]
    "roles/storage.admin" = [
      "user:admin@company.com"
    ]
  }
}
```

## Inputs

### Required Inputs

| Name | Type | Description |
|------|------|---|
| `project_id` | string | GCP project ID where the bucket will be provisioned |
| `bucket_name_prefix` | string | Prefix for GCS bucket name (globally unique when combined with suffix; lowercase letters, numbers, hyphens) |
| `classification` | string | Data classification: `public`, `internal`, `confidential`, `restricted` |
| `location` | string | Bucket location: `australia-southeast1` or `australia-southeast2` |
| `environment` | string | Environment label (mandatory): e.g., prod, staging, dev |
| `appservice` | string | Application/service label (mandatory): e.g., data-pipeline, analytics |
| `cost_center` | string | Cost center label (mandatory): e.g., CC-001 |

### Conditionally Required Inputs

| Name | Type | Description | Condition |
|------|------|---|---|
| `customer_managed_encryption_key_name` | string | Cloud KMS key name for CMEK (format: `projects/{project}/locations/{location}/keyRings/{ring}/cryptoKeys/{key}`) | Required if `classification` is `confidential` or `restricted` |

### Optional Inputs

| Name | Type | Default | Description |
|------|------|---|---|
| `storage_class` | string | `"STANDARD"` | Storage class: `STANDARD`, `NEARLINE`, `COLDLINE`, `ARCHIVE` |
| `versioning_enabled` | bool | `false` | Enable object versioning on the bucket |
| `force_destroy` | bool | `false` | Allow Terraform to destroy bucket even if it contains objects (use with caution) |
| `audit_logging_enabled` | bool | `true` | Enable Cloud Audit Logs (enforced by default) |
| `audit_logging_destination_project_id` | string | `null` | GCP project ID for audit log destination (if different from main project) |
| `iam_bindings` | map(list(string)) | `{}` | IAM role bindings (flattened format: role → list of principals) |
| `lifecycle_rules` | list(object) | `[]` | Lifecycle rules for object retention and archival (repeatable) |
| `cors_rules` | list(object) | `[]` | CORS configuration for cross-origin requests (optional allow-list) |
| `labels` | map(string) | `{}` | Custom labels to apply to the bucket (merged with mandatory labels) |

### Input Validation

- **region**: Restricted to Australia only (au-southeast1, au-southeast2)
- **classification**: Must be one of: public, internal, confidential, restricted
- **cmek_requirement**: CMEK required if classification is confidential or restricted
- **public_access**: allUsers/allAuthenticatedUsers only allowed if classification is public

## Outputs

| Name | Type | Description | Sensitive |
|------|------|---|---|
| `bucket_id` | string | Bucket resource ID | No |
| `bucket_name` | string | GCS bucket name (globally unique) | No |
| `bucket_self_link` | string | Self link of the bucket resource | No |
| `bucket_url` | string | GCS bucket URL (gs:// format) | No |
| `customer_managed_encryption_key_name` | string | CMEK key name if configured | Yes |
| `compliance_summary` | map(bool) | Boolean map of compliance/security controls status | No |
| `bucket_metadata` | object | Bucket metadata for documentation and auditing | No |
| `iam_bindings_summary` | object | Summary of applied IAM bindings | No |

### Compliance Summary Output

```hcl
compliance_summary = {
  encryption_enabled          = true
  audit_logging_enabled       = true
  uniform_access_enforced     = true
  private_access_default      = true
  data_residency_australia    = true
  cmek_enforced_for_sensitive = true  # if classification is sensitive
}
```

## Compliance & Constraints

### Security Preconditions (Enforced Before Resource Creation)

1. **Region Whitelist**: `location` must be `australia-southeast1` or `australia-southeast2`
2. **CMEK Requirement**: If `classification` is `confidential` or `restricted`, `customer_managed_encryption_key_name` must be provided
3. **Uniform Access**: Always enforced (non-overridable)
4. **Public Bindings Guard**: `allUsers` or `allAuthenticatedUsers` only allowed if `classification` is `public`

### Labels (Mandatory)

All buckets automatically tagged with:
- `environment`: User-provided (required)
- `appservice`: User-provided (required)
- `cost_center`: User-provided (required)
- `classification`: User-provided (required)
- `module`: Automatically set to `terraform-gcs-storage`
- `managed_by`: Automatically set to `terraform`

## Testing

Validate the module:

```bash
terraform fmt -check terraform-modules/storage/
terraform validate terraform-modules/storage/
```

## Release & Versioning

This module follows [Semantic Versioning](https://semver.org/):

- **MAJOR**: Breaking changes (e.g., removed variables, incompatible behavior)
- **MINOR**: New features (backward compatible)
- **PATCH**: Bug fixes (backward compatible)

Releases are automatically triggered when `terraform-modules/storage/VERSION.txt` is updated.

**Current Version**: See [VERSION.txt](./VERSION.txt)

## Changelog

See [CHANGELOG.md](./CHANGELOG.md) for detailed release notes.

## Security Considerations

⚠️ **WARNING**: Do not disable security defaults:
- Uniform bucket-level access is enforced and cannot be disabled
- Audit logging cannot be disabled (use `audit_logging_enabled = false` at your own risk)
- CMEK is required for sensitive data classifications

For production use:
- Always enable versioning for critical data
- Regularly review and update lifecycle policies
- Monitor audit logs for unauthorized access
- Use CMEK for PII and regulated data

## Support

For issues, questions, or contributions, refer to the main repository documentation.

## License

See LICENSE file in the repository.
