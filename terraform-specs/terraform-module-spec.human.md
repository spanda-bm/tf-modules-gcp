Below is a **human-readable Markdown version** that maps **1:1** to the machine-readable.
Same intent, same structure — just written for **engineers and reviewers**, not agents.

You can keep **both files side-by-side** in the repo:

* `terraform-module-spec.agent.md` → agents
* `terraform-module-spec.humands.md` → humans

---

# Terraform GCP Module Specification

**Reusable Modules & Automated Release Strategy**

---

## 1. Purpose

This document defines the **mandatory standards** for building **reusable, secure, enterprise-grade Terraform modules for GCP** in a **monorepo**.

It also defines a **standard release and tagging strategy** that enables:

* Independent module versioning
* Fully automated releases
* Minimal manual intervention
* Strong security and compliance guarantees

---

## 2. Workflow Model

All work MUST follow this phase order:

```
PLAN → INNOVATE → VALIDATE → BREAK TO TASKS → EXECUTE TASKS → REVIEW → DOC
```

* Phases MUST NOT be skipped or merged
* Execution MUST NOT begin before validation completes
* Iteration is allowed only at defined phase boundaries

---

## 3. Release Strategy

### 3.1 Common Release Workflow

A **single reusable GitHub Actions workflow** is required for all modules.

**Responsibilities**

* Validate module version
* Create Git tag
* Create GitHub release

**Invocation**

* Triggered via `workflow_call`
* Accepts:

  * `module_name`
  * `module_version`
  * `is_dev_release`

**Rules**

* No module-specific logic
* No repository structure assumptions

---

### 3.2 Module-Specific Release Workflow

Each module MUST define a lightweight workflow:
`release-<MODULE>.yml`

**Triggers**

* Automatic:

  * Change to `terraform-modules/<MODULE>/VERSION.txt` on `main`
* Manual:

  * Any non-main branch

**Behavior**

* `main` branch:

  * Stable release
* Non-main branches:

  * Pre-release with `-dev` suffix

**Execution**

* Delegates all tagging and release logic to the common workflow

---

## 4. Security (Mandatory)

Security controls are **non-optional**.

### 4.1 Data Classification

Allowed values:

* `public`
* `internal`
* `confidential`
* `restricted`

Classification influences encryption and access controls.

---

### 4.2 Encryption

* Data at rest: **required**
* Data in transit: **required**
* CMEK required for:

  * `confidential`
  * `restricted`

---

### 4.3 Audit & Access

* Audit logging: **enabled by default**
* Private endpoints: **required wherever supported**

---

### 4.4 Data Residency

Resources MUST be deployed only in:

* `australia-southeast1`
* `australia-southeast2`

---

## 5. Standard Module Structure

Every module MUST follow this layout:

```
terraform-modules/<MODULE>/
├── main.tf
├── variables.tf
├── locals.tf
├── outputs.tf
├── versions.tf
├── README.md
├── CHANGELOG.md
├── VERSION.txt
```

---

## 6. Variable Design Rules

### 6.1 Required Inputs

* No defaults
* Regex validation required
* Examples:

  * project_id
  * name
  * location

---

### 6.2 Secure Defaults

* Security-critical settings:

  * Cannot be disabled
  * Enforced via validation or preconditions

---

### 6.3 Optional Features

* Default to `null` or `false`
* Clearly documented

---

### 6.4 Enumerated Values

* Restricted using `contains()` validation
* Valid values documented in descriptions

---

### 6.5 Mandatory Labels

Required label keys:

* `environment`
* `appservice`
* `cost_center`
* `classification`

Labels MUST be validated and enforced.

---

### 6.6 Complex Configuration Objects

* Use `object()` types
* Nested fields may be optional
* Repeatable items default to empty lists

---

### 6.7 Mutual Exclusivity

* Conflicting options MUST be documented
* Enforced using `precondition`

---

## 7. Locals Design Rules

* All derived logic MUST live in `locals.tf`
* Security and classification logic MUST be centralized
* Mandatory labels merged before user labels
* Feature flags computed in locals, not resources

---

## 8. Validation & Preconditions

* Prefer `precondition` blocks
* Use `null_resource` only for complex cross-checks
* Security validations prefixed with:

  ```
  SECURITY:
  ```
* Validation MUST run before resource creation

---

## 9. Dynamic Block Patterns

### Optional Blocks

```hcl
for_each = local.enabled ? [1] : []
```

### Repeatable Blocks

* Use `for_each`
* Default to empty list

### Encryption Blocks

* Conditional
* Clearly documented when required

---

## 10. Outputs

### 10.1 Basic Outputs

* Resource IDs
* References required by downstream modules

---

### 10.2 Sensitive Outputs

* Marked with `sensitive = true`

---

### 10.3 Compliance Output

* Aggregated compliance status
* Boolean per control
* Machine-readable

---

## 11. IAM Standards

### Role Bindings

* Flatten maps and lists
* Use composite keys for `for_each`

### Deny Policies

* Must use conditions
* Require title and description

---

## 12. Versioning Rules

* Semantic Versioning (SemVer)
* Breaking changes → major version bump
* Provider versions pinned at major level

---

## 13. Testing Requirements

Modules MUST validate:

* Required inputs
* Optional features
* Mutual exclusivity rules

Required commands:

```bash
terraform fmt
terraform validate
```

---

## 14. Documentation Requirements

### README.md MUST Include

* Module description
* Security features
* Usage examples
* Variables and outputs
* Compliance notes

### CHANGELOG.md

* Semantic versioning
* Explicit breaking changes

---

## 15. Failure Conditions

A module MUST fail if:

* Security controls are disabled
* Data residency is violated
* Constraints conflict
* A release occurs without versioning

---

## 16. Success Criteria

This specification is satisfied when:

* Modules are reusable and secure
* Releases are fully automated
* Modules version independently
* Compliance is enforceable
* Manual intervention is minimal

---

### Final Note

This document is **normative**, not advisory.
If a module deviates from this spec, it is **non-compliant by default**.

---
