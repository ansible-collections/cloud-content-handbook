# Release cycles for cloud content

We release major, minor, and patch versions of our content on a regular schedule to provide stability and set expectations for the community. The schedule for each type of release is described below. The processes for managing and creating releases are documented in [Release management](./release_management.md) and [Steps to release a collection](./release_collections.md), respectively.

## Collections

### Major releases

All of the cloud content collections have a major release **twice annually** to align with the [ansible-core release cycle](https://docs.ansible.com/ansible/latest/roadmap/ansible_core_roadmap_index.html), which typically publishes a new minor release in May and November. Why do we do this? Because our supported collections must require only [supported versions of ansible-core](https://docs.ansible.com/ansible/latest/reference_appendices/release_and_maintenance.html#ansible-core-support-matrix), indicated by an up-to-date `requires_ansible` version in their `meta/runtime.yml` file. This update is a breaking change and requires a new major version release shortly after a new version of ansible-core is released.

For collections that are also released in the Ansible community package (which includes all of our supported collections except redhat.openshift), new major versions must be released shortly *before* a new version of ansible-core due to the tightly overlapping [freeze and release windows](https://docs.ansible.com/ansible/latest/reference_appendices/release_and_maintenance.html#release-cycle-overview) for the ansible-core and Ansible community packages. In order to find a compromise that fulfills both of the competing requirements between certification and community inclusion, the following release steps should be taken for supported collection major releases:

1. Note the release cycle for the upcoming [ansible-core release](https://docs.ansible.com/ansible/latest/roadmap/ansible_core_roadmap_index.html) and the upcoming [ansible community release](https://docs.ansible.com/ansible/latest/roadmap/ansible_roadmap_index.html).
2. Check whether the collection's current `requires_ansible` floor in `meta/runtime.yml` still satisfies the [ansible-core compatibility requirements](https://docs.ansible.com/projects/partner-certification-requirements/ansible-core-compatibility/) (enforced by the [partner certification checker](https://github.com/ansible-collections/partner-certification-checker/blob/0bc8dc8277c86d5fa489f612cb3f699e6063b9b1/.github/workflows/certification-reusable.yml#L191)) for certification, and whether it still aligns with the [AAP core version lifecycle](https://access.redhat.com/support/policy/updates/ansible-automation-platform#coreversion). See [Setting and freezing the `requires_ansible` floor](#setting-and-freezing-the-requires_ansible-floor) below for the current floor and when to revisit it.
3. If no change is needed, no `requires_ansible` bump is required for the major release on this axis.
4. If a bump is needed (e.g. the floor has fallen out of certification compatibility, or AAP's supported core lifecycle has moved on), propose the new floor to the team via Slack or a decision record PR before merging the change, and follow the guidance below rather than automatically bumping by one version.
5. Ensure that the project README and other documentation reflect any changes to the `requires_ansible` key.
6. Prep and perform a release no more than two weeks before the next ansible-core release.

The intent with this schedule is to recognize that there will be a brief window where the latest version of the collection does not support the oldest supported version of ansible-core, but to ensure that this window is as short as reasonably possible.

Note that this procedure only needs to be followed for supported collections with new major versions that need to go out in the next ansible community package (again, includes all of our supported collections except redhat.openshift). For all other collections, new major releases can be made shortly after the latest ansible-core release.

#### Setting and freezing the `requires_ansible` floor

`requires_ansible` was originally intended to declare the lowest ansible-core version a collection is known to work with, but for our supported collections it has effectively become a statement of the lowest ansible-core version we support. To reduce churn and avoid surprising customers with an aggressive floor bump at every major release, we no longer bump `requires_ansible` automatically each cycle. Instead:

- We align the floor with the [AAP core version lifecycle](https://access.redhat.com/support/policy/updates/ansible-automation-platform#coreversion) rather than with ansible-core's own n-2 support window, since that's the lifecycle our supported-collection customers actually run against.
- The current agreed floor for all supported collections, and the reasoning behind it, is tracked in the [decision record](../TeamPractices/decision_record.md) rather than hardcoded here — check there for the value to use, since it will change over time as the AAP core lifecycle moves on.
- If a collection's current floor is already at or above the agreed value, leave it where it is at major release time rather than bumping it further, as long as it continues to meet the [ansible-core compatibility requirements](https://docs.ansible.com/projects/partner-certification-requirements/ansible-core-compatibility/) (enforced by the [partner certification checker](https://github.com/ansible-collections/partner-certification-checker/blob/0bc8dc8277c86d5fa489f612cb3f699e6063b9b1/.github/workflows/certification-reusable.yml#L191)) for certification. Don't bump a floor back down to match a lower shared value either — collections that have already moved past it should stay where they are.
- Only raise the shared floor when certification compatibility requires it, or when the team deliberately revisits AAP alignment (e.g. the current floor falls out of AAP support). Record that decision as a new entry in the [decision record](../TeamPractices/decision_record.md) rather than treating it as a routine per-release bump.
- This replaces discontinuing ansible-core version support, and consulting the PE team on every `requires_ansible` bump, as the default process. See the decision record for the full rationale.

### Minor and patch releases

New minor or patch versions of our collections are released **once a month, on the first Tuesday of the month**. Whether a given collection version needs a minor or patch release depends on what types of changes have been committed since the previous release. If a scheduled release date arrives and a given collection has had no updates since its last release, that cycle's release can be skipped for that collection.

Note that security fixes will likely require an immediate, out-of-cycle release. If unsure, ask in our team Slack channel.

### Code freeze

#### What is a Code Freeze?
A code freeze is a period before a release where we finalize the code that will be included in that release. The goal is to provide a stable period for final testing and validation without the risk of new changes introducing bugs. The implementation of a code freeze differs depending on whether the release is major or minor/patch.

#### Our Code Freeze Process and Deadlines

#### How We Enforce the Code Freeze

We use a branch ruleset to make the freeze enforceable, blocking merges into the frozen branch(es) for everyone except a small bypass list:

1. In the repo, go to **Settings → Rules → Rulesets → New branch ruleset**.
2. Name it something clear, e.g. `Code freeze – Q4 release`.
3. Target the release branch(es) and the `main` branch.
4. Add the rule **Restrict updates**. This blocks pushes and merges for everyone except the bypass list.
5. Add a small bypass list - typically the release managers and admins - so they can still merge PRs needed for the release.
6. Set enforcement to **Active** and save.

Creating or modifying a ruleset requires repository admin permissions, which the release manager may not have. If so, ask one of the repository admins ([@alinabuzachis](https://github.com/alinabuzachis), [@GomathiselviS](https://github.com/GomathiselviS), [@oraNod](https://github.com/oraNod), or [@beeankha](https://github.com/beeankha)) to set up the ruleset.

Keep the ruleset active until the release preparation changes have been synced back to `main`. Then disable it. Keep the disabled ruleset for reference until the next code freeze; after the new ruleset is active, admins can delete the previous one if it is no longer needed.

#### For Minor and Patch Releases:

* The code freeze begins at 5:00 PM EST on the last Tuesday of each month.

* This freeze applies to the stable release branch (e.g., stable-10). It means we stop merging backport PRs from main into that branch.

* Development on the main branch continues as normal; the freeze only affects whether a change is backported for the upcoming release. Changes merged to main after the deadline will be included in the next release cycle.

* The only exception is for critical, release-blocking bug fixes, which may be backported during the freeze with maintainer approval.

#### For Major Releases:

* The code freeze begins at 5:00 PM EST on the second to last Tuesday of the month prior to the release.

* At this time, the new major version branch (e.g., stable-11) is created directly from the main branch.

* Immediately after the branch is created, development on main continues without interruption.

* All subsequent testing and critical bug fixes required for the major release are managed on the newly created stable branch. During this period, we stop merging new features and breaking changes into the stable branch.

#### Examples of the Code Freeze Policy in Action (Minor Release)

Let's assume the code freeze deadline for the Aug 2025 Minor Release is Tuesday, July 29, 2025, at 5:00 PM EST.

**Example 1: New Feature PR Merged Before Deadline**

* A PR is merged to the `main` branch on Tuesday, July 29th, at 2:15 PM EST.
* A backport PR targeting the `stable-9` branch is automatically created and merged by a maintainer.
* **Result:** The new feature will be available in the August release (9.2.0).

**Example 2: Refactor PR Merged After Deadline**

* A refactor PR is merged to the `main` branch on Wednesday, July 30th, at 7:30 PM EST.
* A backport PR targeting the `stable-9` branch is automatically created but **will not be merged** because it is after the deadline.
* **Result:** The change is now in `main`, but it will not be in the August release. It will be part of the September release cycle.

**Example 3: Critical Bug Fix PR During the Freeze**

* On Thursday, July 31st (during the freeze), a critical bug is discovered.
* A PR with the fix is merged to the `main` branch. The corresponding backport PR for `stable-9` is marked as a "release blocker."
* A maintainer gives special approval and merges the backport PR into `stable-9`.
* **Result:** The critical fix will be included in the August release to ensure stability.
