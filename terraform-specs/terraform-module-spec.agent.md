spec:
  version: "1.0"
  domain: terraform.gcp.modules
  repo_type: monorepo
  audience: ai_agents

objectives:
  - reusable_terraform_modules
  - enforced_security_and_compliance
  - independent_module_versioning
  - release_strategy for automated_tagging_and_releases

release_strategy:
  common_workflow:
    name: module-common-release
    trigger: workflow_call
    inputs:
      module_name: required
      module_version: required
      is_dev_release: required
    responsibilities:
      - validate_version
      - create_git_tag
      - create_release
    constraints:
      - no_module_specific_logic

  module_workflow:
    name_pattern: "release-<MODULE>"
    triggers:
      main:
        path: terraform-modules/<MODULE>/VERSION.txt
      manual: true
    behavior:
      main:
        release_type: stable
      non_main:
        release_type: prerelease
        version_suffix: "-dev"
    execution:
      invokes: module-common-release

security:
  defaults:
    enforce: true
    overridable: false

  data_classification:
    allowed:
      - public
      - internal
      - confidential
      - restricted

  encryption:
    at_rest: required
    in_transit: required
    cmek_required_for:
      - confidential
      - restricted

  audit_logging: enabled
  private_access: required

  data_residency:
    allowed_regions:
      - australia-southeast1
      - australia-southeast2

module_structure:
  root: terraform-modules/<MODULE>/
  required_files:
    - main.tf
    - variables.tf
    - locals.tf
    - outputs.tf
    - versions.tf
    - README.md
    - CHANGELOG.md
    - VERSION.txt

variables:
  required_inputs:
    defaults_allowed: false
    validation: regex_required

  secure_defaults:
    overridable: false
    enforce_with:
      - validation
      - precondition

  optional_features:
    default: null_or_false

  enums:
    validation: contains

  labels:
    mandatory_keys:
      - environment
      - appservice
      - cost_center
      - classification
    enforcement: strict

  complex_objects:
    type: object
    optional_fields: allowed
    repeatable_defaults: []

  mutual_exclusivity:
    enforcement: precondition

locals:
  security_logic:
    centralized: true
  label_merging:
    mandatory_first: true
    user_labels_allowed: true
  feature_flags:
    computed_only: true

validation:
  preferred_mechanism: precondition
  fallback_mechanism: null_resource
  security_comment_prefix: "SECURITY:"
  execution_order: before_resource_creation

dynamic_blocks:
  optional:
    pattern: "condition ? [1] : []"
  repeatable:
    for_each: list_or_map
    default: []
  encryption:
    conditional: true

outputs:
  basic:
    required: true
  sensitive:
    mark_sensitive: true
  compliance:
    aggregated: true
    machine_readable: true
    format: boolean_map

iam:
  bindings:
    flatten: true
    composite_keys: true
  deny_policies:
    conditions_required: true
    title_required: true
    description_required: true

versioning:
  scheme: semver
  breaking_change: major_bump
  provider_versions:
    pin_major: true

testing:
  coverage:
    - required_inputs
    - optional_features
    - mutual_exclusivity
  commands:
    - terraform fmt
    - terraform validate

documentation:
  readme:
    required_sections:
      - description
      - security_features
      - usage
      - variables
      - outputs
      - compliance_notes
  changelog:
    required: true
    format: semver

failure_conditions:
  - security_controls_disabled
  - data_residency_violation
  - conflicting_constraints
  - unversioned_release

success_criteria:
  - reusable_modules
  - automated_releases
  - independent_versioning
  - enforced_security
  - minimal_manual_intervention
