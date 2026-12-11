# Zabbix web frontend (Apache + PHP-FPM) - INTENTIONALLY VULNERABLE, demo only.
#
# Pinned to an image released before the PHP2Shell fix (CVE-2026-109618,
# CVE-2026-109619): it ships Ubuntu's php8.3 8.3.6-0ubuntu0.24.04.8, fixed in
# 8.3.6-0ubuntu0.24.04.13. Don't run "apt-get upgrade" here, that would install
# the fix. To remediate, move to a current tag of the same image.
FROM zabbix/zabbix-web-apache-mysql:ubuntu-7.0.25
