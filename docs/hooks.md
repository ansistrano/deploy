Hooks
=====

Hooks: Custom tasks
-------------------

You will typically need to reload your webserver after the `Symlink` step, or download your dependencies before `Code update` or even do it in production before the `Symlink`. So, in order to perform your custom tasks you have some hooks that Ansistrano will execute before and after each of the main 3 steps. **This is the main benefit against other similar deployment roles.**

```
-- /my-local-machine/my-app.com
|-- hosts
|-- deploy.yml
|-- my-custom-tasks
|   |-- before-setup.yml
|   |-- after-setup.yml
|   |-- before-update-code.yml
|   |-- after-update-code.yml
|   |-- before-symlink-shared.yml
|   |-- after-symlink-shared.yml
|   |-- before-symlink.yml
|   |-- after-symlink.yml
|   |-- before-cleanup.yml
|   |-- after-cleanup.yml
```

The hooks run in this order, each one through its own role variable:

1. `ansistrano_before_setup_tasks_file`
2. `ansistrano_after_setup_tasks_file`: the releases and shared folders exist
3. `ansistrano_before_update_code_tasks_file`
4. `ansistrano_after_update_code_tasks_file`: the new release folder holds your code
5. `ansistrano_before_symlink_shared_tasks_file`
6. `ansistrano_after_symlink_shared_tasks_file`: shared paths and files are linked into the release
7. `ansistrano_before_symlink_tasks_file`
8. `ansistrano_after_symlink_tasks_file`: `current` points to the new release, which is now live
9. `ansistrano_before_cleanup_tasks_file`
10. `ansistrano_after_cleanup_tasks_file`: old releases have been pruned

You only need to set the ones you use.

There is one more hook, `ansistrano_on_failure_tasks_file`, which runs when a task of the deployment fails, for example to send a notification. See [When a deployment fails](#when-a-deployment-fails).

For example, in order to restart apache after `Symlink` step, we'll add in the `after-symlink.yml`

```
- name: Restart Apache
  service: name=httpd state=reloaded
```

* **Q: Where would you add sending email notification after a deployment?**
* **Q: (for PHP and Symfony developers) Where would you clean the cache?**

You can specify a custom tasks file for before and after every step using `ansistrano_before_*_tasks_file` and `ansistrano_after_*_tasks_file` role variables. See [Role Variables](role-variables.md#role-variables) for more information.

When a deployment fails
-----------------------

The tasks in `ansistrano_on_failure_tasks_file` run after the failed release has been removed (or kept, see `ansistrano_keep_failed_release`), and the deployment still ends as failed, with its own error even if the hook fails too. In these tasks, `ansistrano_failure_message` holds the failed task and its error:

```
- name: Notify the failure
  community.general.slack:
    token: "{{ my_slack_token }}"
    msg: "{{ inventory_hostname }}: {{ ansistrano_failure_message }}"
  delegate_to: localhost
```

The hook runs once for each host. With `any_errors_fatal` and ansible-core 2.17 or newer, it also runs on the hosts that were stopped because another one failed, and the message says so. With ansible-core 2.16 those hosts continue their deployment. The hook does not run for hosts that became unreachable, or if cleaning up the failed release fails.

The file is also loaded at the start of every deployment, with its tasks skipped, so that invalid YAML or a module that is not installed stops the deployment before it creates anything. This does not find errors that only appear when the tasks run, or errors in files that the hook loads with `include_tasks`.

Variables in custom tasks
-------------------------

When writing your custom tasks files you may need some variables that Ansistrano makes available to you:

* ```{{ ansistrano_release_path }}```: Path to the new release (probably the one you are going to use the most)
* ```{{ ansistrano_releases_path }}```: Path to releases folder
* ```{{ ansistrano_shared_path }}```: Path to shared folder (where common releases assets can be stored)
* ```{{ ansistrano_release_version }}```: Relative directory name for the release (by default equals to the current timestamp in UTC timezone)

`ansistrano_release_path` and `ansistrano_release_version` are set at the start of the update code step, so they are not defined yet in the `before_setup`, `after_setup` and `before_update_code` hooks (unless you set `ansistrano_release_version` yourself). Use them from `after_update_code` on.

**Upgrading from Ansistrano 4.3 or older:** `ansistrano_release_path` used to be a registered command result, so hooks read it as `{{ ansistrano_release_path.stdout }}`. Since 4.4.0 it is a plain variable: drop the `.stdout`, or the task fails with an undefined attribute error.
