#!/usr/bin/env bash
set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
repo_dir="$(cd "${script_dir}/.." && pwd)"

mode="${1:-integration}"
shift || true

# ANSIBLE_CORE_VERSION=2.16 tests ansible-core 2.16.x. ansible-core 2.16 and
# 2.17 need PYTHON_VERSION=3.12
ansible_core_version="${ANSIBLE_CORE_VERSION:-}"
python_version="${PYTHON_VERSION:-3.13}"
image_name="${ANSISTRANO_TEST_IMAGE:-ansistrano-deploy-test${ansible_core_version:+-${ansible_core_version}}}"

docker build \
  --build-arg "PYTHON_VERSION=${python_version}" \
  --build-arg "ANSIBLE_CORE_VERSION=${ansible_core_version}" \
  -f "${repo_dir}/docker/test-runner.Dockerfile" -t "${image_name}" "${repo_dir}"

docker_run_args=(
  run
  --rm
  -e ANSIBLE_VERSION=docker
  -v "${repo_dir}:/workspace/deploy"
)

if [ -t 0 ] && [ -t 1 ]; then
  docker_run_args+=(-it)
fi

docker "${docker_run_args[@]}" "${image_name}" "${mode}" "$@"
