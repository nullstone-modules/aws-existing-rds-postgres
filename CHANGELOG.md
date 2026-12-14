# 0.4.0 (Dec 14, 2026)
* Upgraded pg-db-admin to 0.11, which removes the db admin invoker IAM user and its access key.
* Removed the `db_admin_invoker` output. Only postgres access modules older than 0.6.0 read it.
* Upgrading deletes the `*-invoker` IAM user, its access key and policy, and the function URL permission.

# 0.3.0 (Dec 14, 2026)
* Switched to OpenTofu.
* Switched `metrics_reader` from an IAM user with access keys to an IAM role assumable by the Nullstone agent. The output is now `{ role_arn, session_duration }` and no longer sensitive.
* Fixed the log reader policy, which failed to plan in 0.2.1 through 0.2.3. It now lists the bare log group ARN and the `:*` form for each enabled log export; the log groups are referenced by name, not looked up or managed.
* Added `db_hostname`, `db_port` and `db_admin_ensure_password` outputs to match `aws-rds-postgres`.
* Upgraded `pg-db-admin` to 0.10 (adds the `ensure_role_password` event). Updates both db admin lambda functions in place.
* Resources are now tagged with `aws_tags` (adds governance tags; in-place tag updates).
* Upgraded the `ns` provider to 0.13.1.
* Upgrading creates the `log-reader-*` IAM role and its inline policy, and deletes the `log-reader-*` IAM user, access key and user policy if a previous apply created them.

# 0.2.3 (Sep 11, 2024)
* Fixed enabling of log reader.

# 0.2.2 (Mar 10, 2024)
* Upgraded Terraform providers.

# 0.2.1 (Feb 06, 2024)
* Added metrics support.

# 0.2.0 (Oct 13, 2023)
* Upgraded `pg-db-admin` to support lambda invocations.

# 0.1.1 (Aug 15, 2023)
* Added `.terraform.lock.hcl`.
* Upgraded `pg-db-admin` with additional logging.

# 0.1.0 (May 12, 2023)
* Upgrade `pg-db-admin` to fix issues when user chooses `database_name="postgres"` in postgres access.

# 0.0.6 (Feb 09, 2023)
* Added `db_admin_function_url` output.
