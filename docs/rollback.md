Rollback
========

Rolling back
------------

Rolling back doesn't redeploy anything: the previous release is still on the servers, so the `ansistrano.rollback` role points the `current` symlink back to it and, by default, deletes the release you rolled back from.

Create a rollback playbook next to your deployment one. The path variables (`ansistrano_deploy_to`, `ansistrano_version_dir` and `ansistrano_current_dir`) must have the same values as in your deployment, so keeping them in `group_vars` is a good idea:

```yaml
---
- name: Roll back my app
  hosts: all
  vars:
    ansistrano_deploy_to: "/var/www/my-app"
  roles:
    - { role: ansistrano.rollback }
```

```
ansible-playbook -i hosts rollback.yml
```

If you try to rollback with zero or one releases deployed, an error will be raised and no actions performed.

How the rollback works
----------------------

1. **Setup**: the role lists the folders in `releases/` and sorts them by modification time. The newest one is taken as the current release, and the second newest as the one to roll back to.
2. **Symlink**: `current` is pointed at the release to roll back to.
3. **Cleanup**: the current release (the newest one) is deleted, unless `ansistrano_remove_rolled_back` is `no`.

Each step has a hook before and after it (see the variables below), so you can reload your web server or clear caches just like after a deployment.

Rolling back to a specific release
----------------------------------

Pass the name of the release folder in `ansistrano_rollback_to_release`. If it doesn't exist in `releases/`, the rollback fails with "Specified rollback version does not exist" and nothing changes:

```
ansible-playbook -i hosts rollback.yml -e ansistrano_rollback_to_release=20260310091544Z
```

Things to keep in mind
----------------------

* **The newest release is assumed to be the live one.** The role picks the current release by modification time, not by reading the `current` symlink. If you roll back with `ansistrano_remove_rolled_back: no` and then roll back again, the newer release is still there, so `current` doesn't move further back. Use `ansistrano_rollback_to_release` to be explicit, or remove the newer release first.
* **The rollback only switches a symlink.** With `ansistrano_current_via: rsync` in the deploy role, `current` is a real folder, not a symlink, and the rollback role can't switch it. Redeploy the previous version instead.
* **Pass booleans from the command line as JSON.** `-e ansistrano_remove_rolled_back=no` sets the string `"no"`, not a boolean. Use `-e '{"ansistrano_remove_rolled_back": false}'`, or set it in the playbook.

Role variables
--------------

```yaml
vars:
  ansistrano_deploy_to: "/var/www/my-app" # Base path to deploy to. Same value as in the deploy role.
  ansistrano_version_dir: "releases" # Releases folder name. Same value as in the deploy role.
  ansistrano_current_dir: "current" # Softlink name. Same value as in the deploy role. You should rarely change it.
  ansistrano_rollback_to_release: "" # If specified, the application will be rolled back to this release version; previous release otherwise.
  ansistrano_remove_rolled_back: yes # You can change this setting in order to keep the rolled back release in the server for later inspection
  ansistrano_allow_anonymous_stats: yes

  # Hooks: custom tasks if you need them
  ansistrano_rollback_before_setup_tasks_file: "{{ playbook_dir }}/<your-deployment-config>/my-rollback-before-setup-tasks.yml"
  ansistrano_rollback_after_setup_tasks_file: "{{ playbook_dir }}/<your-deployment-config>/my-rollback-after-setup-tasks.yml"
  ansistrano_rollback_before_symlink_tasks_file: "{{ playbook_dir }}/<your-deployment-config>/my-rollback-before-symlink-tasks.yml"
  ansistrano_rollback_after_symlink_tasks_file: "{{ playbook_dir }}/<your-deployment-config>/my-rollback-after-symlink-tasks.yml"
  ansistrano_rollback_before_cleanup_tasks_file: "{{ playbook_dir }}/<your-deployment-config>/my-rollback-before-cleanup-tasks.yml"
  ansistrano_rollback_after_cleanup_tasks_file: "{{ playbook_dir }}/<your-deployment-config>/my-rollback-after-cleanup-tasks.yml"
```

The rollback hooks start with `ansistrano_rollback_` so they don't collide with the deploy hooks when both are defined in the same inventory. Before rollback 3.0.0 they shared their names with the deploy hooks; old names are silently ignored.

Variables in rollback hooks
---------------------------

From `ansistrano_rollback_after_setup_tasks_file` on, your tasks can use:

* `{{ ansistrano_releases_path }}`: Path to the releases folder
* `{{ ansistrano_current_release_version }}`: The release being rolled back from (the newest one)
* `{{ ansistrano_previous_release_version }}`: The second newest release
* `{{ ansistrano_rollback_release_version }}`: The release being rolled back to
* `{{ ansistrano_release_path }}`: Full path to the release being rolled back to

Since rollback 4.0.0 they are plain strings. Earlier versions registered command results, so hooks read `ansistrano_releases_path.stdout`, `ansistrano_current_release_version.stdout`, `ansistrano_previous_release_version.stdout` and `ansistrano_release_path.stdout`: drop the `.stdout` after upgrading.
