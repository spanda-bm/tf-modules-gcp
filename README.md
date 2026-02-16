# tf-modules-gcp

A monorepo of reusable, secure-by-default Terraform modules for Google Cloud Platform (GCP), with independent versioning, automated releases, and enforced security defaults.

## Overview

This repository provides production-ready Terraform modules for common GCP resources, with a strong focus on:

- **Security**: Enforced encryption, audit logging, data residency compliance
- **Compliance**: Mandatory labels, precondition-based validation, machine-readable compliance outputs
- **Reusability**: Common module standards, clear variable interfaces, comprehensive documentation
- **Release Automation**: Independent versioning per module, automatic GitHub releases, semver compatibility
- **Minimal Manual Intervention**: Preconditions prevent misconfiguration, validation catches errors early

## Repository Structure

```
tf-modules-gcp/
├── README.md                                    # This file
├── terraform-specs/
│   ├── terraform-module-spec.agent.md          # Common module standards (ALL modules must comply)
│   ├── terraform-module-spec.human.md          # Human-readable spec reference
│   └── module-specific-specs/
│       ├── storage-specs.md                    # Storage module design & requirements
│       └── [future-module]-specs.md            # Other module specifications
├── terraform-modules/
│   ├── storage/                                # GCS bucket module (v1.0.0)
│   │   ├── main.tf, variables.tf, locals.tf, outputs.tf, versions.tf
│   │   ├── README.md                          # Usage guide
│   │   ├── CHANGELOG.md                       # Release history
│   │   └── VERSION.txt                        # Version (triggers releases)
│   └── [future-modules]/                      # Additional modules
└── .github/
    ├── workflows/                             # Release automation workflows
    ├── copilot-instructions.md                # AI agent instructions (this repo)
    └── [other config]
```

## Available Modules

### [Storage (GCS)](terraform-modules/storage)

Reusable module for provisioning Google Cloud Storage buckets with enforced security defaults.

**Features:**
- ✅ Multiple data classifications (public, internal, confidential, restricted)
- ✅ Encryption at rest (GMEK by default, CMEK for sensitive data)
- ✅ Audit logging enabled by default
- ✅ Data residency enforcement (Australia regions only)
- ✅ Mandatory labels (environment, appservice, cost_center, classification)
- ✅ Optional versioning, lifecycle rules, CORS, IAM bindings
- ✅ Precondition-based security validation

**Version:** 1.0.0  
**Location:** [terraform-modules/storage](terraform-modules/storage)  
**Quick Start:** See [Storage Module README](terraform-modules/storage/README.md)

---

## Using Modules

### Basic Usage Example

```hcl
module "my_storage_bucket" {
  source = "git::https://github.com/your-org/tf-modules-gcp.git//terraform-modules/storage?ref=v1.0.0"

  project_id         = "my-gcp-project"
  bucket_name_prefix = "my-bucket"
  classification     = "internal"
  location           = "australia-southeast1"
  
  environment  = "prod"
  appservice   = "my-app"
  cost_center  = "CC-001"
  
  # Optional features
  versioning_enabled = true
  audit_logging_enabled = true
}
```

### Versioning & Pinning

Always pin to a specific version (do not use main branch):

```hcl
# ✅ Good - pinned to specific version
source = "git::https://github.com/your-org/tf-modules-gcp.git//terraform-modules/storage?ref=v1.0.0"

# ❌ Avoid - unpinned (breaks predictability)
source = "git::https://github.com/your-org/tf-modules-gcp.git//terraform-modules/storage"
```

Available versions are tagged as `v{MODULE}-{VERSION}`, e.g., `v1.0.0` for storage module v1.0.0.

### Module Documentation

Each module includes:
- **README.md**: Usage guide, variable reference, security features
- **CHANGELOG.md**: Release notes and breaking changes
- **Inline Comments**: Security constraints marked with `SECURITY:` prefix

See individual module README for detailed documentation.

---

## Module Standards & Compliance

### Common Module Standards

