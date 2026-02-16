# Storage Module Changelog

## [1.0.0] - 2026-01-23

### Added
- Initial release of Google Cloud Storage (GCS) bucket module
- Support for all data classifications: public, internal, confidential, restricted
- Security-by-default configuration with enforced encryption (GMEK for public/internal, CMEK for sensitive)
- Mandatory audit logging with configurable destination
- Uniform bucket-level access control (enforced, non-overridable)
- Data residency enforcement: Australia regions only (au-southeast1, au-southeast2)
- Flexible IAM bindings with flattened format for easy composition
- Optional versioning, lifecycle rules, and CORS configuration
- Mandatory labels: environment, appservice, cost_center, classification
- Precondition-based validation for security constraints:
  - Region whitelist enforcement
  - CMEK requirement for confidential/restricted data
  - Public access guard (allUsers/allAuthenticatedUsers restricted to public classification)
- Machine-readable compliance outputs for auditing
- Comprehensive variable validation with helpful error messages

### Security Features
- **Encryption at Rest**: GMEK by default, CMEK required for sensitive data
- **Encryption in Transit**: TLS enforced (no HTTP)
- **Access Control**: Uniform bucket-level access, private access default
- **Audit Logging**: Enabled by default, configurable destination
- **Data Residency**: Australia-only enforcement
- **Label Enforcement**: Mandatory keys prevent misconfiguration

### Documentation
- Module specification: `terraform-specs/module-specific-specs/storage-specs.md`
- Variables and outputs fully documented
- Security constraints clearly marked with `SECURITY:` prefix

### Compatibility
- Terraform >= 1.0
- Google provider >= 5.0

---

## Versioning
This module follows [Semantic Versioning](https://semver.org/):
- **MAJOR**: Breaking changes (e.g., removed variables, incompatible behavior)
- **MINOR**: New features (backward compatible)
- **PATCH**: Bug fixes (backward compatible)

Security updates that close vulnerabilities are released as PATCH versions when backward compatible, or MINOR/MAJOR if changes are required.
