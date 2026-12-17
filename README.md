Ansistrano
==========

[![CI](https://github.com/ansistrano/deploy/actions/workflows/ci.yml/badge.svg)](https://github.com/ansistrano/deploy/actions/workflows/ci.yml)
[![Total Deployments](https://img.shields.io/badge/dynamic/json.svg?label=overall&uri=https%3A%2F%2Fansistrano.com%2Finfo&query=deployments.total&colorB=green&suffix=%20deployments)](https://ansistrano.com)
[![Year Deployments](https://img.shields.io/badge/dynamic/json.svg?label=year&uri=https%3A%2F%2Fansistrano.com%2Finfo&query=deployments.year&colorB=green&suffix=%20deployments)](https://ansistrano.com)
[![Month Deployments](https://img.shields.io/badge/dynamic/json.svg?label=month&uri=https%3A%2F%2Fansistrano.com%2Finfo&query=deployments.month&colorB=green&suffix=%20deployments)](https://ansistrano.com)
[![Today Deployments](https://img.shields.io/badge/dynamic/json.svg?label=today&uri=https%3A%2F%2Fansistrano.com%2Finfo&query=deployments.today&colorB=green&suffix=%20deployments)](https://ansistrano.com)

**Atomic releases and instant rollbacks for PHP, Python, Ruby and Node.js applications, straight from Ansible.**

Ansistrano is a pair of Ansible roles, **ansistrano.deploy** and [**ansistrano.rollback**](https://github.com/ansistrano/rollback): every deployment goes into its own timestamped folder, goes live with a single symlink switch, and can be rolled back in seconds.

* **Atomic releases.** A release only becomes live when the `current` symlink is switched, so users never see a half-uploaded release.
* **Rollback in seconds.** The previous release is still on disk; rolling back is just pointing `current` at it again.
* **Hooks everywhere.** Run your own tasks before and after each step: install dependencies, warm caches, run migrations, reload PHP-FPM or notify your team.
* **Many ways to ship code.** Push with `rsync`, `rsync_direct` or `copy`, pull from `git`, `svn` or `hg`, or fetch a build artifact with `download`, `s3` or `gcs`, optionally unarchiving it (`copy_unarchive`, `download_unarchive`, `s3_unarchive`, `gcs_unarchive`).
* **Disk-friendly.** Keep only the last N releases and clean up failed ones automatically.

Full documentation: **[ansistrano.com](https://ansistrano.com)**

![Ansistrano Flow](docs/ansistrano-flow.png)

Quick Start
-----------

Requirements:

* Ansible 9 or later (ansible-core 2.16+) on the deployer machine
* `rsync` on the target machine when using `rsync`, `rsync_direct`, `git`, or `ansistrano_current_via = rsync`

Install:

```
$ ansible-galaxy install ansistrano.deploy ansistrano.rollback
```

Update:

```
$ ansible-galaxy install --force ansistrano.deploy ansistrano.rollback
```

Documentation
-------------

The complete, searchable documentation lives at [ansistrano.com](https://ansistrano.com). The same topics are also kept in this repository:

Project overview:

* [History](docs/overview.md#history)
* [Project name](docs/overview.md#project-name)
* [Anonymous usage stats](docs/overview.md#ansistrano-anonymous-usage-stats)
* [Who is using Ansistrano?](docs/overview.md#who-is-using-ansistrano)
* [Features](docs/overview.md#features)
* [Main workflow](docs/overview.md#main-workflow)

Getting started:

* [Requirements](docs/getting-started.md#requirements)
* [Installation](docs/getting-started.md#installation)
* [Update](docs/getting-started.md#update)

Configuration:

* [Role variables](docs/role-variables.md#role-variables)

Deployment:

* [Deploying](docs/deployment.md#deploying)
* [Serial deployments](docs/deployment.md#serial-deployments)
* [Multistage environments](docs/deployment.md#multistage-environment-devel-preprod-prod-etc)
* [Pruning old releases](docs/deployment.md#pruning-old-releases)

Rollback and hooks:

* [Rolling back](docs/rollback.md#rolling-back)
* [Hooks: custom tasks](docs/hooks.md#hooks-custom-tasks)
* [When a deployment fails](docs/hooks.md#when-a-deployment-fails)
* [Variables in custom tasks](docs/hooks.md#variables-in-custom-tasks)

Examples and resources:

* [Example playbook](docs/examples.md#example-playbook)
* [Sample projects](docs/examples.md#sample-projects)
* [They're talking about us](docs/community.md#theyre-talking-about-us)
* [Other resources](docs/community.md#other-resources)

Sponsors
--------

Ansistrano is free and open source thanks to its [sponsors](https://ansistrano.com/docs/sponsors). If it saves your company time or money, please consider [sponsoring Ansistrano on GitHub](https://github.com/sponsors/ansistrano).

Other
-----

* [Testing](TESTING.md)
* [License](LICENSE)