All modules comply with [terraform-module-spec.agent.md](terraform-specs/terraform-module-spec.agent.md), which defines:

- **Security**: Enforced encryption, audit logging, private access, data residency
- **Variables**: Required inputs, secure defaults, validation rules
- **Outputs**: Basic, sensitive, compliance-focused
- **Testing**: Format validation, syntax validation
- **Documentation**: README, CHANGELOG, inline comments
- **Versioning**: Semantic versioning (MAJOR.MINOR.PATCH)
- **Release**: Automated via GitHub workflows, triggered by VERSION.txt changes

### Security Defaults (Non-Negotiable)

- 🔒 **Encryption at rest**: Required (GMEK default, CMEK for sensitive data)
- 🔒 **Encryption in transit**: TLS enforced
- 🔒 **Audit logging**: Enabled by default
- 🔒 **Private access**: Default (no public internet access)
- 🔒 **Labels**: Mandatory keys prevent misconfiguration
- 🔒 **Data residency**: Australia-only (au-southeast1, au-southeast2)
- 🔒 **Preconditions**: Validate security constraints before resource creation

### Failure Conditions

Modules will **fail validation** if:
- Security controls are disabled or bypassed
- Data residency requirements are violated
- Required encryption keys are not provided for sensitive data
- Mandatory labels are missing or invalid

---

## Adding a New Module

Follow this checklist to add a new module to the repository:

### 1. Create Module Specification (PLAN & INNOVATE)

**File:** `terraform-specs/module-specific-specs/{module-name}-specs.md`

Include:
- Module overview and design approach rationale
- Technical specifications (resources, features)
- Security requirements (encryption, logging, access control)
- Variable design (required, optional, conditional)
- Constraints & validation rules
- Files to create and testing strategy

**Example:**
```bash
cp terraform-specs/module-specific-specs/storage-specs.md \
   terraform-specs/module-specific-specs/{module-name}-specs.md
# Edit to match your module
```

### 2. Validate Design Against Specification (VALIDATE)

Confirm:
- ✅ All security defaults enforceable in Terraform
- ✅ All security defaults implementable in GCP
- ✅ Release automation compatible (VERSION.txt trigger)
- ✅ No conflicting constraints

### 3. Create Module Files (EXECUTE)

Create directory and files:
```bash
mkdir -p terraform-modules/{module-name}
touch terraform-modules/{module-name}/{main.tf,variables.tf,locals.tf,outputs.tf,versions.tf}
touch terraform-modules/{module-name}/{README.md,CHANGELOG.md,VERSION.txt}
```

**Required files:**
- `main.tf`: Resource definitions, dynamic blocks, IAM bindings
- `variables.tf`: All inputs with validation rules
- `locals.tf`: Security logic, label merging, computed values
- `outputs.tf`: Basic, sensitive, compliance outputs
- `versions.tf`: Terraform and provider version constraints
- `README.md`: Usage guide, security features, examples
- `CHANGELOG.md`: v1.0.0 entry (initial release)
- `VERSION.txt`: Initialize to 1.0.0

### 4. Follow Module Standards (TEMPLATE)

**Variables:**
- Required variables have no defaults
- Secure defaults are non-overridable
- Validation includes `SECURITY:` prefix for compliance constraints
- Complex objects support optional fields

**Locals:**
- Centralized security logic (label merging, encryption, validation)
- Preconditions enforce constraints before resource creation
- Composite keys for dynamic block iteration

**Outputs:**
- Basic outputs: resource IDs, URLs
- Sensitive outputs: marked with `sensitive = true`
- Compliance outputs: machine-readable boolean map
- Metadata outputs: For documentation and auditing

**Comments:**
- Mark security constraints with `SECURITY:` prefix
- Explain validation rules inline
- Document non-obvious preconditions

### 5. Document & Test (REVIEW & DOC)

- Run `terraform fmt` to format code
- Run `terraform validate` to check syntax
- Ensure README covers: security, usage, variables, outputs
- Update CHANGELOG.md with v1.0.0 features
- Ensure VERSION.txt contains 1.0.0

