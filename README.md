# Generalized RDS & Workstation Application Deployment Template (PDQ Connect / PDQ Deploy)

A reusable template for deploying enterprise applications across Windows workstations and Remote Desktop Services (RDS) session hosts using multi-step deployment packages, version/state checks, RDS install/execute mode switching, and update-safe registry policies.

## When Is a Git Repo Worth It for This Kind of Work?

### Worth putting in Git when:
- You maintain a **reusable deployment pattern** across multiple apps, client environments, or RDS fleets.
- Multiple engineers or teammates share and review PowerShell scripts, configuration templates, or step checklists.
- You want **version history** for script tweaks, rollback logic, or policy baselines before pushing changes to production servers.

### Probably NOT worth a dedicated Git repo when:
- It is a **one-off ad-hoc deployment** or quick test that will not be reused or maintained over time.
- The setup is trivial (e.g., a single standard vendor MSI with no custom scripts, policy persistence checks, or RDS session-mode handling).

> **Practical rule of thumb:** Keep one small **shared IT deployment templates** repository for reusable patterns like this—do **not** create a separate repo for every single minor package.

---

## Repository Structure

```text
pdq-rds-app-deployment-template/
├── README.md
├── config/
│   └── installer-settings.sample.ini
└── scripts/
    ├── 01-Check-And-Cleanup.ps1
    ├── 03-Apply-Policy.ps1
    ├── 04-Restore-And-Verify.ps1
    └── 99-ReadOnly-Policy-Audit.ps1
```

---

## Typical Multi-Step Package Flow

1. **Step 1 (`scripts/01-Check-And-Cleanup.ps1`):** Checks whether the target version and required policy/state are already present. If not, closes conflicting processes, switches Windows Server RDS into **Install Mode** (`change user /install`), and removes old/conflicting versions.
2. **Step 2 (Installer Step in PDQ):** Runs the silent installer/bootstrapper with all required companion files/patches attached. Set a file-existence skip condition (for example, checking that the target executable does not exist yet) and set **Error mode** to **Continue** when using a final RDS cleanup step so RDS mode is restored even if installation errors.
3. **Step 3 (`scripts/03-Apply-Policy.ps1`):** Applies machine-level policy or configuration keys under `HKLM` (such as enterprise policy paths that persist across application updates).
4. **Step 4 (`scripts/04-Restore-And-Verify.ps1`):** Restores Windows Server RDS to **Execute Mode** (`change user /execute`) and verifies the installed version and policy state.

---

## Before You Run on Production or RDS Servers

- **Test on a non-production or test device first** before targeting live RDS session hosts.
- **Avoid mid-day disruption:** Closing apps or uninstalling/reinstalling software on an active RDS host can interrupt user sessions or close unsaved work. Schedule maintenance windows or drain sessions appropriately.
- **Keep audits read-only:** Use `scripts/99-ReadOnly-Policy-Audit.ps1` when inspecting live environments without making changes.
- **Replace all `<PLACEHOLDER_...>` values** in the scripts and sample config with your actual target application names, GUIDs/identifiers, paths, versions, and registry keys.
