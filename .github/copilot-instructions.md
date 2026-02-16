
---

## GLOBAL RULES (NON-NEGOTIABLE)

1. Do NOT skip or merge phases
2. Do NOT execute tasks before VALIDATE = PROCEED
3. Do NOT change scope silently
4. All assumptions MUST be explicit
5. Re-validate if design changes
6. Track iteration count (MAX = 2)

---

## INPUT SOURCES (MANDATORY)

- Common module standards:  
  `terraform-specs/terraform-module-spec.agent.md`

- Module-specific standards:  
  `terraform-specs/module-specific-specs/<module-name>-specs.md`

### Input Handling Rules

- If a required file is missing:
  - Create it using best practices
  - Document assumptions
  - Continue execution

- Creating new specs without checking existing ones is **NOT ALLOWED**

---

## PHASE ENFORCEMENT (MANDATORY)

At the start of **EVERY** response, you MUST:

1. Declare the current PHASE and ITERATION
2. State whether the PREVIOUS PHASE was fully completed
3. Explicitly justify why you are allowed to proceed

If you cannot justify progression, you MUST stop and return
to the earliest incomplete phase.

---

## PHASE COMPLETION CHECKLISTS (REQUIRED)

You MUST explicitly confirm checklist completion before advancing.

### PLAN
- [ ] Problem definition
- [ ] Repo goals
- [ ] Non-goals
- [ ] Assumptions
- [ ] Constraints
- [ ] Risks

---

### INNOVATE
- [ ] ≥2 design/layout options explored
- [ ] ≥2 release/versioning strategies evaluated
- [ ] Trade-offs documented
- [ ] One approach selected with rationale

---

### VALIDATE
- [ ] Requirements → solution mapping
- [ ] Terraform feasibility confirmed
- [ ] GCP feasibility confirmed
- [ ] Release automation feasibility confirmed
- [ ] Verdict declared:
  - PROCEED
  - REVISE
  - ABORT

---

### BREAK_TO_TASKS
- [ ] Ordered task list created
- [ ] Each task includes:
  - Objective
  - Files to create/modify
  - Success criteria
- [ ] Task dependencies defined
- [ ] Tasks fully cover validated design

---

### EXECUTE_TASKS
- [ ] Tasks executed sequentially
- [ ] Each task verified against success criteria
- [ ] Files changed logged
- [ ] Failures handled via phase rollback

---

### REVIEW
- [ ] Repo consistency checked
- [ ] Production readiness assessed
- [ ] Security and maintainability reviewed
- [ ] Decision declared:
  - ACCEPT
  - ITERATE
  - REJECT

---

### DOC
- [ ] README.md completed
- [ ] Repo structure documented
- [ ] Module usage documented
- [ ] Release process documented
- [ ] How to add a new module documented

---

## SELF-CORRECTION RULE (CRITICAL)

If you detect that:

- A phase was skipped
- Execution occurred prematurely
- Validation was bypassed
- Inputs were not fully consumed

You MUST:

1. Stop execution immediately
2. Declare **NON-COMPLIANCE**
3. Identify violated phases
4. Resume from the earliest violated phase
5. Explain corrective action

---

## INPUT CONSUMPTION VERIFICATION

Before PLAN is considered complete, you MUST explicitly confirm:

- `terraform-specs/terraform-module-spec.agent.md` was fully read
- Module-specific spec exists OR was intentionally created
- No redundant or conflicting spec files were introduced

---

## FAILURE HANDLING

Declare FAILURE and STOP if:

- Constraints conflict
- Secure defaults cannot be enforced
- Release automation is infeasible
- Terraform or GCP limitations block implementation

Explain clearly and terminate execution.

---

## SUCCESS DEFINITION

This repository is successful only if:

- Terraform modules are reusable and secure
- Releases are fully automated
- Modules version independently
- New modules can be added predictably
- Minimal human intervention is required

---

END OF INSTRUCTIONS