### 6. Integration & Release (RELEASE)

- Create PR with all module files
- Update this README with module link
- On merge, release automation triggers:
  - GitHub creates tag: `v1.0.0`
  - GitHub creates release with module description

---

## Release & Versioning

### Release Automation

Releases are triggered automatically when `terraform-modules/{MODULE}/VERSION.txt` is updated:

1. **Workflow Detection**: GitHub detects change to `terraform-modules/storage/VERSION.txt`
2. **Common Workflow Invocation**: Calls `module-common-release` workflow
3. **Version Validation**: Checks version format (semver)
4. **Git Tagging**: Creates tag `v{MODULE}-{VERSION}` (e.g., `v1.0.0`)
5. **Release Creation**: GitHub creates release with module code and changelog

### Semantic Versioning

All modules follow [semver.org](https://semver.org/):

- **MAJOR** (x.0.0): Breaking changes
  - Removed variables, incompatible behavior
  - Example: 1.0.0 → 2.0.0
- **MINOR** (1.x.0): New features (backward compatible)
  - New optional variables, new outputs
  - Example: 1.0.0 → 1.1.0
- **PATCH** (1.0.x): Bug fixes (backward compatible)
  - Security patches, documentation fixes
  - Example: 1.0.0 → 1.0.1

### Independent Module Versioning

Each module versions independently:
- Storage module at v1.0.0
- Future Network module at v1.0.0 (independent)
- Storage module released to v1.1.0 (Network stays v1.0.0)

This avoids unnecessary version coupling and tight dependencies between modules.

---

## Security & Compliance

### Data Classifications

| Classification | Encryption | Audit Logging | Access | Use Case |
|---|---|---|---|---|
| `public` | GMEK | Yes | Public | Public assets, CDN |
| `internal` | GMEK | Yes | Restricted | Team data, logs |
| `confidential` | CMEK | Yes | Private | Business secrets |
| `restricted` | CMEK | Yes | Private | PII, regulated data |

### Compliance Requirements

✅ **Encryption at Rest**
- Public/internal: Google-managed keys (GMEK)
- Confidential/restricted: Customer-managed keys (CMEK) required

✅ **Encryption in Transit**
- TLS enforced (no HTTP)
- CORS restricted (optional allow-list)

✅ **Audit Logging**
- Cloud Audit Logs enabled by default
- Configurable destination bucket per project

✅ **Access Control**
- Uniform bucket-level access (enforced)
- Private access default
- IAM bindings flexible but validated

✅ **Data Residency**
- Australia regions only (au-southeast1, au-southeast2)
- Enforced via precondition

✅ **Labels**
- Mandatory: environment, appservice, cost_center, classification
- Prevents misconfiguration

---

## Contributing

### AI Agent Instructions

For AI agents operating on this repository, see [.github/copilot-instructions.md](.github/copilot-instructions.md). Key requirements:

- Do not skip phases (PLAN → INNOVATE → VALIDATE → BREAK_TO_TASKS → EXECUTE → REVIEW → DOC)
- Do not execute without VALIDATE = PROCEED
- Track iteration count (MAX = 2)
- Declare phase and justify progression in every response

### Manual Contributions

For manual contributions:
1. Follow module standards (see "Adding a New Module")
2. Test locally with `terraform validate` and `terraform fmt`
3. Ensure all documentation is complete
4. Pin module versions in examples (no main branch)
5. Update CHANGELOG.md with breaking changes

---

## Support & Questions

- **Module Issues**: See individual module README
- **Repository Issues**: Open GitHub issue
- **Security Concerns**: Contact security team (do not create public issue)

---

## License

See LICENSE file in the repository.

---

## Changelog

### Repository Changes

- **2026-01-23**: Initial release
  - Storage module v1.0.0 (GCS bucket provisioning with security defaults)
  - Module standards defined in terraform-specs
  - Release automation configured
  - Repository documentation complete