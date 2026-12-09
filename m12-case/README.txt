====================================================================
LYNGHEIA BRYGGERI AS - TERRAFORM & AZURE CASE (MODULE 12)
Architecture Notes & Exam Review Sheet (Modules 1-12)
====================================================================

1. SYSTEM OVERVIEW
------------------
This solution builds the base Azure infrastructure for Lyngheia
Bryggeri AS using two independent Terraform stacks:

- m12-case/network  (Producer stack)
  Creates the resource group, virtual network, subnets, and NSG
  by calling the versioned child module modules/network (?ref=).
  State key: m12-case/dev/network.tfstate

- m12-case/storage  (Consumer stack)
  Reads subnet_id from the network state via terraform_remote_state.
  Creates a private Azure Storage Account, a private "orders" blob
  container, and a Private Endpoint inside the network subnet.
  State key: m12-case/dev/storage.tfstate

Shared Remote Backend (never destroyed):
- Resource Group:  rg-demo-backend-ss963
- Storage Account: stdemoss963 (Container: tfstate, Entra ID auth)


2. DESIGN CHOICES & TRADE-OFFS (CASE REQUIREMENTS)
--------------------------------------------------
a. Independent Network & Reduced Blast Radius (Two Stacks)
   - Choice: Split network and storage into two separate root stacks.
   - Why: Network rules can change without risking or rebuilding the
     storage account that holds brewery order files.
   - Trade-off: Requires deploying network before storage and "wiring"
     outputs with terraform_remote_state.

b. Cross-Project Sharing (terraform_remote_state vs. Modules)
   - Choice: Use versioned Git modules (?ref=) for reusable code,
     and terraform_remote_state for sharing live IDs between stacks.
   - Why: A versioned module pins a copy of code (loose coupling).
     terraform_remote_state reads live outputs from another stack's
     state file (tight runtime coupling).
   - Alternative: An azurerm_subnet data source looks up the subnet
     by name and resource group for looser coupling.

c. Environment Parity (Separate .tfvars + Separate State Keys)
   - Choice: One codebase with dev.tfvars, prod.tfvars, and unique
     backend state keys per environment.
   - Why: Keeps dev and prod structurally identical while isolating
     their state files completely.
   - Alternative: Workspaces fit short-lived, identical copies (such
     as temporary pull-request tests) but risk applying to the wrong
     workspace in long-lived environments.

d. No Public Internet Access & Deletion Protection
   - Choice: Set allow_nested_items_to_be_public = false, use a
     private container, attach a Private Endpoint to the VNet
     subnet, enable 7-day soft delete, and set prevent_destroy = true.
   - Why: Order files stay off the public internet and cannot be
     deleted accidentally by a routine terraform destroy.

e. Controlled Production Delivery (CI/CD & OIDC)
   - Choice: Run fmt, validate, TFLint, Checkov, and terraform test
     on pull requests. Deploy sequentially (network before storage)
     using GitHub Actions needs: and manual approval on prod.
   - Why: OIDC with GitHub environments avoids stored client secrets,
     and needs: prevents race conditions between producer and consumer.


3. EXAM QUICK-REFERENCE (MODULES 1-12)
--------------------------------------
- HCL & Precedence (M1-M2):
  Block labels ("this") exist only in Terraform code; name="..." is
  created in Azure. Commit .terraform.lock.hcl; ignore .terraform/.
  Variable precedence (lowest to highest):
  TF_VAR_name -> terraform.tfvars -> *.auto.tfvars -> -var / -var-file.

- Resources & Meta-Arguments (M3):
  Implicit dependencies (referencing attributes) are preferred over
  depends_on. Use for_each (map/set keys) instead of count (numeric
  index) so deleting a middle item does not recreate later items.
  Lifecycle rules: create_before_destroy, prevent_destroy, ignore_changes.

- Modules & Stacks (M4-M5):
  Child modules have no state file; root stacks own state. Only root
  outputs are visible to terraform_remote_state.

- State & Backend (M6):
  Never edit state manually. AzureRM backend uses blob leases for
  locking. Use -reconfigure to switch backend keys without copying
  state; use -migrate-state to move existing state to a new backend.

- CI/CD & OIDC (M7):
  build jobs run fmt and validate -backend=false without Azure login.
  plan runs on PR; apply runs on merge to main. OIDC federated
  credentials match the GitHub subject (such as environment:prod).

- Versioning & Multi-Environment (M8):
  Pin modules with ?ref=tag. Semantic versioning: MAJOR (breaking),
  MINOR (new backward-compatible features), PATCH (bug fixes). Never
  reuse a dev plan file in prod.

- Verification & Testing (M9):
  fmt (style), validate (syntax/types), TFLint (provider rules and
  unused variables), Checkov (security policies), terraform test with
  mock_provider (logic tests without real Azure resources).

- Safe Changes & Drift (M10-M11):
  Use moved blocks to rename resources in code without destroying
  them. Use import blocks to adopt existing Azure resources. Use
  Expand and Contract (add new -> switch -> remove old) for zero-
  downtime replacements.
  Drift check: terraform plan -detailed-exitcode returns:
    0 = no changes | 1 = error | 2 = drift detected.

- Secrets & Security (All Modules):
  Anything Terraform reads is stored in plain text in state.
  sensitive = true only hides values in CLI output. Always restrict
  RBAC access to the backend storage account.

  ====================================================================