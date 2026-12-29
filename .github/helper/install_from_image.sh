#!/usr/bin/env bash
# Install communications into the prebuilt bench. The image already has Frappe, ERPNext and HRMS.
set -euo pipefail

python -m compileall -q -f -x '/(\.git|node_modules|\.venv)/' "$GITHUB_WORKSPACE"
if grep -lr --exclude-dir=node_modules "^<<<<<<< " "$GITHUB_WORKSPACE"; then
	echo "Found merge conflicts"
	exit 1
fi

cd "$BENCH_ROOT"

bench get-app communications "$GITHUB_WORKSPACE" --skip-assets
bench setup requirements --dev

bench set-config -g server_script_enabled 1 --parse
bench --site test_site set-config allow_tests 1 --parse
bench --site test_site set-config developer_mode 1 --parse
bench --site test_site set-config throttle_user_limit 100 --parse
bench --site test_site set-config host_name http://test_site:8000
bench --site test_site set-config auto_email_id test@example.com
bench --site test_site set-config mail_server smtp.example.com
bench --site test_site set-config mail_login test@example.com
bench --site test_site set-config mail_password test

bench --site test_site install-app communications
bench version
bench --site test_site list-apps
bench --site test_site execute communications.tests.setup.before_test
