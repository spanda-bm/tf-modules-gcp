# GCS Storage Module Specification

## Module Overview
Reusable Terraform module for provisioning Google Cloud Storage buckets with enforced security defaults.

## Design Approach Selected
**Approach: Unified Bucket Module with Classification-Driven Security**

### Rationale
- Single module handles all bucket classifications (public, internal, confidential, restricted)
- Classification drives security controls (encryption, logging, access)
- Flexible but constrained defaults prevent misconfiguration
- Clear separation of concerns between variables, locals, and outputs

### Alternative Approaches Rejected
1. **Multiple Module Approach** (one per classification)
   - ❌ Violates DRY principle; would require 4 separate modules
   - ❌ Duplicates security logic across modules
   - ✅ Benefit: Simpler per-module logic (outweighed by maintenance cost)

2. **Minimal Module Approach** (raw bucket + optional security)
   - ❌ Security defaults would be optional (violates spec constraint)
   - ❌ Risk of insecure deployments
   - ✅ Benefit: Maximum flexibility (unacceptable risk)

### Selected Release Strategy
**Strategy: Semantic Versioning with Classification-Based Release Tags**

- Version scheme: MAJOR.MINOR.PATCH (semver)
- Initial release: v1.0.0
- Trigger path: `terraform-modules/storage/VERSION.txt`
- Auto-generated releases on main branch, prerelease for branches
- Independent of other modules via VERSION.txt file

### Alternative Strategies Rejected
1. **Calendar-Based Versioning (YYYY.MM.DD)**
   - ❌ Doesn't reflect breaking changes
   - ✅ Benefit: Clear release dates (insufficient for Terraform)

2. **Single Repo-Wide Version**
   - ❌ Violates independent versioning requirement
   - ❌ Tight coupling between modules
   - ✅ Benefit: Simpler (unacceptable)

---

## Technical Specifications

### Bucket Features
- **Naming**: User-provided with `bucket_name_prefix` validation
- **Location**: Australia regions only (au-southeast1, au-southeast2)
- **Storage Class**: Configurable (STANDARD, NEARLINE, COLDLINE, ARCHIVE)
- **Versioning**: Optional (default: disabled)
- **Lifecycle Rules**: Optional (repeatable blocks)
- **CORS**: Optional configuration
- **Website**: Out of scope (not implemented)

### Security Requirements (Non-Negotiable)

#### Encryption at Rest
- **Public/Internal**: Google-managed encryption (GMEK) default
- **Confidential/Restricted**: Customer-managed encryption (CMEK) required
  - `customer_managed_encryption_key_name` must be provided
  - Validation: precondition ensures CMEK for restricted data

#### Encryption in Transit
- **Uniform Bucket-Level Access**: Required (enforced via precondition)
- **HTTP Only**: Disabled (TLS enforced)
- **Cross-Origin**: Restricted via CORS (optional allow-list)

#### Access Control & Audit
- **Private Access**: Enabled by default
- **Public Bindings**: Rejected if classification not "public" (precondition)
- **IAM Bindings**: Flattened, support principal types (user, serviceAccount, group)
- **Audit Logging**: Enabled with destination bucket (configurable)
- **Object Lifecycle**: Logs accessible via metadata

#### Data Residency
- **Allowed Regions**: australia-southeast1, australia-southeast2 only
- **Validation**: Precondition rejects non-AU regions

### Labels (Mandatory)
All buckets tagged with required labels:
- `environment`: e.g., prod, staging, dev (user-provided)
- `appservice`: e.g., data-pipeline, analytics (user-provided)
- `cost_center`: e.g., CC-001 (user-provided)
- `classification`: public, internal, confidential, restricted (validated enum)
- `module`: "terraform-gcs-storage" (auto-added)
- `managed_by`: "terraform" (auto-added)

---

## Variable Design

### Required Variables
```
bucket_name_prefix (string): Prefix for global bucket name (must be valid GCS name)
location (string): au-southeast1 or au-southeast2
classification (string): public, internal, confidential, restricted
project_id (string): GCP project ID
```

### Conditional Required Variables
```
customer_managed_encryption_key_name (string): Required if classification is confidential or restricted
```

### Optional Variables with Secure Defaults
```
versioning_enabled (bool): Default = false
storage_class (string): Default = "STANDARD"
force_destroy (bool): Default = false
uniform_bucket_level_access (bool): Default = true (enforced)
audit_logging_enabled (bool): Default = true (enforced)
audit_logging_destination (string): Default = "{project_id}-audit-logs"
```

### Optional Complex Variables
```
iam_bindings (list of objects): IAM role bindings
  - role (string)
  - principals (list of strings)
  - condition (optional object): deny_policies conditions

lifecycle_rules (list of objects): Repeatable lifecycle rules
  - action (object): SetStorageClass, Delete, etc.
  - condition (object): age, numNewerVersions, etc.

cors_rules (list of objects): CORS configuration
  - allowed_methods (list): GET, POST, etc.
  - allowed_origins (list): domain URLs
  - max_age_seconds (number)
```

---

## Outputs

### Basic Outputs
- `bucket_id`: Bucket resource ID
- `bucket_name`: Bucket name
- `bucket_self_link`: Bucket self-link URL
- `bucket_url`: gs:// URL for bucket

### Sensitive Outputs
- `encryption_key_name`: CMEK key name (sensitive if configured)

### Compliance Outputs
- `compliance_summary`: Boolean map
  - `encryption_enabled`: true
  - `audit_logging_enabled`: true
  - `uniform_access_enforced`: true
  - `private_access_default`: true

---

## Constraints & Validation

### Preconditions (Enforced Before Resource Creation)
1. **Region Whitelist**: `location` in [au-southeast1, au-southeast2]
2. **CMEK Requirement**: If classification in [confidential, restricted], `customer_managed_encryption_key_name` must be provided
3. **Uniform Access**: Always true (non-overridable)
4. **Public Bindings Guard**: If any IAM binding contains "allUsers" or "allAuthenticatedUsers", classification must be "public"

### Locals (Security Logic)
- Auto-apply standard labels
- Merge user labels with mandatory labels (mandatory first)
- Compute encryption configuration based on classification
- Validate lifecycle rules format

---

## Files to Create
```
terraform-modules/storage/
├── main.tf           # Bucket resource, IAM, lifecycle
├── variables.tf      # Variable definitions with validation
├── locals.tf         # Labels, encryption logic
├── outputs.tf        # Basic, sensitive, compliance
├── versions.tf       # Terraform & provider versions
├── README.md         # Usage guide, security features
├── CHANGELOG.md      # Version history (starting v1.0.0)
├── VERSION.txt       # Release version (1.0.0)
```

---

## Testing Strategy
- Format validation: `terraform fmt`
- Syntax validation: `terraform validate`
- Manual checks for preconditions with invalid inputs

---

## Release Automation Integration
- Trigger: Changes to `terraform-modules/storage/VERSION.txt`
- Calls: `module-common-release` workflow with module_name=storage
- Auto-tag: v{version} from VERSION.txt
- Auto-release: Creates GitHub release with module code

