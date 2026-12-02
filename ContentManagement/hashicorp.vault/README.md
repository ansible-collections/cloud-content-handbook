# HashiCorp Vault (integration tests)

Operational notes for the **[ansible-collections/hashicorp.vault](https://github.com/ansible-collections/hashicorp.vault)** integration-test environment: namespaces, mounts, AppRole, and ACL policies used in CI.

| Document | Use when |
|----------|----------|
| [set_up_integration_tests.md](set_up_integration_tests.md) | Greenfield setup, onboarding a repo, or rotating credentials (Vault, GitHub Actions, Bitwarden). |
| [updating_integration_test_role.md](updating_integration_test_role.md) | Adding a new secrets engine or policy after the baseline exists. |
| See `Vault CLI: AppRole Login, Tokens, and SecretID Rotation` in _The Ansible Engineering Handbook_ | Day-to-day CLI access and rotating the `integration-tests` AppRole SecretID. |

ACL policy sources live under **[acl-policies/](acl-policies/)** (one `.hcl` file per Vault policy name). They are **broad on purpose** for automated tests in an isolated namespace—do not treat them as a production template.

## Event-Driven Ansible (EDA) event source tests

The `vault_events` event source plugin reuses this same HCP Vault setup with three additions:

- **An extra ACL policy**, [acl-policies/events-subscribe-policy.hcl](acl-policies/events-subscribe-policy.hcl), granting `read` on `sys/events/subscribe/*`. This authorizes opening a subscription.
- **`subscribe` + `subscribe_event_types` on the secret path**, in [acl-policies/kv1-kv2-secrets-crud.hcl](acl-policies/kv1-kv2-secrets-crud.hcl). This authorizes receiving events. Without it, a subscription opens successfully but silently never receives anything. See [Step 5](set_up_integration_tests.md#step-5-create-acl-policies) for details.
- **EDA dependencies**  for the integration test target: `ansible-rulebook`, `websockets`, `aiohttp`. See the collection [README](https://github.com/ansible-collections/hashicorp.vault/blob/main/README.md#running-tests-locally) for details.

> These integration tests run manually only.
