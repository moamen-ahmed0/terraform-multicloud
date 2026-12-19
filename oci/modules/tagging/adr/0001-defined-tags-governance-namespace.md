# 0001 — Defined tags in a shared governance namespace

- **Status:** Accepted
- **Date:** 2026-07-24

## Context

Every module built a `common_tags` map (`Environment`, `Team`, `ManagedBy`, `Module`, and sometimes `Scope`/`Engine`) and applied it as **freeform tags**. Freeform tags are cheap — no setup, no cross-resource dependency — but they have real limits for a company that wants to govern and account for its cloud spend:

- They **do not appear in OCI cost-tracking reports**, so we could not break spend down by environment, team, or module.
- Nothing enforces spelling or casing. Seven copies of `ManagedBy = "Terraform"` across modules drift silently; a typo (`Enviroment`) becomes a new, invisible tag ("tag spam").
- They cannot be used in IAM policy, tag defaults, or tag variables.

OCI's own guidance is to keep freeform tags exceptional and prefer **defined tags**, which live in a tag namespace and unlock cost tracking, policy control, tag defaults, and variables.

We operate a single OCI tenancy for the company (another business unit runs in AWS, which has its own separate tagging system). A tag namespace is unique within a tenancy, so the namespace name only has to be unique here — it does not need to encode the cloud or the region.

## Decision

Introduce a foundational [tagging module](../) that creates one governance tag namespace, **`governance`** (set with `tag_namespace`), with cost-tracking tag keys `Environment`, `Team`, `ManagedBy`, `Module`, `Scope`, `Org`. Wired at [oci/tagging/main.tf](../main.tf).

Every other module applies these keys as **defined tags** instead of freeform tags. Modules receive the namespace name through a `tag_namespace` variable (default `"governance"`) and build their tag map as `"${var.tag_namespace}.Environment" = ...`. The tagging module is applied first (once per tenancy); its `namespace` output feeds the other modules.

The region/entity is carried as the **`Org` tag value** (`region-a`), not baked into the namespace name — so if another business unit ever lands in OCI, it becomes another `Org` value rather than a second namespace.

Compartment **tag defaults** apply `ManagedBy`, `Org`, and (optionally) `Environment` automatically to every resource in the compartment, including resources Terraform does not manage.

Workload-behaviour tags stay separate: the OKE module keeps its own `<environment>-oke-workers` namespace with the `role` key, because dynamic-group matching rules (`tag.<environment>-oke-workers.role.value = 'oke-worker'`) can only reference defined tags and that tag drives cluster behaviour, not governance. Per-resource descriptive `Name` labels also stay freeform.

## Alternatives

- **Keep freeform tags everywhere** — zero setup and no dependency ordering. Rejected: no cost-tracking, no drift protection, and against OCI guidance.
- **A namespace per cloud/entity (`governance-region-a`, `governance-region-b`)** — encodes the entity in the namespace name. Rejected: the tenancy boundary already isolates this business unit's tags, and AWS resources can never share an OCI namespace, so the name would carry information that is already implied. Entity belongs in a tag value (`Org`), which stays queryable and extensible.
- **Discover the namespace via a data source in each module** — avoids the `tag_namespace` variable. Rejected: adds an implicit tenancy dependency and an API call to every module, and fails if the namespace has not been created yet. An explicit variable keeps the dependency visible and works across separate state files.
